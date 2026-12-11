return function(Ctx)
    local function ProtectGui(obj)
        if not obj then return end
        if gethui then
            obj.Parent = gethui()
        elseif syn and syn.protect_gui then
            syn.protect_gui(obj)
            obj.Parent = game.CoreGui
        elseif get_hidden_gui then
            obj.Parent = get_hidden_gui()
        else
            obj.Parent = game.CoreGui
        end
        -- (dihapus: `OrionGui = obj` — legacy global, lihat catatan di bawah)
    end

    Ctx.ProtectGui = ProtectGui
end