
local _M = { _VERSION = '0.0.2' }

local http = require "resty.http"

local function new_client()
    local httpc, err = http.new()
    if not httpc then
        ngx.log(ngx.ERR, "failed to instantiate http: ", err)
        return nil, err
    end
    return httpc
end

function _M.get(url, params, opts)
    opts = opts or {}
    local full_url = url .. (params or '')
    ngx.log(ngx.DEBUG, "get ==> ", full_url)
    local httpc, err = new_client()
    if not httpc then
        return nil, err
    end
    local res, req_err = httpc:request_uri(full_url, {
        method = "GET",
        headers = {
            ["Content-Type"] = "application/x-www-form-urlencoded",
        },
        ssl_verify = (opts.ssl_verify == nil) or opts.ssl_verify
    })
    if not res then
        ngx.log(ngx.ERR, "nacos get request error: ", req_err)
        return
    end
    return res.body
end

function _M.post(url, body, opts)
    opts = opts or {}
    ngx.log(ngx.DEBUG, "post ==> ", url)
    local httpc, err = new_client()
    if not httpc then
        return nil, err
    end
    local res, req_err = httpc:request_uri(url, {
        method = "POST",
        body = body,
        headers = {
            ["Content-Type"] = "application/x-www-form-urlencoded",
        },
        ssl_verify = (opts.ssl_verify == nil) or opts.ssl_verify
    })
    if not res then
        ngx.log(ngx.ERR, "nacos post request error: ", req_err)
        return
    end
    return res.body
end

function _M.delete(url, body, opts)
    opts = opts or {}
    ngx.log(ngx.DEBUG, "delete ==> ", url)
    local httpc, err = new_client()
    if not httpc then
        return nil, err
    end
    local res, req_err = httpc:request_uri(url, {
        method = "DELETE",
        body = body,
        headers = {
            ["Content-Type"] = "application/x-www-form-urlencoded",
        },
        ssl_verify = (opts.ssl_verify == nil) or opts.ssl_verify
    })
    if not res then
        ngx.log(ngx.ERR, "nacos delete request error: ", req_err)
        return
    end
    return res.body
end

function _M.put(url, body, opts)
    opts = opts or {}
    ngx.log(ngx.DEBUG, "put ==> ", url)
    local httpc, err = new_client()
    if not httpc then
        return nil, err
    end
    local res, req_err = httpc:request_uri(url, {
        method = "PUT",
        body = body,
        headers = {
            ["Content-Type"] = "application/x-www-form-urlencoded",
        },
        ssl_verify = (opts.ssl_verify == nil) or opts.ssl_verify
    })
    if not res then
        ngx.log(ngx.ERR, "nacos put request error: ", req_err)
        return
    end
    return res.body
end

return _M
