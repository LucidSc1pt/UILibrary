return function(Ctx)
    local Elements = Ctx.Elements or {}
    local library  = Ctx.Library
    Ctx.Elements   = Elements

    local function resolveTheme()
        return library.Themes[library.SelectedTheme] or library.Themes.Default
    end

    -- Ambil nilai pertama yang BUKAN nil (bukan truthy) — fix falsy loss
    local function pick(config, keys, default)
        for _, k in ipairs(keys) do
            if config[k] ~= nil then return config[k] end
        end
        return default
    end

    local function normalizeConfig(config)
        if type(config) == "table" then return config end
        if type(config) == "string" then return { Title = config } end
        return {}
    end

    function Ctx.Inject(targetContainer, parentUI, winConfig)
        function targetContainer:AddButton(config)
            config = normalizeConfig(config)
            config.Title    = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "Button")
            config.Callback = pick(config, {"Callback", "callback"}, function() end)
            return Elements.button(config, parentUI)
        end

        function targetContainer:AddToggle(config)
            config = normalizeConfig(config)
            config.Title    = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "Toggle")
            config.Default  = pick(config, {"Default", "Value", "default", "value"}, false)
            config.Delay    = pick(config, {"Delay", "delay"}, 0)
            config.Flag     = pick(config, {"Flag", "flag"}, config.Title)
            config.Callback = pick(config, {"Callback", "callback"}, function() end)
            if Ctx.Flags and Ctx.Flags.register then Ctx.Flags.register(config) end
            return Elements.toggle(config, parentUI)
        end

        function targetContainer:AddLabel(config)
            config = normalizeConfig(config)
            config.Title      = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "Label")
            config.XAlignment = pick(config, {"XAlignment", "xAlignment", "xalignment"}, "Left")
            config.Color      = pick(config, {"Color", "color"}, Color3.new(1, 1, 1))
            config.ColorTime  = pick(config, {"ColorTime", "colorTime", "colortime"}, 0.01)
            return Elements.label(config, parentUI)
        end

        function targetContainer:AddDivider(config)
            config = normalizeConfig(config)
            local theme = resolveTheme()
            config.Title      = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "")
            config.XAlignment = pick(config, {"XAlignment", "xAlignment", "xalignment"}, "Left")
            config.Size       = pick(config, {"Size", "size"}, UDim2.new(1, 0, 0, 1))
            config.Color      = pick(config, {"Color", "color"}, theme.ElementDivider or Color3.fromRGB(60, 64, 72))
            config.TextColor  = pick(config, {"TextColor", "textColor", "textcolor"}, theme.ElementDividerText or Color3.fromRGB(245, 246, 250))
            return Elements.divider(config, parentUI)
        end

        function targetContainer:AddTextBox(config)
    		config = normalizeConfig(config)
    		config.Title           = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "TextBox")
    		config.TextDisappear   = pick(config, {"TextDisappear", "ClearText", "textDisappear", "clearText"}, false)
    		config.Default         = pick(config, {"Default", "Value", "default", "value"}, "")
    		config.Flag            = pick(config, {"Flag", "flag"}, config.Title)
    		config.Callback        = pick(config, {"Callback", "callback"}, function() end)

    		config.OnChange        = config.OnChange or config.onChange
    		config.OnChangeDebounce = config.OnChangeDebounce or config.onChangeDebounce or 0.15
    		config.OnSubmit        = config.OnSubmit or config.onSubmit
    		config.SubmitOnBlur    = config.SubmitOnBlur or config.submitOnBlur or false
    		config.MultiLine       = config.MultiLine or config.multiLine or false
    		config.Lines           = config.Lines or config.lines
    		config.PlaceholderText = config.PlaceholderText or config.placeholderText or config.placeholder
    		config.TextLimit       = config.TextLimit or config.textLimit or config.maxLength
    		config.NumericOnly     = config.NumericOnly or config.numericOnly or false
    		config.TextSize        = config.TextSize or config.textSize or 14

    		if Ctx.Flags and Ctx.Flags.register then Ctx.Flags.register(config) end
    		return Elements.textbox(config, parentUI)
		end

        function targetContainer:AddSlider(config)
            config = normalizeConfig(config)
            config.Title     = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "Slider")
            config.Min       = pick(config, {"Min", "min"}, 1)
            config.Max       = pick(config, {"Max", "max"}, 100)
            config.Increment = pick(config, {"Increment", "increment"}, 1)
            config.Default   = pick(config, {"Default", "Value", "default", "value"}, config.Max / 2)
            config.Flag      = pick(config, {"Flag", "flag"}, config.Title)
            config.Callback  = pick(config, {"Callback", "callback"}, function() end)
            if Ctx.Flags and Ctx.Flags.register then Ctx.Flags.register(config) end
            return Elements.slider(config, parentUI)
        end

        function targetContainer:AddDropdown(config)
            config = normalizeConfig(config)
            config.Title       = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "Dropdown")
            config.Items       = pick(config, {"Items", "items"}, {})
            config.MultiSelect = pick(config, {"MultiSelect", "multiSelect"}, false)
            config.Floating    = pick(config, {"Floating", "floating"}, false)
            config.Flag        = pick(config, {"Flag", "flag"}, config.Title)
            config.Callback    = pick(config, {"Callback", "callback"}, function() end)
            config.Default     = pick(config, {"Default", "default"}, config.MultiSelect and {} or nil)
            if Ctx.Flags and Ctx.Flags.register then Ctx.Flags.register(config) end
            return Elements.dropdown(config, parentUI)
        end

        function targetContainer:AddColorPicker(config)
            config = normalizeConfig(config)
            config.Title    = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "Color Picker")
            config.Default  = pick(config, {"Default", "default"}, Color3.fromRGB(255, 0, 0))
            config.Floating = pick(config, {"Floating", "floating"}, false)
            config.Flag     = pick(config, {"Flag", "flag"}, config.Title)
            config.Callback = pick(config, {"Callback", "callback"}, function() end)
            if Ctx.Flags and Ctx.Flags.register then Ctx.Flags.register(config) end
            return Elements.colorpicker(config, parentUI)
        end

        function targetContainer:AddKeybind(config)
            config = normalizeConfig(config)
            config.Title    = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "Keybind")
            config.Default  = pick(config, {"Default", "Value", "default", "value"}, "F")
            config.Mode     = pick(config, {"Mode", "mode"}, "Toggle")
            config.Modifier = pick(config, {"Modifier", "modifier"}, nil)
            config.Flag     = pick(config, {"Flag", "flag"}, config.Title)
            config.Callback = pick(config, {"Callback", "callback"}, function() end)
            if Ctx.Flags and Ctx.Flags.register then Ctx.Flags.register(config) end
            return Elements.keybind(config, parentUI)
        end

        function targetContainer:AddGroup(config)
            config = normalizeConfig(config)
            config.Title       = pick(config, {"Title", "Name", "Text", "title", "name", "text"}, "Group Box")
            config.Collapsible = pick(config, {"Collapsible", "collapsible"}, false)
            -- ✅ fix: Open=false harus tetap false
            if config.Open == nil then
                config.Open = true
            end

            local groupController, contentHolder = Ctx.Group.make(config, parentUI)
            local groupObj = groupController or config
            Ctx.Inject(groupObj, contentHolder, winConfig)
            return groupObj
        end

        function targetContainer:AddColumns(config)
            config = normalizeConfig(config)
            config.Count = pick(config, {"Count", "count"}, 2)

            local colFrames = Elements.columns(config, parentUI)

            local columnObjs = {}
            for i = 1, config.Count do
                local colObj = {}
                Ctx.Inject(colObj, colFrames[i], winConfig)
                table.insert(columnObjs, colObj)
            end

            return table.unpack(columnObjs)
        end

        function targetContainer:AddGrid(config)
            config = normalizeConfig(config)
            config.CellSize    = pick(config, {"CellSize", "cellSize"}, UDim2.new(0, 80, 0, 80))
            config.CellPadding = pick(config, {"CellPadding", "cellPadding"}, UDim2.new(0, 6, 0, 6))

            local gridController, gridHolder = Elements.grid(config, parentUI)
            local gridObj = gridController or config
            Ctx.Inject(gridObj, gridHolder, winConfig)
            return gridObj
        end

        return targetContainer
    end
end