return function(Ctx)
    local library = Ctx.Library

    function library:AddTheme(themeName, themeTable)
        if type(themeName) == "string" and type(themeTable) == "table" then
            library.Themes[themeName] = themeTable
        end
    end

    function library:SetTheme(themeInput)
        local targetTheme = nil

        if type(themeInput) == "string" then
            if library.Themes[themeInput] then
                library.SelectedTheme = themeInput
                targetTheme = library.Themes[themeInput]
            end
        elseif type(themeInput) == "table" then
            targetTheme = themeInput
            library.SelectedTheme = "Custom"
        end

        if not targetTheme then return end

        for themeKey, objectList in pairs(library.ThemeObjects) do
            local targetColor = targetTheme[themeKey]
            if targetColor then
                for i = #objectList, 1, -1 do
                    local item = objectList[i]
                    if item.Object and item.Object.Parent then
                        item.Object[item.Property] = targetColor
                    else
                        table.remove(objectList, i)
                    end
                end
            end
        end
    end
end