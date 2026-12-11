return function(Ctx, require)
    if getgenv().TurtleLib then
        pcall(function() getgenv().TurtleLib:Destroy() end)
        getgenv().TurtleLib = nil
        task.wait(0.2)
    end

    -- // Core (urutan penting) // --
    require("ui.core.services")(Ctx)
    require("ui.core.config")(Ctx)
    require("ui.core.themes")(Ctx)
    require("ui.core.utility")(Ctx)
    require("ui.core.instance")(Ctx)
    require("ui.core.filesystem")(Ctx)
    require("ui.core.protect-gui")(Ctx)
    require("ui.core.library")(Ctx)
    require("ui.core.connection")(Ctx)
    require("ui.core.icons")(Ctx)
    require("ui.core.icon-parser")(Ctx)
    require("ui.core.drag")(Ctx)
    require("ui.core.callback")(Ctx)
    require("ui.core.lock")(Ctx)
    require("ui.core.flags")(Ctx)
    require("ui.core.theme-methods")(Ctx)

    -- // Auth // --
    require("auth.validators")(Ctx)
    require("auth.key-manager")(Ctx)

    Ctx.Icons.loadAll()

    -- // ScreenGui // --
    require("ui.core.screen-gui")(Ctx)

    -- // Auth UI // --
    require("auth.key-window")(Ctx)

    -- // Elements — semua builder dulu // --
    require("ui.elements.notification")(Ctx)
    require("ui.elements.toast")(Ctx)
    require("ui.elements.popup")(Ctx)
    require("ui.elements.group")(Ctx)
    require("ui.elements.columns")(Ctx)
    require("ui.elements.grid")(Ctx)
    require("ui.elements.button")(Ctx)
    require("ui.elements.label")(Ctx)
    require("ui.elements.toggle")(Ctx)
    require("ui.elements.textbox")(Ctx)
    require("ui.elements.slider")(Ctx)
    require("ui.elements.dropdown")(Ctx)
    require("ui.elements.colorpicker")(Ctx)
    require("ui.elements.divider")(Ctx)
    require("ui.elements.keybind")(Ctx)

    -- // Inject (butuh semua builder di atas) // --
    require("ui.inject")(Ctx)

    -- // Core helpers // --
    require("ui.core.keybind")(Ctx)

    -- // Saving & destroy // --
    require("saving.saving-manager")(Ctx)
    require("ui.core.destroy")(Ctx)

    -- // Window (butuh semuanya) // --
    require("ui.window")(Ctx)

    -- // Public API expose // --
    Ctx.Library.Services   = Ctx.Services
    Ctx.Library.Utility    = Ctx.Utility
    Ctx.Library.IconPacks  = Ctx.IconPacks
    Ctx.Library.Auth       = Ctx.Auth
    Ctx.Library.FileSystem = Ctx.FileSystem
    Ctx.Library.Group      = Ctx.Group
    Ctx.Library.Elements   = Ctx.Elements
    Ctx.Library.Inject     = Ctx.Inject

    return Ctx.Library
end