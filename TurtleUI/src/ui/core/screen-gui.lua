return function(Ctx)
    local rngName = Ctx.Utility.randomNameString()

    local gui = Ctx.Instance.create("ScreenGui", {
        Name               = tostring(rngName),
        ZIndexBehavior     = Enum.ZIndexBehavior.Sibling,
        ScreenInsets       = Enum.ScreenInsets.None,
        ClipToDeviceSafeArea = false,
    })

    Ctx.ProtectGui(gui)

    Ctx.ScreenGui = gui
    Ctx.Library.ScreenGui = gui
end