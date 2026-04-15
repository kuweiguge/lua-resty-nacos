
local _M = { _VERSION = '0.0.2'}
local httpUtils = require "resty.httpUtils"

local default_domain = "http://127.0.0.1:8848"
local default_namespace = "public"
local default_group = "DEFAULT_GROUP"

local escape = ngx.escape_uri

local function encode_param(v)
    return escape(tostring(v))
end

-- 官方文档 https://nacos.io/zh-cn/docs/open-api.html
-- 配置管理 -----------------------------------------
local configUrl = "/nacos/v1/cs/configs"
-- 获取配置
-- @param domain        nacos地址, 默认 http://127.0.0.1:8848
-- @param dataId        配置ID, 必填
-- @param tenant        命名空间, 默认 public
-- @param group         分组, 默认 DEFAULT_GROUP
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_config(domain, dataId, tenant, group, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get config error: domain is nil")
        return
    end
    if dataId == nil then
        ngx.log(ngx.ERR, "nacos get config error: dataId is nil")
        return
    end
    local url = (domain or default_domain) .. configUrl
    local params = "?dataId=" .. encode_param(dataId) .. "&group=" .. encode_param(group or default_group) .. "&tenant=" .. encode_param(tenant or default_namespace)
    opts = opts or {}
    if opts.accessToken then
        params = params .. "&accessToken=" .. encode_param(opts.accessToken)
    elseif opts.username and opts.password then
        params = params .. "&username=" .. encode_param(opts.username) .. "&password=" .. encode_param(opts.password)
    end
    ngx.log(ngx.INFO, "【get nacos config】")
    return httpUtils.get(url, params, opts)
end
-- 发布配置
-- @param domain        nacos地址, 默认 http://127.0.0.1:8848
-- @param dataId        配置ID, 必填
-- @param content       配置内容, 必填
-- @param tenant        命名空间, 默认 空
-- @param group         分组, 默认 DEFAULT_GROUP
-- @param type          配置类型, 非必填, 默认为text，可选[json、xml、yaml、html、properties]
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.push_config(domain, dataId, content, tenant, group, type, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos push config error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. configUrl
    if dataId == nil then
        ngx.log(ngx.ERR, "nacos push config error: dataId is nil")
        return
    end
    if content == nil then
        ngx.log(ngx.ERR, "nacos push config error: content is nil")
        return
    end
    local params = "dataId=" .. encode_param(dataId) .. "&group=" .. encode_param(group or default_group) .. "&tenant=" .. encode_param(tenant or '') .. "&content=" .. encode_param(content) .. "&type=" .. encode_param(type or "")
    opts = opts or {}
    if opts.accessToken then
        params = params .. "&accessToken=" .. encode_param(opts.accessToken)
    elseif opts.username and opts.password then
        params = params .. "&username=" .. encode_param(opts.username) .. "&password=" .. encode_param(opts.password)
    end
    ngx.log(ngx.INFO, "【push nacos config】")
    return httpUtils.post(url, params, opts)
end
-- 删除配置
-- @param domain        nacos地址, 默认 http://
-- @param dataId        配置ID, 必填
-- @param tenant        命名空间, 默认 空
-- @param group         分组, 默认 DEFAULT_GROUP
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.delete_config(domain, dataId, tenant, group, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos delete config error: domain is nil")
        return
    end
    if dataId == nil then
        ngx.log(ngx.ERR, "nacos delete config error: dataId is nil")
        return
    end
    local url = (domain or default_domain) .. configUrl
    local params = "dataId=" .. encode_param(dataId) .. "&group=" .. encode_param(group or default_group) .. "&tenant=" .. encode_param(tenant or '')
    opts = opts or {}
    if opts.accessToken then
        params = params .. "&accessToken=" .. encode_param(opts.accessToken)
    elseif opts.username and opts.password then
        params = params .. "&username=" .. encode_param(opts.username) .. "&password=" .. encode_param(opts.password)
    end
    ngx.log(ngx.INFO, "【delete nacos config】")
    return httpUtils.delete(url, params, opts)
end
-- 服务发现 -----------------------------------------
local instanceUrl = "/nacos/v1/ns/instance"
local serviceUrl = "/nacos/v1/ns/service"

-- helper to append auth params
local function append_auth(params, opts)
    if opts.accessToken then
        params = params .. "&accessToken=" .. encode_param(opts.accessToken)
    elseif opts.username and opts.password then
        params = params .. "&username=" .. encode_param(opts.username) .. "&password=" .. encode_param(opts.password)
    end
    return params
end

-- 注册实例
-- @param domain        nacos地址, 默认 http://
-- @param ip            实例IP, 必填
-- @param port          实例端口, 必填
-- @param serviceName   服务名, 必填
-- @param namespaceId   命名空间, 默认 空
-- @param weight        权重, 非必填, 默认为1
-- @param enable        是否上线, 非必填, 默认为true
-- @param healthy       是否健康, 非必填, 默认为true
-- @param metadata      元数据, 非必填, 默认为{}
-- @param clusterName   集群名, 非必填, 默认为DEFAULT
-- @param groupName     分组名, 非必填, 默认为DEFAULT_GROUP
-- @param ephemeral     是否临时实例, 非必填, 默认为true.集群模式设置为false，单机模式不要设置
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.register_instance(domain, ip, port, serviceName, namespaceId, weight, enable, healthy, metadata, clusterName, groupName, ephemeral, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos register instance error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. instanceUrl
    if ip == nil or port == nil then
        ngx.log(ngx.ERR, "nacos register instance error: ip or port is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos register instance error: serviceName is nil")
        return
    end
    local params = "ip=" .. encode_param(ip) .. "&port=" .. encode_param(port) .. "&namespaceId=" .. encode_param(namespaceId or '') .. "&weight=" .. encode_param(weight or 1) .. "&enable=" .. encode_param(enable or true) .. "&healthy=" .. encode_param(healthy or true) .. "&metadata=" .. encode_param(metadata or '') .. "&clusterName=" .. encode_param(clusterName or '') .. "&serviceName=" .. encode_param(serviceName) .. "&groupName=" .. encode_param(groupName or default_group) .. "&ephemeral=" .. encode_param(ephemeral or true)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【register nacos instance】")
    return httpUtils.post(url, params, opts)
end

-- 注销实例
-- @param domain        nacos地址, 默认 http://
-- @param ip            实例IP, 必填
-- @param port          实例端口, 必填
-- @param serviceName   服务名, 必填
-- @param groupName     分组名, 非必填, 默认为DEFAULT_GROUP
-- @param namespaceId   命名空间, 默认 空
-- @param clusterName   集群名, 非必填, 默认为DEFAULT
-- @param ephemeral     是否临时实例, 非必填, 默认为true.集群模式设置为false，单机模式不要设置
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.deregister_instance(domain, ip, port, serviceName, groupName, namespaceId, clusterName, ephemeral, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos deregister instance error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. instanceUrl
    if ip == nil or port == nil then
        ngx.log(ngx.ERR, "nacos deregister instance error: ip or port is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos deregister instance error: serviceName is nil")
        return
    end
    local params = "ip=" .. encode_param(ip) .. "&port=" .. encode_param(port) .. "&namespaceId=" .. encode_param(namespaceId or '') .. "&clusterName=" .. encode_param(clusterName or '') .. "&serviceName=" .. encode_param(serviceName) .. "&groupName=" .. encode_param(groupName or default_group) .. "&ephemeral=" .. encode_param(ephemeral or true)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【deregister nacos instance】")
    return httpUtils.delete(url, params, opts)
end
-- 修改实例
-- @param domain        nacos地址, 默认 http://
-- @param ip            实例IP, 必填
-- @param port          实例端口, 必填
-- @param serviceName   服务名, 必填
-- @param namespaceId   命名空间, 默认 空
-- @param weight        权重, 非必填, 默认为1
-- @param enable        是否上线, 非必填, 默认为true
-- @param healthy       是否健康, 非必填, 默认为true
-- @param metadata      元数据, 非必填, 默认为{}
-- @param clusterName   集群名, 非必填, 默认为DEFAULT
-- @param groupName     分组名, 非必填, 默认为DEFAULT_GROUP
-- @param ephemeral     是否临时实例, 非必填, 默认为true.集群模式设置为false，单机模式不要设置
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.update_instance(domain, ip, port, serviceName, namespaceId, weight, enable, healthy, metadata, clusterName, groupName, ephemeral, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos update instance error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. instanceUrl
    if ip == nil or port == nil then
        ngx.log(ngx.ERR, "nacos update instance error: ip or port is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos update instance error: serviceName is nil")
        return
    end
    local params = "ip=" .. encode_param(ip) .. "&port=" .. encode_param(port) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace) .. "&weight=" .. encode_param(weight or 1) .. "&enable=" .. encode_param(enable or true) .. "&healthy=" .. encode_param(healthy or true) .. "&metadata=" .. encode_param(metadata or '') .. "&clusterName=" .. encode_param(clusterName or '') .. "&serviceName=" .. encode_param(serviceName) .. "&groupName=" .. encode_param(groupName or default_group) .. "&ephemeral=" .. encode_param(ephemeral or true)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【update nacos instance】")
    return httpUtils.put(url, params, opts)
end
-- 查询实例列表
-- @param domain        nacos地址, 默认 http://
-- @param serviceName   服务名, 必填
-- @param namespaceId   命名空间, 默认 空
-- @param groupName     分组名, 非必填, 默认为DEFAULT_GROUP
-- @param clusters      集群名, 非必填, 默认为DEFAULT
-- @param healthyOnly   是否只返回健康实例, 非必填, 默认为false
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_instance_list(domain, serviceName, namespaceId, groupName, clusters, healthyOnly, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get instance list error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. instanceUrl .. "/list"
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos get instance list error: serviceName is nil")
        return
    end
    local params = "?serviceName=" .. encode_param(serviceName) .. "&namespaceId=" .. encode_param(namespaceId or '') .. "&groupName=" .. encode_param(groupName or default_group) .. "&clusters=" .. encode_param(clusters or '') .. "&healthyOnly=" .. encode_param(healthyOnly or false)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【get nacos instance list】")
    return httpUtils.get(url, params, opts)
end
-- 查询实例详情
-- @param domain        nacos地址, 默认 http://
-- @param ip            实例IP, 必填
-- @param port          实例端口, 必填
-- @param serviceName   服务名, 必填
-- @param namespaceId   命名空间, 默认 空
-- @param cluster       集群名, 非必填, 默认为DEFAULT
-- @param healthyOnly   是否只返回健康实例, 非必填, 默认为false
-- @param ephemeral     是否临时实例, 非必填, 默认为true.集群模式设置为false，单机模式不要设置
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_instance_detail(domain, ip, port, serviceName, namespaceId, cluster, healthyOnly, ephemeral, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get instance detail error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. instanceUrl
    if ip == nil or port == nil then
        ngx.log(ngx.ERR, "nacos get instance detail error: ip or port is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos get instance detail error: serviceName is nil")
        return
    end
    local params = "?ip=" .. encode_param(ip) .. "&port=" .. encode_param(port) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace) .. "&cluster=" .. encode_param(cluster or '') .. "&healthyOnly=" .. encode_param(healthyOnly or false) .. "&ephemeral=" .. encode_param(ephemeral or true) .. "&serviceName=" .. encode_param(serviceName)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【get nacos instance detail】")
    return httpUtils.get(url, params, opts)
end

-- 发送实例心跳
-- @param domain        nacos地址, 默认 http://
-- @param ip            实例IP, 必填
-- @param port          实例端口, 必填
-- @param serviceName   服务名, 必填
-- @param beat          心跳内容, 必填,JSON格式字符串
-- @param namespaceId   命名空间, 默认 空
-- @param groupName     分组名, 非必填, 默认为DEFAULT_GROUP
-- @param ephemeral     是否临时实例, 非必填, 默认为true.集群模式设置为false，单机模式不要设置
-- @param opts          可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.send_instance_beat(domain, ip, port, serviceName, beat, namespaceId, groupName, ephemeral, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos send instance beat error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. instanceUrl .. "/beat"
    if ip == nil or port == nil then
        ngx.log(ngx.ERR, "nacos send instance beat error: ip or port is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos send instance beat error: serviceName is nil")
        return
    end
    if beat == nil then
        ngx.log(ngx.ERR, "nacos send instance beat error: beat is nil")
        return
    end
    local params = "ip=" .. encode_param(ip) .. "&port=" .. encode_param(port) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace) .. "&groupName=" .. encode_param(groupName or default_group) .. "&ephemeral=" .. encode_param(ephemeral or true) .. "&serviceName=" .. encode_param(serviceName) .. "&beat=" .. encode_param(beat)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【send nacos instance beat】")
    return httpUtils.put(url, params, opts)
end

-- 创建服务
-- @param domain            nacos地址, 默认 http://
-- @param serviceName       服务名, 必填
-- @param namespaceId       命名空间, 默认 空
-- @param groupName         分组名, 非必填, 默认为DEFAULT_GROUP
-- @param protectThreshold  保护阈值,取值0到1,默认0,浮点数
-- @param metadata          元数据, 非必填, 默认为{}
-- @param selector          服务选择器, 非必填, 默认为{}
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.create_service(domain, serviceName, namespaceId, groupName, protectThreshold, metadata, selector, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos create service error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. serviceUrl
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos create service error: serviceName is nil")
        return
    end
    local params = "serviceName=" .. encode_param(serviceName) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace) .. "&groupName=" .. encode_param(groupName or default_group) .. "&protectThreshold=" .. encode_param(protectThreshold or 0) .. "&metadata=" .. encode_param(metadata or '') .. "&selector=" .. encode_param(selector or '')
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【create nacos service】")
    return httpUtils.post(url, params, opts)
end
-- 删除服务
-- @param domain            nacos地址, 默认 http://
-- @param serviceName       服务名, 必填
-- @param namespaceId       命名空间, 默认 空
-- @param groupName         分组名, 非必填, 默认为DEFAULT_GROUP
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.delete_service(domain, serviceName, namespaceId, groupName, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos delete service error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. serviceUrl
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos delete service error: serviceName is nil")
        return
    end
    local params = "serviceName=" .. encode_param(serviceName) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace) .. "&groupName=" .. encode_param(groupName or default_group)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【delete nacos service】")
    return httpUtils.delete(url, params, opts)
end
-- 修改服务
-- @param domain            nacos地址, 默认 http://
-- @param serviceName       服务名, 必填
-- @param namespaceId       命名空间, 默认 空
-- @param groupName         分组名, 非必填, 默认为DEFAULT_GROUP
-- @param protectThreshold  保护阈值,取值0到1,默认0,浮点数
-- @param metadata          元数据, 非必填, 默认为{}
-- @param selector          服务选择器, 非必填, 默认为{}
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.update_service(domain, serviceName, namespaceId, groupName, protectThreshold, metadata, selector, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos update service error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. serviceUrl
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos update service error: serviceName is nil")
        return
    end
    local params = "serviceName=" .. encode_param(serviceName) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace) .. "&groupName=" .. encode_param(groupName or default_group) .. "&protectThreshold=" .. encode_param(protectThreshold or 0) .. "&metadata=" .. encode_param(metadata or '') .. "&selector=" .. encode_param(selector or '')
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【update nacos service】")
    return httpUtils.put(url, params, opts)
end
-- 查询服务
-- @param domain            nacos地址, 默认 http://
-- @param serviceName       服务名, 必填
-- @param namespaceId       命名空间, 默认 空
-- @param groupName         分组名, 非必填, 默认为DEFAULT_GROUP
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_service(domain, serviceName, namespaceId, groupName, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get service error: domain is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos get service error: serviceName is nil")
        return
    end
    local url = (domain or default_domain) .. serviceUrl
    local params = "?serviceName=" .. encode_param(serviceName) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace) .. "&groupName=" .. encode_param(groupName or default_group)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【get nacos service】")
    return httpUtils.get(url, params, opts)
end
-- 查询服务列表
-- @param domain            nacos地址, 默认 http://
-- @param pageNo            页码, 非必填, 默认为1
-- @param pageSize          每页大小, 非必填, 默认为10
-- @param groupName         分组名, 非必填, 默认为DEFAULT_GROUP
-- @param namespaceId       命名空间, 默认 空
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_service_list(domain, pageNo, pageSize, groupName, namespaceId, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get service list error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. serviceUrl .. "/list"
    local params = "?pageNo=" .. encode_param(pageNo or 1) .. "&pageSize=" .. encode_param(pageSize or 10) .. "&groupName=" .. encode_param(groupName or default_group) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【get nacos service list】")
    return httpUtils.get(url, params, opts)
end
-- 查询系统开关
-- @param domain            nacos地址, 默认 http://
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_switches(domain, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get switches error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. "/nacos/v1/ns/operator/switches"
    opts = opts or {}
    local params = nil
    if opts.accessToken then
        params = "?accessToken=" .. encode_param(opts.accessToken)
    elseif opts.username and opts.password then
        params = "?username=" .. encode_param(opts.username) .. "&password=" .. encode_param(opts.password)
    end
    ngx.log(ngx.INFO, "【get nacos switches】")
    return httpUtils.get(url, params, opts)
end
-- 修改系统开关
-- @param domain            nacos地址, 默认 http://
-- @param entry             开关名, 必填
-- @param value             开关值, 必填
-- @param debug             是否开启debug, 非必填, 默认为false
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.update_switches(domain, entry, value, debug, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos update switches error: domain is nil")
        return
    end
    if entry == nil then
        ngx.log(ngx.ERR, "nacos update switches error: entry is nil")
        return
    end
    if value == nil then
        ngx.log(ngx.ERR, "nacos update switches error: value is nil")
        return
    end
    local url = (domain or default_domain) .. "/nacos/v1/ns/operator/switches"
    local params = "entry=" .. encode_param(entry) .. "&value=" .. encode_param(value) .. "&debug=" .. encode_param(debug or false)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【update nacos switches】")
    return httpUtils.put(url, params, opts)
end
-- 查看系统当前数据指标
-- @param domain            nacos地址, 默认 http://
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_metrics(domain, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get metrics error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. "/nacos/v1/ns/operator/metrics"
    opts = opts or {}
    local params = nil
    if opts.accessToken then
        params = "?accessToken=" .. encode_param(opts.accessToken)
    elseif opts.username and opts.password then
        params = "?username=" .. encode_param(opts.username) .. "&password=" .. encode_param(opts.password)
    end
    ngx.log(ngx.INFO, "【get nacos metrics】")
    return httpUtils.get(url, params, opts)
end
-- 查看当前集群Server列表
-- @param domain            nacos地址, 默认 http://]
-- @param healthy           是否只返回健康Server节点, 非必填, 默认为false
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_server_list(domain, healthy, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get server list error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. "/nacos/v1/ns/operator/servers"
    local params = "?healthy=" .. encode_param(healthy or false)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【get nacos server list】")
    return httpUtils.get(url, params, opts)
end
-- 查看当前集群leader
-- @param domain            nacos地址, 默认 http://]
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_leader(domain, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get leader error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. "/nacos/v1/ns/raft/leader"
    opts = opts or {}
    local params = nil
    if opts.accessToken then
        params = "?accessToken=" .. encode_param(opts.accessToken)
    elseif opts.username and opts.password then
        params = "?username=" .. encode_param(opts.username) .. "&password=" .. encode_param(opts.password)
    end
    ngx.log(ngx.INFO, "【get nacos leader】")
    return httpUtils.get(url, params, opts)
end
-- 更新实例的健康状态
-- @param domain            nacos地址, 默认 http://]
-- @param serviceName       服务名, 必填
-- @param ip                实例IP, 必填
-- @param port              实例端口, 必填
-- @param healthy           是否健康, 非必填, 默认为true
-- @param namespaceId       命名空间, 默认 空
-- @param clusterName       集群名, 非必填, 默认为DEFAULT
-- @param groupName         分组名, 非必填, 默认为DEFAULT_GROUP
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.update_instance_healthy(domain, serviceName, ip, port, healthy, namespaceId, clusterName, groupName, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos update instance healthy error: domain is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos update instance healthy error: serviceName is nil")
        return
    end
    if ip == nil or port == nil then
        ngx.log(ngx.ERR, "nacos update instance healthy error: ip or port is nil")
        return
    end
    local url = (domain or default_domain) .. "/nacos/v1/ns/instance/health"
    local params = "serviceName=" .. encode_param(serviceName) .. "&ip=" .. encode_param(ip) .. "&port=" .. encode_param(port) .. "&healthy=" .. encode_param(healthy or true) .. "&namespaceId=" .. encode_param(namespaceId or default_namespace) .. "&clusterName=" .. encode_param(clusterName or '') .. "&groupName=" .. encode_param(groupName or default_group)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【update nacos instance healthy】")
    return httpUtils.put(url, params, opts)
end
-- 批量更新实例元数据(Beta)
-- @param domain            nacos地址, 默认 http://]
-- @param serviceName       服务名, 必填
-- @param namespaceId       命名空间, 必填
-- @param metadata          元数据, 必填, JSON格式字符串
-- @param instances         实例列表, 非必填, JSON格式字符串
-- @param consistencyType   实例的类型(ephemeral/persist), 非必填, 默认为ephemeral
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.batch_update_instance_metadata(domain, serviceName, namespaceId, metadata, instances, consistencyType, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos batch update instance metadata error: domain is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos batch update instance metadata error: serviceName is nil")
        return
    end
    if namespaceId == nil then
        ngx.log(ngx.ERR, "nacos batch update instance metadata error: namespaceId is nil")
        return
    end
    if metadata == nil then
        ngx.log(ngx.ERR, "nacos batch update instance metadata error: metadata is nil")
        return
    end
    local url = (domain or default_domain) .. "/nacos/v1/ns/instance/metadata/batch"
    local params = "serviceName=" .. encode_param(serviceName) .. "&namespaceId=" .. encode_param(namespaceId) .. "&metadata=" .. encode_param(metadata) .. "&instances=" .. encode_param(instances or '') .. "&consistencyType=" .. encode_param(consistencyType or 'ephemeral')
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【batch update nacos instance metadata】")
    return httpUtils.put(url, params, opts)
end
-- 批量删除实例元数据(Beta)
-- @param domain            nacos地址, 默认 http://]
-- @param serviceName       服务名, 必填
-- @param namespaceId       命名空间, 必填
-- @param metadata          元数据, 必填, JSON格式字符串
-- @param instances         实例列表, 非必填, JSON格式字符串
-- @param consistencyType   实例的类型(ephemeral/persist), 非必填, 默认为ephemeral
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.batch_delete_instance_metadata(domain, serviceName, namespaceId, metadata, instances, consistencyType, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos batch delete instance metadata error: domain is nil")
        return
    end
    if serviceName == nil then
        ngx.log(ngx.ERR, "nacos batch delete instance metadata error: serviceName is nil")
        return
    end
    if namespaceId == nil then
        ngx.log(ngx.ERR, "nacos batch delete instance metadata error: namespaceId is nil")
        return
    end
    if metadata == nil then
        ngx.log(ngx.ERR, "nacos batch delete instance metadata error: metadata is nil")
        return
    end
    local url = (domain or default_domain) .. "/nacos/v1/ns/instance/metadata/batch"
    local params = "serviceName=" .. encode_param(serviceName) .. "&namespaceId=" .. encode_param(namespaceId) .. "&metadata=" .. encode_param(metadata) .. "&instances=" .. encode_param(instances or '') .. "&consistencyType=" .. encode_param(consistencyType or 'ephemeral')
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【batch delete nacos instance metadata】")
    return httpUtils.delete(url, params, opts)
end

-- 命名空间 --------------------------------------
local namespaceUrl = "/nacos/v1/console/namespaces"
-- 查询命名空间列表
-- @param domain            nacos地址, 默认 http://]
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.get_namespace_list(domain, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos get namespace list error: domain is nil")
        return
    end
    local url = (domain or default_domain) .. namespaceUrl .. "/names"
    opts = opts or {}
    local params = nil
    if opts.accessToken then
        params = "?accessToken=" .. encode_param(opts.accessToken)
    elseif opts.username and opts.password then
        params = "?username=" .. encode_param(opts.username) .. "&password=" .. encode_param(opts.password)
    end
    ngx.log(ngx.INFO, "【get nacos namespace list】")
    return httpUtils.get(url, params, opts)
end
-- 创建命名空间
-- @param domain            nacos地址, 默认 http://]
-- @param customNamespaceId 命名空间ID, 必填
-- @param namespaceName     命名空间名称, 必填
-- @param namespaceDesc     命名空间描述, 非必填
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.create_namespace(domain, customNamespaceId, namespaceName, namespaceDesc, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos create namespace error: domain is nil")
        return
    end
    if customNamespaceId == nil then
        ngx.log(ngx.ERR, "nacos create namespace error: customNamespaceId is nil")
        return
    end
    if namespaceName == nil then
        ngx.log(ngx.ERR, "nacos create namespace error: namespaceName is nil")
        return
    end
    local url = (domain or default_domain) .. namespaceUrl
    local params = "customNamespaceId=" .. encode_param(customNamespaceId) .. "&namespaceName=" .. encode_param(namespaceName) .. "&namespaceDesc=" .. encode_param(namespaceDesc or '')
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【create nacos namespace】")
    return httpUtils.post(url, params, opts)
end
-- 修改命名空间
-- @param domain            nacos地址, 默认 http://]
-- @param namespace         命名空间ID, 必填
-- @param namespaceShowName 命名空间名称, 必填
-- @param namespaceDesc     命名空间描述, 必填
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.update_namespace(domain, namespace, namespaceShowName, namespaceDesc, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos update namespace error: domain is nil")
        return
    end
    if namespace == nil then
        ngx.log(ngx.ERR, "nacos update namespace error: namespace is nil")
        return
    end
    if namespaceShowName == nil then
        ngx.log(ngx.ERR, "nacos update namespace error: namespaceShowName is nil")
        return
    end
    local url = (domain or default_domain) .. namespaceUrl
    local params = "namespace=" .. encode_param(namespace) .. "&namespaceShowName=" .. encode_param(namespaceShowName) .. "&namespaceDesc=" .. encode_param(namespaceDesc or '')
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【update nacos namespace】")
    return httpUtils.put(url, params, opts)
end
-- 删除命名空间
-- @param domain            nacos地址, 默认 http://]
-- @param namespaceId       命名空间ID, 必填
-- @param opts              可选参数表, 支持 accessToken, username, password, ssl_verify
function _M.delete_namespace(domain, namespaceId, opts)
    if domain == nil then
        ngx.log(ngx.ERR, "nacos delete namespace error: domain is nil")
        return
    end
    if namespaceId == nil then
        ngx.log(ngx.ERR, "nacos delete namespace error: namespaceId is nil")
        return
    end
    local url = (domain or default_domain) .. namespaceUrl
    local params = "namespaceId=" .. encode_param(namespaceId)
    opts = opts or {}
    params = append_auth(params, opts)
    ngx.log(ngx.INFO, "【delete nacos namespace】")
    return httpUtils.delete(url, params, opts)
end

return _M
