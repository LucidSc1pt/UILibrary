return function(Ctx)
    local Create = Ctx.Instance.create
    local Group  = {}

    function Group.make(option, parentContainer)
        local groupFrameParent = Create("Frame", {
            Name                  = option.Title .. "_Group",
            Size                  = UDim2.new(1, 0, 0, 32),
            AutomaticSize         = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent                = parentContainer,
        })

        Create("UIPadding", {
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            Parent        = groupFrameParent,
        })

        local groupFrame = Create("Frame", {
            Name             = "",
            Size             = UDim2.new(1, 0, 0, 32),
            AutomaticSize    = Enum.AutomaticSize.Y,
            BackgroundColor3 = Color3.fromRGB(35, 39, 42),
            BorderColor3     = Color3.fromRGB(54, 57, 63),
            Parent           = groupFrameParent,
        })

        local groupCorner = Instance.new("UICorner")
        groupCorner.CornerRadius = UDim.new(0, 6)
        groupCorner.Parent       = groupFrame

        local groupStroke = Instance.new("UIStroke")
        groupStroke.Color     = Color3.fromRGB(60, 64, 72)
        groupStroke.Thickness = 1
        groupStroke.Parent    = groupFrame

        local headerGroup = Instance.new("TextButton")
        headerGroup.Name                  = "GroupHeader"
        headerGroup.Size                  = UDim2.new(1, 0, 0, 30)
        headerGroup.BackgroundTransparency = 1
        headerGroup.Text                  = ""
        headerGroup.Parent                = groupFrame

        local headerGroupHolder = Create("Frame", {
            Name                  = "headerGroupHolder",
            Size                  = UDim2.new(1, -30, 1, 0),
            Position              = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Parent                = headerGroup,
        })

        Create("UIListLayout", {
            FillDirection       = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment   = Enum.VerticalAlignment.Center,
            Padding             = UDim.new(0, 6),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = headerGroupHolder,
        })

        local Iccon = Create("ImageLabel", {
            LayoutOrder          = 1,
            Size                 = UDim2.new(0, 24, 0, 24),
            BackgroundTransparency = 1,
            ImageColor3          = Color3.fromRGB(240, 240, 240),
            Name                 = "Icon",
            ZIndex               = 8 + Ctx.zindex,
            Parent               = headerGroupHolder,
        })

        if option.Icon and option.Icon ~= "" then
            Ctx.Icons.apply(Iccon, option.Icon)
        else
            Iccon:Destroy()
        end

        local headerTitle = Instance.new("TextLabel")
        headerTitle.Name                  = "Title"
        headerTitle.LayoutOrder           = 2
        headerTitle.Size                  = UDim2.new(1, 0, 1, 0)
        headerTitle.Position              = UDim2.new(0, 10, 0, 0)
        headerTitle.BackgroundTransparency = 1
        headerTitle.Font                  = Enum.Font.SourceSansBold
        headerTitle.Text                  = tostring(option.Title)
        headerTitle.TextColor3            = Color3.fromRGB(245, 246, 250)
        headerTitle.TextSize              = 15
        headerTitle.TextXAlignment        = Enum.TextXAlignment.Left
        headerTitle.Parent                = headerGroupHolder

        local contentHolder = Instance.new("Frame")
        contentHolder.Name                  = "Content"
        contentHolder.Size                  = UDim2.new(1, 0, 0, 0)
        contentHolder.Position              = UDim2.new(0, 0, 0, 30)
        contentHolder.AutomaticSize         = Enum.AutomaticSize.Y
        contentHolder.BackgroundTransparency = 1
        contentHolder.Visible               = option.Open
        contentHolder.Parent                = groupFrame

        local contentLayout = Instance.new("UIListLayout")
        contentLayout.FillDirection = Enum.FillDirection.Vertical
        contentLayout.SortOrder     = Enum.SortOrder.LayoutOrder
        contentLayout.Padding       = UDim.new(0, 5)
        contentLayout.Parent        = contentHolder

        if option.Collapsible then
            local arrow = Instance.new("ImageLabel")
            arrow.Name                 = "Arrow"
            arrow.AnchorPoint          = Vector2.new(1, 0.5)
            arrow.Size                 = UDim2.new(0, 12, 0, 12)
            arrow.Position             = UDim2.new(1, -5, 0.5, 0)
            arrow.BackgroundTransparency = 1
            arrow.Image                = "rbxassetid://4918373417"
            arrow.ImageColor3          = Color3.fromRGB(140, 140, 140)
            arrow.ScaleType            = Enum.ScaleType.Fit
            arrow.Rotation             = option.Open and 90 or 0
            arrow.Parent               = headerGroup

            Ctx.SafeConnect(headerGroup.MouseButton1Click, function()
                option.Open           = not option.Open
                contentHolder.Visible = option.Open
                arrow.Rotation        = option.Open and 90 or 0
            end)
        end

        function option:SetTitle(newTitle)
            option.Title      = newTitle
            headerTitle.Text  = tostring(newTitle)
        end

        return option, contentHolder
    end

    Ctx.Group = Group
end