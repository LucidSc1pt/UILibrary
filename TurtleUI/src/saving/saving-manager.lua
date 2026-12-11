return function(Ctx)
    local library    = Ctx.Library
    local FileSystem = Ctx.FileSystem
    local HttpService = Ctx.Services.HttpService

    function library:SaveConfig(folderName, configName)
        if not writefile then return false end

        local configDir = FileSystem.getFolderPath(folderName, "Configs")
        configName = (configName and configName ~= "") and configName or tostring(game.GameId)
        local filePath = configDir .. "/" .. configName .. ".json"

        local dataToSave = {}
        for flag, value in pairs(library.Flags) do
            if typeof(value) == "Color3" then
                dataToSave[flag] = { __type = "Color3", r = value.R, g = value.G, b = value.B }
            else
                dataToSave[flag] = value
            end
        end

        local success, json = pcall(function() return HttpService:JSONEncode(dataToSave) end)
        if success then
            pcall(writefile, filePath, json)
            return true
        end
        return false
    end

    function library:LoadConfig(folderName, configName)
        if not readfile or not isfile then return false end

        local configDir = FileSystem.getFolderPath(folderName, "Configs")
        configName = (configName and configName ~= "") and configName or tostring(game.GameId)
        local filePath = configDir .. "/" .. configName .. ".json"

        if not isfile(filePath) then return false end
        local success, rawData = pcall(readfile, filePath)
        if not success then return false end

        local decodeSuccess, decoded = pcall(function() return HttpService:JSONDecode(rawData) end)
        if decodeSuccess and type(decoded) == "table" then
            for flag, value in pairs(decoded) do
                local parsedValue = value
                if type(value) == "table" and value.__type == "Color3" then
                    parsedValue = Color3.new(value.r, value.g, value.b)
                end

                library.Flags[flag] = parsedValue

                local option = library.Elements[flag]
                if option and type(option.SetValue) == "function" then
                    pcall(function() option:SetValue(parsedValue) end)
                end
            end
            return true
        end
        return false
    end
end