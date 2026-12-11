return function(Ctx)
    local Create   = Ctx.Instance.create
    local library  = Ctx.Library
    local Elements = Ctx.Elements
    Elements = Elements or {}
    Ctx.Elements = Elements

    function Elements.button(option, parent)
        local btnFrameParent = Create("Frame", {
            Parent                = parent,
            Size                  = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            ZIndex                = 12 + Ctx.zindex,
            Name                  = "_ButtonHolder_",
        })

        local btnFrame = Create("Frame", {
            Parent                = btnFrameParent,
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
            Parent        = btnFrame,
        })

        local Button = Create("TextButton", {
            AnchorPoint          = Vector2.new(0, 0.5),
            Parent               = btnFrame,
            BackgroundColor3     = Color3.fromRGB(53, 59, 72),
            BorderColor3         = Color3.fromRGB(113, 128, 147),
            Position             = UDim2.new(0, 0, 0.5, 0),
            Size                 = UDim2.new(1, 0, 0, 26),
            Selected             = true,
            Font                 = Enum.Font.SourceSans,
            TextColor3           = Color3.fromRGB(245, 246, 250),
            TextSize             = 16,
            TextWrapped          = true,
            ZIndex               = 12 + Ctx.zindex,
            Text                 = "",
        })

        local ButtonTitle = Create("TextLabel", {
            AnchorPoint           = Vector2.new(0, 0.5),
            Name                  = "ButtonTitle",
            Parent                = Button,
            BackgroundColor3      = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 1,
            Position              = UDim2.new(0, 5, 0.5, 0),
            Size                  = UDim2.new(1, -5, 1, 0),
            Font                  = Enum.Font.SourceSans,
            Text                  = option.Title,
            TextColor3            = Color3.fromRGB(245, 246, 250),
            TextSize              = 16,
            TextWrapped           = true,
            ZIndex                = 12 + Ctx.zindex,
            TextXAlignment        = Enum.TextXAlignment.Left,
            Active                = false,
        })

        function option:SetTitle(newTitle)
            self.Title      = newTitle
            ButtonTitle.Text = tostring(newTitle)
        end

        Ctx.Lock.attach(option, btnFrameParent, option)

        Ctx.SafeConnect(Button.MouseButton1Click, function()
            if option._isLocked and option:_isLocked() then return end
            Ctx.Callback.exec(option.Callback, option)
        end)

        option.Instance = btnFrameParent
        return option
    end
end