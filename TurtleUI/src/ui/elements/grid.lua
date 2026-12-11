return function(Ctx)
    Ctx.Elements = Ctx.Elements or {}

    function Ctx.Elements.grid(option, parentContainer)
        local gridFrame = Instance.new("Frame")
        gridFrame.Name                  = "_GridHolder_"
        gridFrame.Size                  = UDim2.new(1, 0, 0, 0)
        gridFrame.AutomaticSize         = Enum.AutomaticSize.Y
        gridFrame.BackgroundTransparency = 1
        gridFrame.Parent                = parentContainer

        local gridLayout = Instance.new("UIGridLayout")
        gridLayout.CellSize            = option.CellSize
        gridLayout.CellPadding         = option.CellPadding
        gridLayout.SortOrder           = Enum.SortOrder.LayoutOrder
        gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
        gridLayout.VerticalAlignment   = Enum.VerticalAlignment.Top
        gridLayout.Parent              = gridFrame

        return option, gridFrame
    end
end