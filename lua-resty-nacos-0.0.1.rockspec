package = "lua-resty-nacos"
version = "0.02"
source = {
   url = "https://github.com/kuweiguge/lua-resty-nacos",
   tag = "v0.02"
}
description = {
   summary = "Lua Nacos Open API Client for OpenResty / ngx_lua.",
   homepage = "https://github.com/kuweiguge/lua-resty-nacos",
   license = "2-clause BSD",
   maintainer = "zhengwei <kuweiguge@gmail.com>"
}
dependencies = {
   "lua >= 5.1"
}
build = {
   type = "builtin",
   modules = {
      ["resty.nacos"] = "lib/resty/nacos.lua",
      ["resty.httpUtils"] = "lib/resty/httpUtils.lua"
   }
}