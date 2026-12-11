return function(Ctx)
    Ctx.Themes = {
        Default = {
            WindowBackground       = Color3.fromRGB(47, 54, 64),
            WindowBorder           = Color3.fromRGB(47, 54, 64),
            UIWindow               = Color3.fromRGB(0, 151, 230),
            UIWindowBorder         = Color3.fromRGB(0, 151, 230),
            ElementDivider         = Color3.fromRGB(107, 114, 124),
            ElementDividerText     = Color3.fromRGB(107, 114, 124),
            TabDivider             = Color3.fromRGB(107, 114, 124),
            TabDividerText         = Color3.fromRGB(107, 114, 124),
            TabBtnBackground       = Color3.fromRGB(40, 148, 215),
            TabBtnBackgroundSelect = Color3.fromRGB(0, 168, 255),
            Header                 = Color3.fromRGB(0, 168, 255),
            HeaderBorder           = Color3.fromRGB(0, 168, 255),
            HeaderText             = Color3.fromRGB(47, 54, 64),
            SubHeaderText          = Color3.fromRGB(67, 74, 84),
            NormalText             = Color3.fromRGB(245, 246, 250),
            NormalBackground       = Color3.fromRGB(53, 59, 72),
            DropdownOptionBackground = Color3.fromRGB(53, 59, 72),
            DropdownOptionTextHolder = Color3.fromRGB(180, 180, 180),
            DropdownOptionSelect     = Color3.fromRGB(73, 79, 92),
            BtnBorder              = Color3.fromRGB(113, 128, 147),
            ToggleFiller           = Color3.fromRGB(68, 189, 50),
            SliderFiller           = Color3.fromRGB(76, 209, 55),
        }
    }

-- // Theme registry helpers // --

local function ReturnProperty(Object)
    if Object:IsA("Frame") or Object:IsA("TextButton") then
        return "BackgroundColor3"
    elseif Object:IsA("ScrollingFrame") then
        return "ScrollBarImageColor3"
    elseif Object:IsA("UIStroke") then
        return "Color"
    elseif Object:IsA("TextLabel") or Object:IsA("TextBox") then
        return "TextColor3"
    elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
        return "ImageColor3"
    end
    return "BackgroundColor3"
end

local function AddThemeObject(Object, ThemeKey, SpecificProperty)
    local library = Ctx.Library  -- late binding (library.lua jalan setelah themes.lua)
    if not library.ThemeObjects[ThemeKey] then
        library.ThemeObjects[ThemeKey] = {}
    end

    local targetProperty = SpecificProperty or ReturnProperty(Object)

    table.insert(library.ThemeObjects[ThemeKey], {
        Object   = Object,
        Property = targetProperty,
    })

    local currentTheme = library.Themes[library.SelectedTheme]
    if currentTheme and currentTheme[ThemeKey] then
        Object[targetProperty] = currentTheme[ThemeKey]
    end

    return Object
end

Ctx.ThemeRegistry = {
    returnProperty = ReturnProperty,
    add            = AddThemeObject,
}
end