return function(Ctx)
    local Create   = Ctx.Instance.create
    local library  = Ctx.Library
    local Elements = Ctx.Elements or {}
    Ctx.Elements = Elements

    function Elements.slider(option, parent)
        -- // Defaults — cegah division by zero & nil arithmetic // --
        option.Min       = option.Min or 0
        option.Max       = option.Max or 100
        option.Increment = (option.Increment and option.Increment > 0) and option.Increment or 1
        if type(option.Default) ~= "number" then
            option.Default = option.Min
        end

        local offset       = 70
        local defaultAlpha = math.clamp((option.Default - option.Min) / (option.Max - option.Min), 0, 1)
        local isdragging   = false       -- ✅ fix: local, bukan global

        local sliFrameParent = Create("Frame", {
            Parent                = parent,
            Size                  = UDim2.new(1, 0, 0, 60),
            BackgroundTransparency = 1,
            Name                  = "_SliderHolder_",
            ZIndex                = 12 + Ctx.zindex,
        })

        local sliFrame = Create("Frame", {
            Parent                = sliFrameParent,
            Size                  = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Name                  = "",
            ZIndex                = 12 + Ctx.zindex,
        })

        Create("UIPadding", {
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            Parent        = sliFrame,
        })

        local Slider        = Instance.new("Frame")
        local SliderButton  = Instance.new("Frame")
        local Description   = Instance.new("TextLabel")
        local SilderFiller  = Instance.new("Frame")
        local Current       = Instance.new("TextBox")

        local function snapToIncrement(val)
            local stepped = math.round((val - option.Min) / option.Increment) * option.Increment + option.Min
            return math.clamp(stepped, option.Min, option.Max)
        end

        local function updateSliderFromValue(val)
            local snappedValue = snapToIncrement(val)
            local alpha        = (snappedValue - option.Min) / (option.Max - option.Min)

            SliderButton.Position = UDim2.new(alpha, 0, 0.5, 0)
            SilderFiller.Size     = UDim2.new(alpha, 0, 1, 0)
            Current.Text          = tostring(snappedValue)
            return snappedValue
        end

        -- // Stepped: single callback, guard by isdragging // --
        local dragConn = Ctx.Stepped:Connect(function()
            if not isdragging or not Slider.Parent then return end
            local sliderWidth = Slider.AbsoluteSize.X - 20
            local mousePosX   = Ctx.Mouse.X - Slider.AbsolutePosition.X - 20
            local alpha       = math.clamp(mousePosX / sliderWidth, 0, 1)

            local rawValue     = Ctx.Utility.Lerp(option.Min, option.Max, alpha)
            local snappedValue = snapToIncrement(rawValue)
            local snappedAlpha = (snappedValue - option.Min) / (option.Max - option.Min)

            SliderButton.Position = UDim2.new(snappedAlpha, 0, 0.5, 0)
            SilderFiller.Size     = UDim2.new(snappedAlpha, 0, 1, 0)
            Current.Text          = tostring(snappedValue)
        end)
        Ctx.GiveSignal(dragConn)

        local function SliderMovement(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
               or input.UserInputType == Enum.UserInputType.Touch then
                isdragging = true
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        isdragging = false
                    end
                end)
            end
        end

        local function SliderEnd(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
               or input.UserInputType == Enum.UserInputType.Touch then
                isdragging = false
                local val = tonumber(Current.Text) or option.Default
                option:SetValue(val)
            end
        end

        Slider.Name             = "Slider"
        Slider.Parent           = sliFrame
        Slider.Active           = true
        Slider.BackgroundColor3 = Color3.fromRGB(47, 54, 64)
        Slider.BorderColor3     = Color3.fromRGB(113, 128, 147)
        Slider.Position         = UDim2.new(0, 0, 0.5, 0)
        Slider.Size             = UDim2.new(1, 0, 0, 6)
        Slider.ZIndex           = 12 + Ctx.zindex
        Ctx.SafeConnect(Slider.InputBegan, SliderMovement)
        Ctx.SafeConnect(Slider.InputEnded, SliderEnd)

        SliderButton.AnchorPoint      = Vector2.new(0.5, 0.5)
        SliderButton.Position         = UDim2.new(defaultAlpha, 0, 0.5, 0)
        SliderButton.Name             = "SliderButton"
        SliderButton.Active           = true
        SliderButton.Parent           = Slider
        SliderButton.BackgroundColor3 = Color3.fromRGB(53, 59, 72)
        SliderButton.BorderColor3     = Color3.fromRGB(113, 128, 147)
        SliderButton.Size             = UDim2.new(0, 6, 0, 22)
        SliderButton.ZIndex           = 13 + Ctx.zindex
        Ctx.SafeConnect(SliderButton.InputBegan, SliderMovement)
        Ctx.SafeConnect(SliderButton.InputEnded, SliderEnd)

        Current.AnchorPoint           = Vector2.new(1, 0)
        Current.Name                  = "Current"
        Current.Parent                = sliFrame
        Current.BackgroundColor3      = Color3.fromRGB(35, 40, 48)
        Current.BackgroundTransparency = 1
        Current.BorderColor3          = Color3.fromRGB(113, 128, 147)
        Current.Position              = UDim2.new(1, 0, 0, 0)
        Current.Size                  = UDim2.new(0, 45, 0, 20)
        Current.Font                  = Enum.Font.SourceSans
        Current.Text                  = tostring(option.Default)
        Current.TextColor3            = Color3.fromRGB(220, 221, 225)
        Current.TextSize              = 14
        Current.ZIndex                = 12 + Ctx.zindex
        Current.ClearTextOnFocus      = false

        Ctx.SafeConnect(Current.FocusLost, function()
            local inputNum = tonumber(Current.Text)
            if inputNum then
                local finalVal = updateSliderFromValue(inputNum)
                option:SetValue(finalVal)
            else
                Current.Text = tostring(snapToIncrement(
                    Ctx.Utility.Lerp(option.Min, option.Max, SliderButton.Position.X.Scale)
                ))
            end
        end)

        Description.AnchorPoint           = Vector2.new(0, 0)
        Description.Name                  = "Description"
        Description.Parent                = sliFrame
        Description.BackgroundColor3      = Color3.fromRGB(255, 255, 255)
        Description.BackgroundTransparency = 1
        Description.Position              = UDim2.new(0, 0, 0, 0)
        Description.Size                  = UDim2.new(0, 180, 0, 21)
        Description.Font                  = Enum.Font.SourceSans
        Description.Text                  = option.Title
        Description.TextColor3            = Color3.fromRGB(245, 246, 250)
        Description.TextSize              = 16
        Description.TextXAlignment        = Enum.TextXAlignment.Left
        Description.ZIndex                = 12 + Ctx.zindex

        SilderFiller.Name             = "SilderFiller"
        SilderFiller.Parent           = Slider
        SilderFiller.BackgroundColor3 = Color3.fromRGB(76, 209, 55)
        SilderFiller.Size             = UDim2.new(defaultAlpha, 0, 1, 0)
        SilderFiller.ZIndex           = 12 + Ctx.zindex

        Ctx.Lock.attach(option, sliFrameParent, option)

        function option:SetValue(value)
            if option._isLocked and option:_isLocked() then return end
            self.Default = value
            if self.Flag then
                library.Flags[self.Flag] = value
            end

            updateSliderFromValue(value)
            if type(self.Callback) == "function" then
                Ctx.Callback.exec(self.Callback, self, value)
            end
        end

        function option:SetTitle(newTitle)
            self.Title         = newTitle              -- ✅ fix: update state
            Description.Text   = tostring(newTitle)
        end

        option.Instance = sliFrameParent
        return option
    end
end