return function(Ctx)
    local Instance = {}

    function Instance.create(className, properties)
        local obj = Instance.new(className)
        for k, v in next, properties or {} do
            obj[k] = v
        end
        return obj
    end

    Ctx.Instance = Instance
end