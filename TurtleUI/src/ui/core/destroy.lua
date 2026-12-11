return function(Ctx)
    local library = Ctx.Library

    function library:Destroy()
        if library.GlobalAutoSave == true and library.OpenWindows then
            for i, windowData in ipairs(library.OpenWindows) do
                if windowData.FolderName then
                    pcall(function()
                        library:SaveConfig(windowData.FolderName, windowData.ConfigName)
                        library:Toast({
                            Title = "Wait, Saved " .. windowData.ConfigName .. " for Window " .. i .. "...",
                            Icon  = "cloud",
                            Time  = 3,
                        })
                    end)
                end
            end
            task.wait(4)
        end

        if library.Connections then
            for _, conn in ipairs(library.Connections) do
                if typeof(conn) == "RBXScriptConnection" and conn.Connected then
                    pcall(function() conn:Disconnect() end)
                end
            end
            table.clear(library.Connections)
        end

        if Ctx.ScreenGui then
            pcall(function() Ctx.ScreenGui:Destroy() end)
            Ctx.ScreenGui       = nil
            library.ScreenGui   = nil
        end

        if library.ThemeObjects then table.clear(library.ThemeObjects) end
        if library.Elements     then table.clear(library.Elements)     end
        if library.Flags        then table.clear(library.Flags)        end
        if library.OpenWindows  then table.clear(library.OpenWindows)  end
        if library.Themes       then table.clear(library.Themes)       end
        if Ctx.IconPacks        then table.clear(Ctx.IconPacks)        end

        if getgenv().TurtleLib == library then
            getgenv().TurtleLib = nil
        end
    end
end