return function(Ctx)
    Ctx.Elements = Ctx.Elements or {}

    function Ctx.Elements.columns(option, parentContainer)
        local columnsFrame = Instance.new("Frame")
        columnsFrame.Name                  = "ColumnsHolder"
        columnsFrame.Size                  = UDim2.new(1, 0, 0, 0)
        columnsFrame.AutomaticSize         = Enum.AutomaticSize.Y
        columnsFrame.BackgroundTransparency = 1
        columnsFrame.Parent                = parentContainer

        local colLayout = Instance.new("UIListLayout")
        colLayout.FillDirection = Enum.FillDirection.Horizontal
        colLayout.SortOrder     = Enum.SortOrder.LayoutOrder
        colLayout.Padding       = UDim.new(0, 5)
        colLayout.Parent        = columnsFrame

        local columnWidth = 1 / option.Count
        local colFrames   = {}

        for i = 1, option.Count do
            local colFrame = Instance.new("Frame")
            colFrame.Name                  = "Column_" .. i
            colFrame.Size                  = UDim2.new(columnWidth, -(((option.Count - 1) * 6) / option.Count), 0, 0)
            colFrame.AutomaticSize         = Enum.AutomaticSize.Y
            colFrame.BackgroundTransparency = 1
            colFrame.Parent                = columnsFrame

            local listLayout = Instance.new("UIListLayout")
            listLayout.FillDirection = Enum.FillDirection.Vertical
            listLayout.SortOrder     = Enum.SortOrder.LayoutOrder
            listLayout.Padding       = UDim.new(0, 6)
            listLayout.Parent        = colFrame

            Ctx.Instance.create("UIPadding", {
                PaddingLeft   = UDim.new(0, 5),
                PaddingRight  = UDim.new(0, 5),
                PaddingBottom = UDim.new(0, 5),
                Parent        = colFrame,
            })

            table.insert(colFrames, colFrame)
        end

        return colFrames
    end
end