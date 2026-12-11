return function(Ctx)
    local library = {
        ThemeObjects    = {},
        Flags           = {},
        Connections     = {},
        Elements        = {},
        OpenWindows     = {},
        Themes          = Ctx.Themes,
        VerifiedKeys    = {},
        IsDebug         = Ctx.Config.IsDebug,
        GlobalAutoSave  = Ctx.Config.GlobalAutoSave,
        SelectedTheme   = Ctx.Config.SelectedTheme,
    }

    Ctx.Library = library

    -- // Internal runtime state (dipakai komponen nanti) // --
    Ctx.windowCount       = 0
    Ctx.zindex            = 1000
    Ctx.dropdowns         = {}
    Ctx.dropdownSizes     = {}
    Ctx.colorPickers      = {}
    Ctx.activeInteraction = nil

Ctx.xOffset          = 20      -- dipakai chunk 4+ (keybind area / notification offset)
Ctx.keybindConnection = nil    -- shared connection untuk keybind listener
Ctx.Keybind  = {}
Ctx.Elements = {}
Ctx.CurrentFolderName = nil    -- 🆕
Ctx.CurrentConfigName = nil    -- 🆕

    -- // Global exposure // --
    getgenv().TurtleLib = library
end