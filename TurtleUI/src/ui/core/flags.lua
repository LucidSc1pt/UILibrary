return function(Ctx)
    local Flags = {}

    function Flags.register(config, controller)
        if not config.Flag then return end
        local library = Ctx.Library

        if library.Flags[config.Flag] ~= nil and library.IsDebug then
            warn("[Turtle] Duplicate flag: '" .. tostring(config.Flag) ..
                 "' di '" .. tostring(config.Title) ..
                 "' | yang lama bakal kepake, yang baru di-skip")
            library.Elements[config.Flag] = library.Elements[config.Flag] or (controller or config)
            return
        end

        library.Elements[config.Flag] = controller or config
        library.Flags[config.Flag]    = config.Default
    end

    Ctx.Flags = Flags
end