return function(Ctx)
    local Callback = {}

    function Callback.exec(callback, itemConfig, ...)
        if type(callback) ~= "function" then return true end

        local isSafe = true
        if itemConfig and typeof(itemConfig.SafeCallback) == "boolean" then
            isSafe = itemConfig.SafeCallback
        elseif Ctx.Library and Ctx.Library.IsDebug ~= nil then
            isSafe = Ctx.Library.IsDebug
        end

        if isSafe then
            local success, err = xpcall(callback, function(errMessage)
                return errMessage .. "\n" .. debug.traceback("", 2)
            end, ...)

            if not success then
                local elementName = "Unknown Element"
                if type(itemConfig) == "table" then
                    elementName = itemConfig.Title or itemConfig.Name or itemConfig.Text or "Element"
                end
                warn("[TurtleUI SafeCallback Error on " .. tostring(elementName) .. "]:\n" .. tostring(err))
                return false
            end
            return true
        else
            callback(...)
            return true
        end
    end

    Ctx.Callback = Callback
end