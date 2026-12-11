return function(Ctx)
    local Create   = Ctx.Instance.create
    local Elements = Ctx.Elements or {}
    Ctx.Elements   = Elements

    local ALIGN_MAP = {
        Left   = Enum.TextXAlignment.Left,
        Center = Enum.TextXAlignment.Center,
        Right  = Enum.TextXAlignment.Right,
    }

    function Elements.divider(option, parentContainer)
        option.Size      = option.Size      or UDim2.new(1, 0, 0, 1)
        option.Color     = option.Color     or Color3.fromRGB(60, 64, 72)
        option.TextColor = option.TextColor or Color3.fromRGB(245, 246, 250)

        local divFrameParent = Create("Frame", {
            Parent                = parentContainer,
            Size                  = UDim2.new(1, 0, 0, 2),
            BackgroundTransparency = 1,
            Name                  = "_Div_",
            AutomaticSize         = Enum.AutomaticSize.Y,
            ZIndex                = 12 + Ctx.zindex,
        })

        Create("UIPadding", {
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            Parent        = divFrameParent,
        })

        Create("UIListLayout", {
            FillDirection       = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment   = Enum.VerticalAlignment.Top,
            Padding             = UDim.new(0, 5),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = divFrameParent,
        })

        Create("Frame", {
            LayoutOrder      = 2,
            Parent           = divFrameParent,
            Size             = option.Size,
            BackgroundColor3 = option.Color,
            BorderSizePixel  = 0,
            Name             = "Div",
            ZIndex           = 12 + Ctx.zindex,
        })

        if option.Title and option.Title ~= "" then
            Create("TextLabel", {
                LayoutOrder           = 1,
                AnchorPoint           = Vector2.new(0, 0),
                Name                  = "DivText",
                Parent                = divFrameParent,
                BackgroundTransparency = 1,
                Position              = UDim2.new(0, 0, 0, 0),
                Size                  = UDim2.new(1, 0, 0, 5),
                Font                  = Enum.Font.SourceSans,
                Text                  = option.Title,
                TextColor3            = option.TextColor,
                TextSize              = 16,
                TextWrapped           = true,
                ZIndex                = 12 + Ctx.zindex,
                TextXAlignment        = ALIGN_MAP[option.XAlignment] or Enum.TextXAlignment.Left,
                AutomaticSize         = Enum.AutomaticSize.Y,
                Active                = false,
            })
        end

        option.Instance = divFrameParent
        return option
    end
end