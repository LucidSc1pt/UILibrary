return function(Ctx)
    local FileSystem = {}
    local MAIN_ROOT_FOLDER = Ctx.Config.MAIN_ROOT_FOLDER
    local CACHE_FOLDER     = Ctx.Config.CACHE_FOLDER

    function FileSystem.ensureCacheFolder()
        if makefolder and isfolder and not isfolder(CACHE_FOLDER) then
            pcall(makefolder, CACHE_FOLDER)
        end
    end

    function FileSystem.ensureFolder(path)
        if isfolder and makefolder and not isfolder(path) then
            pcall(makefolder, path)
        end
    end

    function FileSystem.getFolderPath(folderName, subFolder)
        FileSystem.ensureFolder(MAIN_ROOT_FOLDER)
        local userFolder = (folderName and folderName ~= "") and folderName or "DefaultScript"
        local userPath   = MAIN_ROOT_FOLDER .. "/" .. userFolder
        FileSystem.ensureFolder(userPath)
        if subFolder then
            local subPath = userPath .. "/" .. subFolder
            FileSystem.ensureFolder(subPath)
            return subPath
        end
        return userPath
    end

    function FileSystem.getKeyFilePath(folderName, fileName)
        local keysDir = FileSystem.getFolderPath(folderName, "Keys")
        return keysDir .. "/" .. (fileName or "SavedKey.txt")
    end

    Ctx.FileSystem = FileSystem
end