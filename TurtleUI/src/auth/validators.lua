return function(Ctx)
    local HttpService         = Ctx.Services.HttpService
    local RbxAnalyticsService = Ctx.Services.RbxAnalyticsService

    local Auth = {}

    function Auth.getHWID()
        local success, hwid = pcall(function()
            return RbxAnalyticsService:GetClientId()
        end)
        return success and hwid or "UNKNOWN_HWID"
    end

    Auth.validators = {
        ["luarmor"] = function(key, cfg, hwid)
            local scriptId = cfg.ScriptId or cfg.ServiceId or ""
            local url = string.format(
                "https://api.luarmor.net/v3/projects/%s/keys/%s",
                scriptId, HttpService:UrlEncode(key)
            )
            local success, res = pcall(function() return game:HttpGet(url) end)
            if not success or not res then return false, "NETWORK_ERROR" end
            local ok, json = pcall(function() return HttpService:JSONDecode(res) end)
            if ok and type(json) == "table" then
                return json.valid == true, "API_RESPONSE"
            end
            return false, "INVALID_RESPONSE"
        end,

        ["pandadevelopment"] = function(key, cfg, hwid)
            local serviceId = cfg.ServiceId or ""
            local url = string.format(
                "https://pandadevelopment.net/v2/validation?hwid=%s&key=%s&service_id=%s",
                HttpService:UrlEncode(hwid),
                HttpService:UrlEncode(key),
                HttpService:UrlEncode(serviceId)
            )
            local success, res = pcall(function() return game:HttpGet(url) end)
            if not success or not res then return false, "NETWORK_ERROR" end
            local ok, json = pcall(function() return HttpService:JSONDecode(res) end)
            if ok and type(json) == "table" then
                return (json.authenticated == true or json.success == true), "API_RESPONSE"
            end
            return res:find("valid") ~= nil, "API_RESPONSE"
        end,

        ["platoboost"] = function(key, cfg, hwid)
            local serviceId = cfg.ServiceId or ""
            local url = string.format(
                "https://api.platoboost.com/public/whitelist/check?public_key=%s&key=%s&hwid=%s",
                HttpService:UrlEncode(serviceId),
                HttpService:UrlEncode(key),
                HttpService:UrlEncode(hwid)
            )
            local success, res = pcall(function() return game:HttpGet(url) end)
            if not success or not res then return false, "NETWORK_ERROR" end
            local ok, json = pcall(function() return HttpService:JSONDecode(res) end)
            if ok and type(json) == "table" then
                return (json.valid == true or json.success == true), "API_RESPONSE"
            end
            return res:find("true") ~= nil, "API_RESPONSE"
        end,
    }

    -- Helper shortcut (dipakai Window nanti)
    function Auth.verify(key, serviceName, cfg)
        local validator = Auth.validators[string.lower(serviceName or "")]
        if not validator then return false, "UNKNOWN_SERVICE" end
        return validator(key, cfg or {}, Auth.getHWID())
    end

    Ctx.Auth = Auth
end