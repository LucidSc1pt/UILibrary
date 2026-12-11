return function(Ctx)
    local Create   = Ctx.Instance.create
    local library  = Ctx.Library
    local Elements = Ctx.Elements or {}
    Ctx.Elements   = Elements

    local MODIFIER_LIST = {
        "LeftShift", "RightShift",
        "LeftControl", "RightControl",
        "LeftAlt", "RightAlt",
    }
    local MODIFIER_SET = {}
    for _, name in ipairs(MODIFIER_LIST) do
        MODIFIER_SET[Enum.KeyCode[name]] = true
    end

    local function isModifier(keyCode)
        return MODIFIER_SET[keyCode] == true
    end

    local function isModifierHeld(modifierName)
        if not modifierName or modifierName == "" then return true end
        local modKey = Enum.KeyCode[modifierName]
        if not modKey then return true end
        return Ctx.Services.UserInputService:IsKeyDown(modKey)
    end

    local function keyCodeToString(key)
        if not key then return nil end
        if typeof(key) == "EnumItem" then return key.Name end
        return tostring(key)
    end

    function Elements.keybind(option, parent)
        local currentKey      = keyCodeToString(option.Default) or "F"
        local currentModifier = keyCodeToString(option.Modifier)
        local isCapturing     = false
        local value           = false
        local pressConn, releaseConn, captureConn, pollConn

        local kbFrameParent = Create("Frame", {
            Parent                = parent,
            Size                  = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            ZIndex                = 12 + Ctx.zindex,
            Name                  = "_KeybindHolder_",
        })

        local kbFrame = Create("Frame", {
            Parent                = kbFrameParent,
            Size                  = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ZIndex                = 12 + Ctx.zindex,
            Name                  = "",
        })

        Create("UIPadding", {
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            Parent        = kbFrame,
        })

        local KeybindTitle = Create("TextLabel", {
            AnchorPoint           = Vector2.new(0, 0.5),
            Name                  = "KeybindTitle",
            Parent                = kbFrame,
            BackgroundTransparency = 1,
            Position              = UDim2.new(0, 0, 0.5, 0),
            Size                  = UDim2.new(1, -95, 0, 26),
            Font                  = Enum.Font.SourceSans,
            Text                  = option.Title or "Keybind",
            TextColor3            = Color3.fromRGB(245, 246, 250),
            TextSize              = 16,
            TextWrapped           = true,
            TextXAlignment        = Enum.TextXAlignment.Left,
            ZIndex                = 12 + Ctx.zindex,
            Active                = false,
        })

        local KeybindButton = Create("TextButton", {
            AnchorPoint      = Vector2.new(1, 0.5),
            Parent           = kbFrame,
            BackgroundColor3 = Color3.fromRGB(53, 59, 72),
            BorderColor3     = Color3.fromRGB(113, 128, 147),
            Position         = UDim2.new(1, 0, 0.5, 0),
            Size             = UDim2.new(0, 90, 0, 26),
            Name             = "KeybindButton",
            Font             = Enum.Font.SourceSans,
            TextColor3       = Color3.fromRGB(245, 246, 250),
            TextSize         = 14,
            Text             = "",
            ZIndex           = 12 + Ctx.zindex,
        })

        local function refresh()
            if isCapturing then
                KeybindButton.Text = "Press key..."
            else
                local display = currentKey or "None"
                if currentModifier and currentModifier ~= "" then
                    display = currentModifier .. " + " .. display
                end
                KeybindButton.Text = display
            end
        end

        local function stopListeners()
            if pressConn and pressConn.Connected then pressConn:Disconnect() end
            if releaseConn and releaseConn.Connected then releaseConn:Disconnect() end
            pressConn, releaseConn = nil, nil
        end

        local function stopCapture()
            if captureConn and captureConn.Connected then captureConn:Disconnect() end
            if pollConn and pollConn.Connected then pollConn:Disconnect() end
            captureConn, pollConn = nil, nil
        end

        local function attachListeners()
            stopListeners()
            if not currentKey or currentKey == "" then return end

            local keyCode = Enum.KeyCode[currentKey]
            if not keyCode then return end

            pressConn = Ctx.Services.UserInputService.InputBegan:Connect(function(input, gp)
                if gp then return end
                if isCapturing then return end
                if input.KeyCode ~= keyCode then return end
                if not isModifierHeld(currentModifier) then return end

                if option.Mode == "Toggle" then
                    value = not value
                    Ctx.Callback.exec(option.Callback, option, value)
                elseif option.Mode == "Press" then
                    Ctx.Callback.exec(option.Callback, option, currentKey)
                elseif option.Mode == "Hold" then
                    if not value then
                        value = true
                        Ctx.Callback.exec(option.Callback, option, true)
                    end
                end
            end)
            Ctx.GiveSignal(pressConn)

            if option.Mode == "Hold" then
                releaseConn = Ctx.Services.UserInputService.InputEnded:Connect(function(input)
                    if input.KeyCode ~= keyCode then return end
                    if value then
                        value = false
                        Ctx.Callback.exec(option.Callback, option, false)
                    end
                end)
                Ctx.GiveSignal(releaseConn)
            end
        end

        local function startCapture()
            if isCapturing then return end
            isCapturing = true
            stopListeners()      -- ✅ cegah listener lama trigger saat capture
            refresh()

            local heldModifier = nil
            for _, name in ipairs(MODIFIER_LIST) do
                if Ctx.Services.UserInputService:IsKeyDown(Enum.KeyCode[name]) then
                    heldModifier = name
                    break
                end
            end

            captureConn = Ctx.Services.UserInputService.InputBegan:Connect(function(input, gp)
                if gp then return end
                if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

                local keyCode = input.KeyCode
                if keyCode == Enum.KeyCode.Unknown then return end

                if isModifier(keyCode) then
                    heldModifier = keyCode.Name
                    return
                end

                if keyCode == Enum.KeyCode.Escape and not heldModifier then
                    isCapturing = false
                    stopCapture()
                    refresh()
                    attachListeners()
                    return
                end

                currentKey      = keyCode.Name
                currentModifier = heldModifier

                isCapturing = false
                stopCapture()

                if option.Flag then
                    library.Flags[option.Flag] = currentKey
                end

                refresh()
                attachListeners()

                if type(option.OnChanged) == "function" then
                    Ctx.Callback.exec(option.OnChanged, option, currentKey, currentModifier)
                end
            end)
            Ctx.GiveSignal(captureConn)

            -- Poll modifier yang ditahan sebelum capture
            pollConn = Ctx.Services.RunService.Heartbeat:Connect(function()
                if not isCapturing then
                    if pollConn and pollConn.Connected then pollConn:Disconnect() end
                    pollConn = nil
                    return
                end
                for _, name in ipairs(MODIFIER_LIST) do
                    if Ctx.Services.UserInputService:IsKeyDown(Enum.KeyCode[name]) then
                        heldModifier = name
                        return
                    end
                end
                heldModifier = nil
            end)
            Ctx.GiveSignal(pollConn)
        end

        Ctx.SafeConnect(KeybindButton.MouseButton1Click, function()
            if option._isLocked and option:_isLocked() then return end
            if isCapturing then
                isCapturing = false
                stopCapture()
                refresh()
                attachListeners()
            else
                startCapture()
            end
        end)

        Ctx.Lock.attach(option, kbFrameParent, option)

        function option:SetValue(newKey, newModifier)
            if option._isLocked and option:_isLocked() then return end
            currentKey      = keyCodeToString(newKey)
            currentModifier = keyCodeToString(newModifier)
            if option.Flag then
                library.Flags[option.Flag] = currentKey
            end
            refresh()
            attachListeners()
        end

        function option:GetValue()
            return currentKey, currentModifier
        end

        function option:SetTitle(newTitle)
            option.Title      = newTitle
            KeybindTitle.Text = tostring(newTitle)
        end

        Ctx.SafeConnect(kbFrameParent.AncestryChanged, function(_, parent2)
            if not parent2 then
                stopListeners()
                stopCapture()
            end
        end)

        refresh()
        attachListeners()

        option.Instance = kbFrameParent
        return option
    end
end