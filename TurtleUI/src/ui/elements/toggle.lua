return function(Ctx)
    local Create   = Ctx.Instance.create
    local library  = Ctx.Library
    local Elements = Ctx.Elements or {}
    Ctx.Elements = Elements

    function Elements.toggle(option, parent)
        local togFrameParent = Create("Frame", {
            Parent                = parent,
            Size                  = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            ZIndex                = 12 + Ctx.zindex,
            Name                  = "_ToggleHolder_",
        })

        local togFrame = Create("Frame", {
            Parent                = togFrameParent,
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
            Parent        = togFrame,
        })

        local ToggleTitle = Create("TextLabel", {
            AnchorPoint           = Vector2.new(0, 0.5),
            Name                  = "ToggleTitle",
            Parent                = togFrame,
            BackgroundTransparency = 1,
            Position              = UDim2.new(0, 0, 0.5, 0),
            Size                  = UDim2.new(1, 0, 0, 26),
            Font                  = Enum.Font.SourceSans,
            Text                  = option.Title,
            TextColor3            = Color3.fromRGB(245, 246, 250),
            TextSize              = 16,
            TextWrapped           = true,
            TextXAlignment        = Enum.TextXAlignment.Left,
            ZIndex                = 12 + Ctx.zindex,
            Active                = false,
        })

        local ToggleButton = Create("TextButton", {
            AnchorPoint           = Vector2.new(1, 0.5),
            Parent                = togFrame,
            BackgroundTransparency = 1,
            Position              = UDim2.new(1, 0, 0.5, 0),
            Size                  = UDim2.new(0, 26, 0, 26),
            Name                  = "ToggleButton",
            ZIndex                = 12 + Ctx.zindex,
            Text                  = "",
        })

        Create("UIStroke", {
            Parent          = ToggleButton,
            Thickness       = 1,
            Color           = Color3.fromRGB(113, 128, 147),
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Enabled         = true,
        })

        local ToggleFiller = Create("Frame", {
            Name             = "ToggleFiller",
            AnchorPoint      = Vector2.new(0.5, 0.5),
            Parent           = ToggleButton,
            BackgroundColor3 = Color3.fromRGB(68, 189, 50),
            BorderSizePixel  = 0,
            Visible          = option.Default and true or false,
            ZIndex           = 12 + Ctx.zindex,
            Size             = UDim2.new(0.8, 0, 0.8, 0),
            Position         = UDim2.fromScale(0.5, 0.5),
        })

        Ctx.Lock.attach(option, togFrameParent, option)

        function option:SetValue(state)
            if option._isLocked and option:_isLocked() then return end
            self.Default = state
            if self.Flag then
                library.Flags[self.Flag] = state
            end

            if not self.Loop and type(self.Callback) == "function" then
                Ctx.Callback.exec(self.Callback, self, state)
            end

            if ToggleFiller then
                ToggleFiller.Visible = state
            end
        end

        function option:SetTitle(newTitle)
            self.Title     = newTitle
            ToggleTitle.Text = tostring(newTitle)
        end

        Ctx.SafeConnect(ToggleButton.MouseButton1Click, function()
            option:SetValue(not option.Default)
        end)

        if option.Loop == true then
            local lastTick = 0
            local delay    = option.Delay or 0

            local conn = Ctx.Services.RunService.Heartbeat:Connect(function()
                if option.Default then
                    if os.clock() - lastTick >= delay then
                        lastTick = os.clock()
                        task.spawn(function()
                            option:SetValue(option.Default)
                        end)
                    end
                else
                    lastTick = 0
                end
            end)
            Ctx.GiveSignal(conn)
        end

        if type(option.Default) == "boolean" and option.Default then
            task.delay(1, function()
                if option.Instance and option.Instance.Parent then
                    option:SetValue(true)
                end
            end)
        end

        option.Instance = togFrameParent
        return option
    end
end