return function(Ctx)
    -- ✅ Rename lokal jadi InstanceHelper, biar global Instance aman
    local InstanceHelper = {}

    function InstanceHelper.create(className, properties)
        local obj = Instance.new(className)   -- sekarang merujuk ke global Roblox
        for k, v in next, properties or {} do
            obj[k] = v
        end
        return obj
    end

    Ctx.Instance = InstanceHelper
end