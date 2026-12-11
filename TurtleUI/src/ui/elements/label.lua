return function(Ctx)
    local Create   = Ctx.Instance.create
    local Elements = Ctx.Elements or {}
    Ctx.Elements = Elements

    local ALIGN_MAP = {
        Left   = Enum.TextXAlignment.Left,
        Center = Enum.TextXAlignment.Center,
        Right  = Enum.TextXAlignment.Right,
    }

    function Elements.label(option, parent)
        local labelFrameParent = Create("Frame", {
            Parent                = parent,
            Size                  = UDim2.new(1, 0, 0, 10),
            AutomaticSize         = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex                = 12 + Ctx.zindex,
            Name                  = "_LabelHolder_",
        })

        local labelFrame = Create("Frame", {
            Parent                = labelFrameParent,
            AutomaticSize         = Enum.AutomaticSize.Y,
            Size                  = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            ZIndex                = 12 + Ctx.zindex,
            Name                  = "",
        })

        Create("UIPadding", {
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            Parent        = labelFrame,
        })

        local Label = Create("TextLabel", {
            AnchorPoint           = Vector2.new(0, 0.5),
            Name                  = "Label",
            Parent                = labelFrame,
            AutomaticSize         = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position              = UDim2.new(0, 0, 0.5, 0),
            Size                  = UDim2.new(1, 0, 0, 0),
            Font                  = Enum.Font.SourceSans,
            Text                  = option.Title,
            TextColor3            = Color3.fromRGB(245, 246, 250),
            TextSize              = 16,
            TextWrapped           = true,
            TextXAlignment        = ALIGN_MAP[option.XAlignment] or Enum.TextXAlignment.Left,
            ZIndex                = 12 + Ctx.zindex,
            Active                = false,
        })

        function option:SetTitle(newTitle)
            self.Title = newTitle
            Label.Text = tostring(newTitle)
        end

        if typeof(option.Color) == "string" and option.Color == "Rainbow" then
            task.spawn(function()
                local speed = option.ColorTime or 1
                while Label.Parent and task.wait(speed) do
                    local hue = os.clock() % 5 / 5
                    Label.TextColor3 = Color3.fromHSV(hue, 1, 1)
                end
            end)
        elseif typeof(option.Color) == "Color3" then
            Label.TextColor3 = option.Color
        end

        option.Instance = labelFrameParent
        return option
    end
end