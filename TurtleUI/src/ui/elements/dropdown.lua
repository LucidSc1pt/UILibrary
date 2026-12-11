return function(Ctx)
    local Create   = Ctx.Instance.create
    local library  = Ctx.Library
    local Elements = Ctx.Elements or {}
    Ctx.Elements = Elements

    local function resolveTheme()
        return library.Themes[library.SelectedTheme] or library.Themes.Default
    end

    function Elements.dropdown(option, parentContainer)
        option.Items = option.Items or {}

        local contentParent = parentContainer
        local selectedItems = {}
        local selectedSingle = nil
        local itemButtons   = {}
        local itemConns     = {}

        if option.MultiSelect and type(option.Default) == "table" then
            for _, val in ipairs(option.Default) do
                selectedItems[val] = true
            end
        elseif not option.MultiSelect and type(option.Default) == "string" then
            selectedSingle = option.Default
        end

        local droFrameParent = Create("Frame", {
            Parent                = parentContainer,
            Size                  = UDim2.new(1, 0, 0, 38),
            BackgroundTransparency = 1,
            Name                  = "_DropdownHolder_",
            AutomaticSize         = Enum.AutomaticSize.None,
            ZIndex                = 12 + Ctx.zindex,
        })

        local droFrame = Create("Frame", {
            Parent                = droFrameParent,
            Size                  = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Name                  = "",
            AutomaticSize         = Enum.AutomaticSize.None,
            ZIndex                = 12 + Ctx.zindex,
        })

        local droLayout = Instance.new("UIListLayout")
        droLayout.FillDirection       = Enum.FillDirection.Vertical
        droLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        droLayout.VerticalAlignment   = Enum.VerticalAlignment.Top
        droLayout.Padding             = UDim.new(0, 5)
        droLayout.SortOrder           = Enum.SortOrder.LayoutOrder
        droLayout.Parent              = droFrame

        Create("UIPadding", {
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            Parent        = droFrame,
        })

        local Dropdown = Instance.new("TextButton")
        Dropdown.Name             = "Dropdown"
        Dropdown.Size             = UDim2.new(1, 0, 0, 26)
        Dropdown.BackgroundColor3 = Color3.fromRGB(53, 59, 72)
        Dropdown.BorderColor3     = Color3.fromRGB(113, 128, 147)
        Dropdown.Text             = ""
        Dropdown.Font             = Enum.Font.SourceSans
        Dropdown.ZIndex           = 12 + Ctx.zindex
        Dropdown.Parent           = droFrame

        local DroTitle = Instance.new("TextLabel")
        DroTitle.Name                  = "Title"
        DroTitle.Size                  = UDim2.new(1, -30, 1, 0)
        DroTitle.Position              = UDim2.new(0, 5, 0, 0)
        DroTitle.BackgroundTransparency = 1
        DroTitle.Font                  = Enum.Font.SourceSans
        DroTitle.Text                  = tostring(option.Title)
        DroTitle.TextColor3            = Color3.fromRGB(245, 246, 250)
        DroTitle.TextSize              = 16
        DroTitle.TextXAlignment        = Enum.TextXAlignment.Left
        DroTitle.TextTruncate          = Enum.TextTruncate.AtEnd
        DroTitle.ZIndex                = 12 + Ctx.zindex
        DroTitle.Parent                = Dropdown

        local DownSign = Instance.new("ImageLabel")
        DownSign.Name                  = "DownSign"
        DownSign.Size                  = UDim2.new(0, 8, 0, 8)
        DownSign.Position              = UDim2.new(1, -5, 0.5, 0)
        DownSign.AnchorPoint           = Vector2.new(1, 0.5)
        DownSign.BackgroundTransparency = 1
        DownSign.Image                 = "rbxassetid://4918373417"
        DownSign.ImageColor3           = Color3.fromRGB(140, 140, 140)
        DownSign.ScaleType             = Enum.ScaleType.Fit
        DownSign.Rotation              = 0
        DownSign.ZIndex                = 12 + Ctx.zindex
        DownSign.Parent                = Dropdown

        local dragDropFrame = nil
        local dragDroTitle  = nil
        if option.Floating then
            dragDropFrame = Instance.new("Frame")
            dragDropFrame.AnchorPoint      = Vector2.new(0, 0)
            dragDropFrame.Name             = "FloatingDropdown"
            dragDropFrame.Size             = UDim2.new(0, 192, 0, 33)
            dragDropFrame.BackgroundColor3 = Color3.fromRGB(53, 59, 72)
            dragDropFrame.BorderColor3     = Color3.fromRGB(53, 59, 72)
            dragDropFrame.Active           = true
            dragDropFrame.ZIndex           = 15 + Ctx.zindex
            dragDropFrame.Visible          = false
            dragDropFrame.Parent           = Ctx.ScreenGui

            dragDroTitle = Instance.new("TextLabel")
            dragDroTitle.Name                  = "DragTitle"
            dragDroTitle.Size                  = UDim2.new(1, -30, 1, 0)
            dragDroTitle.Position              = UDim2.new(0, 5, 0, 0)
            dragDroTitle.BackgroundTransparency = 1
            dragDroTitle.Font                  = Enum.Font.SourceSans
            dragDroTitle.Text                  = tostring(option.Title)
            dragDroTitle.TextColor3            = Color3.fromRGB(245, 246, 250)
            dragDroTitle.TextSize              = 14
            dragDroTitle.TextXAlignment        = Enum.TextXAlignment.Left
            dragDroTitle.ZIndex                = 15 + Ctx.zindex
            dragDroTitle.Parent                = dragDropFrame

            Ctx.Drag.make(dragDropFrame, dragDropFrame)
        end

        local DropdownFrame = Instance.new("ScrollingFrame")
        DropdownFrame.Name                       = "DropdownFrame"
        DropdownFrame.Size                       = UDim2.new(1, 0, 0, 0)
        DropdownFrame.Position                   = option.Floating and UDim2.new(0, 0, 1, 0) or UDim2.new(0, 0, 0, 26)
        DropdownFrame.BackgroundColor3           = Color3.fromRGB(53, 59, 72)
        DropdownFrame.BorderColor3               = Color3.fromRGB(53, 59, 72)
        DropdownFrame.ScrollBarThickness         = 2
        DropdownFrame.VerticalScrollBarPosition  = Enum.VerticalScrollBarPosition.Left
        DropdownFrame.ScrollingDirection         = Enum.ScrollingDirection.Y
        DropdownFrame.ScrollBarImageColor3       = Color3.fromRGB(220, 221, 225)
        DropdownFrame.Visible                    = false
        DropdownFrame.ZIndex                     = 13 + Ctx.zindex
        DropdownFrame.Parent                     = option.Floating and dragDropFrame or droFrame

        local listLayout = Instance.new("UIListLayout")
        listLayout.FillDirection       = Enum.FillDirection.Vertical
        listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        listLayout.VerticalAlignment   = Enum.VerticalAlignment.Top
        listLayout.SortOrder           = Enum.SortOrder.LayoutOrder
        listLayout.Padding             = UDim.new(0, 3)
        listLayout.Parent              = DropdownFrame

        local listPaddingLayout = Instance.new("UIPadding")
        listPaddingLayout.PaddingBottom = UDim.new(0, 5)
        listPaddingLayout.PaddingTop    = UDim.new(0, 5)
        listPaddingLayout.PaddingRight  = UDim.new(0, 5)
        listPaddingLayout.PaddingLeft   = UDim.new(0, 5)
        listPaddingLayout.Parent        = DropdownFrame

        local function updateDropdownText()
            if option.MultiSelect then
                local chosenList = {}
                for name, isSelected in pairs(selectedItems) do
                    if isSelected then table.insert(chosenList, name) end
                end
                DroTitle.Text = (#chosenList > 0) and table.concat(chosenList, ", ") or tostring(option.Title)
            else
                DroTitle.Text = selectedSingle or tostring(option.Title)
            end
        end

        local function updateDropdownSize()
            local contentHeight = listLayout.AbsoluteContentSize.Y + 10
            DropdownFrame.CanvasSize = UDim2.new(0, 0, 0, contentHeight)
            DropdownFrame.Size       = UDim2.new(1, 0, 0, math.min(contentHeight, 100))
        end

        Ctx.SafeConnect(listLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateDropdownSize)

        function option:Close()
            Ctx.Services.TweenService:Create(DownSign, TweenInfo.new(0.25, Enum.EasingStyle.Quint), { Rotation = 0 }):Play()
            if dragDropFrame then
                dragDropFrame.Visible = false
            end
            DropdownFrame.Visible    = false
            droFrame.AutomaticSize   = Enum.AutomaticSize.None
            droFrameParent.AutomaticSize = Enum.AutomaticSize.None
        end

        function option:Open()
            for _, otherDrop in ipairs(Ctx.dropdowns) do
                if otherDrop ~= option and otherDrop.Close then
                    otherDrop:Close()
                end
            end

            Ctx.Services.TweenService:Create(DownSign, TweenInfo.new(0.25, Enum.EasingStyle.Quint), { Rotation = 90 }):Play()

            if option.Floating and dragDropFrame then
                dragDropFrame.Visible = true
                DropdownFrame.Visible = true

                task.defer(function()
                    if not Dropdown or not dragDropFrame or not dragDropFrame.Parent then return end

                    local dropAbs = Dropdown.AbsolutePosition

                    -- ✅ fix: ScreenGui tidak punya AbsolutePosition
                    local parentAbs = Vector2.zero
                    local p = dragDropFrame.Parent
                    if p and p:IsA("GuiObject") then
                        parentAbs = p.AbsolutePosition
                    end

                    dragDropFrame.Position = UDim2.fromOffset(dropAbs.X - parentAbs.X, dropAbs.Y - parentAbs.Y)
                end)
            else
                droFrame.AutomaticSize       = Enum.AutomaticSize.Y
                droFrameParent.AutomaticSize = Enum.AutomaticSize.Y
                DropdownFrame.Position       = UDim2.new(0, 0, 0, 26)
                DropdownFrame.Visible        = true
            end
        end

        local function createItemButton(name)
            name = tostring(name or "")
            local itemBtn = Instance.new("TextButton")
            itemBtn.Name             = "Button_" .. name
            itemBtn.Size             = UDim2.new(0, 180, 0, 26)
            itemBtn.Position         = UDim2.new(0, 6, 0, 0)
            itemBtn.BackgroundColor3 = Color3.fromRGB(53, 59, 72)
            itemBtn.Font             = Enum.Font.SourceSans
            itemBtn.Text             = name
            itemBtn.TextColor3       = Color3.fromRGB(245, 246, 250)
            itemBtn.TextSize         = 14
            itemBtn.TextTruncate     = Enum.TextTruncate.AtEnd
            itemBtn.ZIndex           = 13 + Ctx.zindex
            itemBtn.Parent           = DropdownFrame

            local btnStroke = Instance.new("UIStroke")
            btnStroke.Color           = Color3.fromRGB(113, 128, 147)
            btnStroke.Thickness       = 1
            btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            btnStroke.Parent          = itemBtn

            itemButtons[name] = itemBtn

            if (option.MultiSelect and selectedItems[name]) or (not option.MultiSelect and selectedSingle == name) then
                itemBtn.BackgroundColor3 = resolveTheme().DropdownOptionSelect
            end

            local conne = itemBtn.MouseButton1Click:Connect(function()
                if option.MultiSelect then
                    selectedItems[name] = not selectedItems[name]
                    itemBtn.BackgroundColor3 = selectedItems[name]
                        and resolveTheme().DropdownOptionSelect
                        or  Color3.fromRGB(53, 59, 72)

                    updateDropdownText()

                    local activeTable = {}
                    for itemName, isSelected in pairs(selectedItems) do
                        if isSelected then table.insert(activeTable, itemName) end
                    end
                    option:SetValue(activeTable)
                else
                    if selectedSingle == name then
                        selectedSingle = nil
                        itemBtn.BackgroundColor3 = Color3.fromRGB(53, 59, 72)
                        updateDropdownText()
                        option:SetValue(nil)
                    else
                        if selectedSingle and itemButtons[selectedSingle] then
                            itemButtons[selectedSingle].BackgroundColor3 = Color3.fromRGB(53, 59, 72)
                        end
                        selectedSingle = name
                        itemBtn.BackgroundColor3 = resolveTheme().DropdownOptionSelect
                        updateDropdownText()
                        option:SetValue(name)
                    end
                end
            end)
            itemConns[name] = conne
        end

        local function addPlaceholder(labelText)
            local PlaceholderLabel = Instance.new("TextLabel")
            PlaceholderLabel.Name                  = "Placeholder"
            PlaceholderLabel.Size                  = UDim2.new(0, 180, 0, 26)
            PlaceholderLabel.Position              = UDim2.new(0, 6, 0, 0)
            PlaceholderLabel.BackgroundTransparency = 1
            PlaceholderLabel.Font                  = Enum.Font.SourceSansItalic
            PlaceholderLabel.TextColor3            = resolveTheme().DropdownOptionTextHolder
            PlaceholderLabel.TextSize              = 14
            PlaceholderLabel.Text                  = tostring(labelText)
            PlaceholderLabel.TextXAlignment        = Enum.TextXAlignment.Left
            PlaceholderLabel.ZIndex                = 13 + Ctx.zindex
            PlaceholderLabel.Parent                = DropdownFrame
        end

        Ctx.Lock.attach(option, droFrameParent, option)

        function option:Refresh(newItems)
            option.Items = newItems or {}

            for _, conn in ipairs(itemConns) do
                if conn.Connected then conn:Disconnect() end
            end
            table.clear(itemConns)
            table.clear(itemButtons)

            for _, child in ipairs(DropdownFrame:GetChildren()) do
                if child:IsA("TextButton") or child:IsA("TextLabel") then
                    child:Destroy()
                end
            end

            for _, item in ipairs(option.Items) do
                if typeof(item) == "string" then
                    createItemButton(item)
                elseif typeof(item) == "table" and item.PlaceHolder then
                    addPlaceholder(item.PlaceHolder)
                end
            end
            updateDropdownSize()
        end

        function option:SetValue(val)
            if option._isLocked and option:_isLocked() then return end

            option.Default = val
            if option.Flag then
                library.Flags[option.Flag] = val
            end

            if option.MultiSelect then
                if type(val) ~= "table" then
                    val = { tostring(val) }
                end
                table.clear(selectedItems)
                for k, v in pairs(val) do
                    if type(k) == "number" then
                        selectedItems[v] = true
                    elseif v == true then
                        selectedItems[k] = true
                    end
                end
            else
                if type(val) == "table" then
                    selectedSingle = val[1]
                else
                    selectedSingle = val
                end
            end

            for btnName, btnObj in pairs(itemButtons) do
                if (option.MultiSelect and selectedItems[btnName])
                   or (not option.MultiSelect and selectedSingle == btnName) then
                    btnObj.BackgroundColor3 = Color3.fromRGB(76, 79, 92)
                else
                    btnObj.BackgroundColor3 = Color3.fromRGB(53, 59, 72)
                end
            end

            updateDropdownText()

            if type(option.Callback) == "function" then
                Ctx.Callback.exec(option.Callback, option, val)
            end
        end

        function option:SetTitle(newTitle)
            option.Title = newTitle
            DroTitle.Text = tostring(newTitle)
            if dragDroTitle then
                dragDroTitle.Text = tostring(newTitle)   -- ✅ fix: update floating label
            end
        end

        option:Refresh(option.Items)
        updateDropdownText()

        table.insert(Ctx.dropdowns, option)

        Ctx.SafeConnect(Dropdown.MouseButton1Click, function()
            if DropdownFrame.Visible or (dragDropFrame and dragDropFrame.Visible) then
                option:Close()
            else
                option:Open()
            end
        end)

        option.Instance = droFrameParent
        return option
    end
end