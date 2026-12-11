return function(Ctx)
    local Create   = Ctx.Instance.create
    local library  = Ctx.Library
    local Elements = Ctx.Elements or {}
    Ctx.Elements   = Elements

    -- Helper: resolve default Color3 safely dari config (handle boolean/number/nil)
    local function resolveColor3(input, fallback)
        if typeof(input) == "Color3" then return input end
        return fallback or Color3.fromRGB(255, 0, 0)
    end

    function Elements.colorpicker(option, parentContainer)
        local defaultColor = resolveColor3(option.Default)
        local hue, sat, brightness = Color3.toHSV(defaultColor)

        local colFrameParent = Create("Frame", {
            Parent                = parentContainer,
            Size                  = UDim2.new(1, 0, 0, 38),
            BackgroundTransparency = 1,
            Name                  = "_ColorPickerHolder_",
            AutomaticSize         = Enum.AutomaticSize.None,
            ZIndex                = 12 + Ctx.zindex,
        })

        local colFrame = Create("Frame", {
            Parent                = colFrameParent,
            Size                  = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Name                  = "",
            AutomaticSize         = Enum.AutomaticSize.None,
            ZIndex                = 12 + Ctx.zindex,
        })

        Create("UIPadding", {
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            Parent        = colFrame,
        })

        local colLayout = Instance.new("UIListLayout")
        colLayout.FillDirection       = Enum.FillDirection.Vertical
        colLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        colLayout.VerticalAlignment   = Enum.VerticalAlignment.Top
        colLayout.Padding             = UDim.new(0, 5)
        colLayout.SortOrder           = Enum.SortOrder.LayoutOrder
        colLayout.Parent              = colFrame

        local ColorPicker = Instance.new("TextButton")
        ColorPicker.AnchorPoint   = Vector2.new(1, 0.5)
        ColorPicker.Name          = "ColorPicker"
        ColorPicker.Parent        = nil  -- akan di-set ke PickerDescription di bawah
        ColorPicker.Position      = UDim2.new(1, 0, 0.5, 0)
        ColorPicker.Size          = UDim2.new(0, 57, 1, 0)
        ColorPicker.Font          = Enum.Font.SourceSans
        ColorPicker.Text          = ""
        ColorPicker.TextColor3    = Color3.fromRGB(0, 0, 0)
        ColorPicker.TextSize      = 14
        ColorPicker.ZIndex        = 2 + Ctx.zindex

        Create("UICorner", { Parent = ColorPicker, Name = "PickerCorner", CornerRadius = UDim.new(0, 2) })

        local PickerDescription = Instance.new("TextLabel")
        PickerDescription.AnchorPoint           = Vector2.new(0, 0.5)
        PickerDescription.Name                  = "PickerTitle"
        PickerDescription.Parent                = colFrame
        PickerDescription.BackgroundColor3      = Color3.fromRGB(255, 255, 255)
        PickerDescription.BackgroundTransparency = 1
        PickerDescription.Position              = UDim2.new(0, 0, 0.5, 0)
        PickerDescription.Size                  = UDim2.new(1, 0, 0, 26)
        PickerDescription.Font                  = Enum.Font.SourceSans
        PickerDescription.Text                  = option.Title
        PickerDescription.TextColor3            = Color3.fromRGB(245, 246, 250)
        PickerDescription.TextSize              = 16
        PickerDescription.TextXAlignment        = Enum.TextXAlignment.Left
        PickerDescription.ZIndex                = 2 + Ctx.zindex

        ColorPicker.Parent = PickerDescription

        -- // Floating mode: drag handle // --
        local dragColFrame, dragColTitle
        if option.Floating then
            dragColFrame = Instance.new("Frame")
            dragColFrame.Name             = "FloatingColorPicker"
            dragColFrame.Parent           = Ctx.ScreenGui
            dragColFrame.Size             = UDim2.new(0, 192, 0, 33)
            dragColFrame.BackgroundColor3 = Color3.fromRGB(53, 59, 72)
            dragColFrame.BorderColor3     = Color3.fromRGB(53, 59, 72)
            dragColFrame.Active           = true
            dragColFrame.ZIndex           = 10 + Ctx.zindex
            dragColFrame.Visible          = false

            dragColTitle = Instance.new("TextLabel")
            dragColTitle.Name                  = "DragTitle"
            dragColTitle.Parent                = dragColFrame
            dragColTitle.BackgroundColor3      = Color3.fromRGB(255, 255, 255)
            dragColTitle.BackgroundTransparency = 1
            dragColTitle.Position              = UDim2.new(0, 5, 0, 0)
            dragColTitle.Size                  = UDim2.new(1, -30, 1, 0)
            dragColTitle.Font                  = Enum.Font.SourceSans
            dragColTitle.Text                  = tostring(option.Title)
            dragColTitle.TextColor3            = Color3.fromRGB(245, 246, 250)
            dragColTitle.TextSize              = 14
            dragColTitle.ZIndex                = 10 + Ctx.zindex
            dragColTitle.TextWrapped           = false
            dragColTitle.Active                = false
            dragColTitle.TextXAlignment        = Enum.TextXAlignment.Left

            Ctx.Drag.make(dragColFrame, dragColFrame)
        end

        -- // Main colorpicker frame // --
        local ColorPickerFrame = Instance.new("Frame")
        ColorPickerFrame.Name             = "ColorPickerFrame"
        ColorPickerFrame.Parent           = option.Floating and dragColFrame or colFrame
        ColorPickerFrame.BackgroundColor3 = Color3.fromRGB(47, 54, 64)
        ColorPickerFrame.BorderColor3     = Color3.fromRGB(47, 54, 64)
        ColorPickerFrame.Position         = option.Floating and UDim2.new(0, 0, 1, 0) or UDim2.new(0, 0, 0, 31)
        ColorPickerFrame.Size             = UDim2.new(1, 0, 0, 155)
        ColorPickerFrame.ZIndex           = 10 + Ctx.zindex
        ColorPickerFrame.Active           = true
        ColorPickerFrame.Visible          = false

        -- ✅ fix: padding sebelumnya parent ke ColorPickerFrame yang belum ada.
        -- Sekarang padding diapply ke dragColFrame supaya ColorPickerFrame tidak overlap handle.
        if option.Floating and dragColFrame then
            local colPaddingLayout = Instance.new("UIPadding")
            colPaddingLayout.Parent        = dragColFrame
            colPaddingLayout.PaddingBottom = UDim.new(0, 5)
            colPaddingLayout.PaddingTop    = UDim.new(0, 5)
            colPaddingLayout.PaddingRight  = UDim.new(0, 5)
            colPaddingLayout.PaddingLeft   = UDim.new(0, 5)
        end

        -- // Rainbow toggle // --
        local ToggleRGB = Instance.new("TextButton")
        ToggleRGB.AnchorPoint      = Vector2.new(1, 0)
        ToggleRGB.Name             = "ToggleRGB"
        ToggleRGB.Parent           = ColorPickerFrame
        ToggleRGB.BackgroundColor3 = Color3.fromRGB(47, 54, 64)
        ToggleRGB.BorderColor3     = Color3.fromRGB(113, 128, 147)
        ToggleRGB.Position         = UDim2.new(1, 0, 0, 112)
        ToggleRGB.Size             = UDim2.new(0, 22, 0, 22)
        ToggleRGB.Font             = Enum.Font.SourceSans
        ToggleRGB.Text             = ""
        ToggleRGB.TextColor3       = Color3.fromRGB(0, 0, 0)
        ToggleRGB.TextSize         = 14
        ToggleRGB.ZIndex           = 10 + Ctx.zindex

        local ToggleFiller_2 = Instance.new("Frame")
        ToggleFiller_2.Name             = "ToggleFiller"
        ToggleFiller_2.Parent           = ToggleRGB
        ToggleFiller_2.BackgroundColor3 = Color3.fromRGB(76, 209, 55)
        ToggleFiller_2.BorderColor3     = Color3.fromRGB(47, 54, 64)
        ToggleFiller_2.Position         = UDim2.new(0, 5, 0, 5)
        ToggleFiller_2.Size             = UDim2.new(0, 12, 0, 12)
        ToggleFiller_2.ZIndex           = 10 + Ctx.zindex
        ToggleFiller_2.Visible          = false

        local TextLabel = Instance.new("TextLabel")
        TextLabel.Parent                = ColorPickerFrame
        TextLabel.BackgroundColor3      = Color3.fromRGB(255, 255, 255)
        TextLabel.BackgroundTransparency = 1
        TextLabel.Position              = UDim2.new(0, 0, 0, 112)
        TextLabel.Size                  = UDim2.new(0, 106, 0, 22)
        TextLabel.Font                  = Enum.Font.SourceSans
        TextLabel.Text                  = "Rainbow"
        TextLabel.TextColor3            = Color3.fromRGB(245, 246, 250)
        TextLabel.TextSize              = 16
        TextLabel.TextXAlignment        = Enum.TextXAlignment.Left
        TextLabel.ZIndex                = 10 + Ctx.zindex

        -- // SV canvas + hue slider // --
        local Canvas = Instance.new("Frame")
        Canvas.Name             = "Canvas"
        Canvas.Parent           = ColorPickerFrame
        Canvas.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Canvas.Position         = UDim2.new(0, 0, 0, 0)
        Canvas.Size             = UDim2.new(1, -32, 0, 80)
        Canvas.Active           = true
        Canvas.ZIndex           = 10 + Ctx.zindex

        local CanvasGradient = Instance.new("UIGradient")
        CanvasGradient.Name   = "CanvasGradient"
        CanvasGradient.Parent = Canvas

        local BlackOverlay = Instance.new("ImageLabel")
        BlackOverlay.Name                  = "BlackOverlay"
        BlackOverlay.Parent                = Canvas
        BlackOverlay.BackgroundColor3      = Color3.fromRGB(255, 255, 255)
        BlackOverlay.BackgroundTransparency = 1
        BlackOverlay.Size                  = UDim2.new(1, 0, 1, 0)
        BlackOverlay.Image                 = "rbxassetid://5107152095"
        BlackOverlay.ZIndex                = 10 + Ctx.zindex

        Create("UICorner", { Parent = Canvas, Name = "UICorner", CornerRadius = UDim.new(0, 2) })

        local Cursor = Instance.new("ImageLabel")
        Cursor.Name                  = "Cursor"
        Cursor.Parent                = Canvas
        Cursor.BackgroundColor3      = Color3.fromRGB(255, 255, 255)
        Cursor.BackgroundTransparency = 1
        Cursor.Size                  = UDim2.new(0, 8, 0, 8)
        Cursor.Image                 = "rbxassetid://5100115962"
        Cursor.ZIndex                = 10 + Ctx.zindex

        local Color = Instance.new("Frame")
        Color.Name             = "Color"
        Color.Parent           = ColorPickerFrame
        Color.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Color.Position         = UDim2.new(1, -25, 0, 0)
        Color.Size             = UDim2.new(0, 25, 0, 80)
        Color.BorderMode       = Enum.BorderMode.Inset
        Color.Active           = true
        Color.ZIndex           = 10 + Ctx.zindex

        local ColorGradient = Instance.new("UIGradient")
        ColorGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.82, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
        })
        ColorGradient.Name     = "ColorGradient"
        ColorGradient.Rotation = 90
        ColorGradient.Parent   = Color

        Create("UICorner", { Parent = Color, Name = "ColorCorner", CornerRadius = UDim.new(0, 2) })

        local ColorSlider = Instance.new("Frame")
        ColorSlider.Name             = "ColorSlider"
        ColorSlider.Parent           = Color
        ColorSlider.BackgroundColor3 = Color3.fromRGB(245, 246, 250)
        ColorSlider.BorderColor3     = Color3.fromRGB(245, 246, 250)
        ColorSlider.Position         = UDim2.new(0, -1, 0, 0)
        ColorSlider.Size             = UDim2.new(1, 2, 0, 3)
        ColorSlider.Active           = true
        ColorSlider.ZIndex           = 10 + Ctx.zindex

        Cursor.AnchorPoint      = Vector2.new(0.5, 0.5)
        ColorSlider.AnchorPoint = Vector2.new(0, 0.5)

        -- // Init visual state // --
        CanvasGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromHSV(hue, 1, 1)),
        })
        Cursor.Position      = UDim2.new(sat, -4, 1 - brightness, -4)
        ColorSlider.Position = UDim2.new(0, -1, hue, 0)

        -- // RGB boxes // --
        local function createRGBBox(name, xOffset, defaultText)
            local box = Instance.new("TextBox")
            box.Name             = name
            box.Parent           = ColorPickerFrame
            box.BackgroundColor3 = Color3.fromRGB(53, 59, 72)
            box.Position         = UDim2.new(0, xOffset, 0, 85)
            box.Size             = UDim2.new(0, 32, 0, 22)
            box.Font             = Enum.Font.SourceSans
            box.Text             = defaultText
            box.TextColor3       = Color3.fromRGB(245, 246, 250)
            box.TextSize         = 13
            box.ZIndex           = 10 + Ctx.zindex
            box.ClearTextOnFocus = false

            local stroke = Instance.new("UIStroke")
            stroke.Parent          = box
            stroke.Color           = Color3.fromRGB(113, 128, 147)
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            return box
        end

        local RInput = createRGBBox("RInput", 0, "255")
        local GInput = createRGBBox("GInput", 36, "0")
        local BInput = createRGBBox("BInput", 72, "0")

        local function setRGBText(color)
            RInput.Text = tostring(math.round(color.R * 255))
            GInput.Text = tostring(math.round(color.G * 255))
            BInput.Text = tostring(math.round(color.B * 255))
        end

        ColorPicker.BackgroundColor3 = defaultColor
        setRGBText(defaultColor)

        -- // Rainbow tick // --
        local con = nil
        local stepService = Ctx.Services.RunService.RenderStepped

        local function stopRainbow()
            if con then
                con:Disconnect()
                con = nil
            end
        end

        local function updatePicker(h, s, v, skipRainbowStop, triggerCallback)
            if option._isLocked and option:_isLocked() then return end

            if not skipRainbowStop then
                ToggleFiller_2.Visible = false
                stopRainbow()
            end

            hue, sat, brightness = h, s, v
            local color = Color3.fromHSV(hue, sat, brightness)

            option.Value = color
            if option.Flag and library and library.Flags then
                library.Flags[option.Flag] = color
            end

            CanvasGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1.00, Color3.fromHSV(hue, 1, 1)),
            })

            Cursor.Position      = UDim2.new(sat, 0, 1 - brightness, 0)
            ColorSlider.Position = UDim2.new(0, -1, hue, 0)

            ColorPicker.BackgroundColor3 = color
            setRGBText(color)

            if triggerCallback ~= false then
                Ctx.Callback.exec(option.Callback, option, color)
            end
        end

        local function startRainbow()
            stopRainbow()
            con = stepService:Connect(function()
                if ToggleFiller_2.Visible then
                    local hue2 = (os.clock() % 5) / 5
                    updatePicker(hue2, 1, 1, true, true)
                else
                    stopRainbow()
                end
            end)
        end

        -- Kalau Default = true → langsung rainbow mode
        if option.Default and type(option.Default) == "boolean" then
            ToggleFiller_2.Visible = true
            startRainbow()
        end

        -- // Canvas drag (SV) // --
        Ctx.SafeConnect(Canvas.InputBegan, function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
               and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            if Ctx.activeInteraction ~= nil then return end
            Ctx.activeInteraction = Canvas

            local moveConn, releaseConn

            local function updateCanvas(inputObj)
                if Canvas.AbsoluteSize.X == 0 or Canvas.AbsoluteSize.Y == 0 then return end
                local relX = math.clamp((inputObj.Position.X - Canvas.AbsolutePosition.X) / Canvas.AbsoluteSize.X, 0, 1)
                local relY = math.clamp((inputObj.Position.Y - Canvas.AbsolutePosition.Y) / Canvas.AbsoluteSize.Y, 0, 1)
                updatePicker(hue, relX, 1 - relY, false, true)
            end

            updateCanvas(input)

            moveConn = Ctx.Services.UserInputService.InputChanged:Connect(function(moveInput)
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement
                   or moveInput.UserInputType == Enum.UserInputType.Touch then
                    updateCanvas(moveInput)
                end
            end)

            releaseConn = Ctx.Services.UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1
                   or endInput.UserInputType == Enum.UserInputType.Touch then
                    Ctx.activeInteraction = nil
                    if moveConn then moveConn:Disconnect() end
                    if releaseConn then releaseConn:Disconnect() end
                end
            end)
        end)

        -- // Hue slider drag // --
        Ctx.SafeConnect(Color.InputBegan, function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
               and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            if Ctx.activeInteraction ~= nil then return end
            Ctx.activeInteraction = Color

            local moveConn, releaseConn

            local function updateHue(inputObj)
                if Color.AbsoluteSize.Y == 0 then return end
                local relY = math.clamp((inputObj.Position.Y - Color.AbsolutePosition.Y) / Color.AbsoluteSize.Y, 0, 1)
                updatePicker(relY, sat, brightness, false, true)
            end

            updateHue(input)

            moveConn = Ctx.Services.UserInputService.InputChanged:Connect(function(moveInput)
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement
                   or moveInput.UserInputType == Enum.UserInputType.Touch then
                    updateHue(moveInput)
                end
            end)

            releaseConn = Ctx.Services.UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1
                   or endInput.UserInputType == Enum.UserInputType.Touch then
                    Ctx.activeInteraction = nil
                    if moveConn then moveConn:Disconnect() end
                    if releaseConn then releaseConn:Disconnect() end
                end
            end)
        end)

        -- // RGB input // --
        local function updateFromRGB()
            local r = math.clamp(tonumber(RInput.Text) or 0, 0, 255)
            local g = math.clamp(tonumber(GInput.Text) or 0, 0, 255)
            local b = math.clamp(tonumber(BInput.Text) or 0, 0, 255)

            local newColor = Color3.fromRGB(r, g, b)
            local h, s, v  = Color3.toHSV(newColor)
            updatePicker(h, s, v, false, true)
        end

        Ctx.SafeConnect(RInput.FocusLost, updateFromRGB)
        Ctx.SafeConnect(GInput.FocusLost, updateFromRGB)
        Ctx.SafeConnect(BInput.FocusLost, updateFromRGB)

        -- // Rainbow toggle // --
        Ctx.SafeConnect(ToggleRGB.MouseButton1Down, function()
            ToggleFiller_2.Visible = not ToggleFiller_2.Visible
            if ToggleFiller_2.Visible then
                startRainbow()
            else
                stopRainbow()
            end
        end)

        Ctx.SafeConnect(ColorPickerFrame.AncestryChanged, function(_, parent)
            if not parent then stopRainbow() end
        end)

        Ctx.Lock.attach(option, colFrameParent, option)

        -- // Public API // --
        function option:SetValue(color, skipRainbowStop)
            if option._isLocked and option:_isLocked() then return end

            if typeof(color) == "Color3" then
                local h, s, v = Color3.toHSV(color)
                updatePicker(h, s, v, skipRainbowStop, true)
            elseif type(color) == "boolean" then
                ToggleFiller_2.Visible = color
                if color then startRainbow() else stopRainbow() end
            end
        end

        function option:Close()
            if option.Floating and dragColFrame then
                dragColFrame.Visible = false
            end
            ColorPickerFrame.Visible    = false
            colFrame.AutomaticSize      = Enum.AutomaticSize.None
            colFrameParent.AutomaticSize = Enum.AutomaticSize.None
        end

        function option:Open()
            for _, otherCol in ipairs(Ctx.colorPickers) do
                if otherCol ~= option and otherCol.Close then
                    otherCol:Close()
                end
            end

            if option.Floating and dragColFrame then
                dragColFrame.Visible    = true
                ColorPickerFrame.Visible = true

                task.defer(function()
                    if not ColorPicker or not dragColFrame or not dragColFrame.Parent then return end
                    local dropAbs = ColorPicker.AbsolutePosition

                    -- ✅ fix: ScreenGui tidak punya AbsolutePosition
                    local parentAbs = Vector2.zero
                    local p = dragColFrame.Parent
                    if p and p:IsA("GuiObject") then
                        parentAbs = p.AbsolutePosition
                    end

                    dragColFrame.Position = UDim2.fromOffset(dropAbs.X - parentAbs.X, dropAbs.Y - parentAbs.Y)
                end)
            else
                colFrame.AutomaticSize       = Enum.AutomaticSize.Y
                colFrameParent.AutomaticSize = Enum.AutomaticSize.Y
                ColorPickerFrame.Visible     = true
            end
        end

        function option:SetTitle(newTitle)
            option.Title           = newTitle
            PickerDescription.Text = tostring(newTitle)
            if dragColTitle then
                dragColTitle.Text = tostring(newTitle)
            end
        end

        table.insert(Ctx.colorPickers, option)

        Ctx.SafeConnect(ColorPicker.MouseButton1Click, function()
            if ColorPickerFrame.Visible then
                option:Close()
            else
                option:Open()
            end
        end)

        option.Instance = colFrameParent
        return option
    end
end