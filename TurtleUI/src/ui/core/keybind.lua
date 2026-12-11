return function(Ctx)
    local uis = Ctx.Services.UserInputService

    -- Toggle `ui.Visible` saat KeyCode ditekan (skip kalau GameProcessed).
    function Ctx.Keybind.toggle(key, ui)
        local conn = Ctx.SafeConnect(uis.InputBegan, function(input, gp)
            if not gp and input.KeyCode == Enum.KeyCode[key] then
                ui.Visible = not ui.Visible
            end
        end)
        Ctx.keybindConnection = conn
        return conn
    end
end