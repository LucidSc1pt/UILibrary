return function(Ctx)
    local Create   = Ctx.Instance.create
    local library  = Ctx.Library
    local Elements = Ctx.Elements or {}
    Ctx.Elements   = Elements

    -- Debounce helper — ✅ FIXED vararg capture
    local function debounce(fn, delay)
        local lastCall = 0
        return function(...)
            local args = table.pack(...)
            lastCall = os.clock()
            local myCall = lastCall
            task.delay(delay, function()
                if lastCall == myCall then
                    fn(table.unpack(args, 1, args.n))
                end
            end)
        end
    end

    function Elements.textbox(option, parent)
        local boxFrameParent = Create("Frame", {
            Parent                = parent,
            Size                  = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            Name                  = "_BoxHolder_",
            ZIndex                = 12 + Ctx.zindex,
        })

        local boxFrame = Create("Frame", {
            Parent                = boxFrameParent,
            Size                  = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Name                  = "",
            ZIndex                = 12 + Ctx.zindex,
        })
        if option.MultiLine then
            boxFrame.Size          = UDim2.new(1, 0, 0, 0)
            boxFrame.AutomaticSize = Enum.AutomaticSize.Y
        end

        Create("UIPadding", {
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            Parent        = boxFrame,
        })

        local defaultText = option.Default
        if defaultText ~= nil and type(defaultText) ~= "string" then
            defaultText = tostring(defaultText)
        end

        local BoxTitle = Create("TextLabel", {
            AnchorPoint           = Vector2.new(0, 0.5),
            Name                  = "BoxTitle",
            Parent                = boxFrame,
            BackgroundTransparency = 1,
            Position              = UDim2.new(0, 0, 0.5, 0),
            Size                  = UDim2.new(0, 75, 0, 26),
            Font                  = Enum.Font.SourceSans,
            Text                  = option.Title,
            TextColor3            = Color3.fromRGB(245, 246, 250),
            TextSize              = 16,
            TextWrapped           = true,
            ZIndex                = 12 + Ctx.zindex,
            TextXAlignment        = Enum.TextXAlignment.Left,
            Active                = false,
        })

        local textBoxProps = {
            Parent                = boxFrame,
            BackgroundColor3      = Color3.fromRGB(53, 59, 72),
            BorderColor3          = Color3.fromRGB(113, 128, 147),
            Font                  = Enum.Font.SourceSans,
            PlaceholderText       = option.PlaceholderText or "...",
            Text                  = defaultText or "",
            ZIndex                = 12 + Ctx.zindex,
            ClearTextOnFocus      = option.TextDisappear or false,
            TextColor3            = Color3.fromRGB(245, 246, 250),
            TextSize              = option.TextSize or 14,
            Name                  = "TextBox",
        }

        local TextBox

        if option.MultiLine then
            BoxTitle.AnchorPoint = Vector2.new(0, 0)
            BoxTitle.Position    = UDim2.new(0, 0, 0, 0)
            BoxTitle.Size        = UDim2.new(1, 0, 0, 20)
            BoxTitle.TextWrapped = false

            TextBox = Create("TextBox", textBoxProps)
            TextBox.AnchorPoint      = Vector2.new(0, 0)
            TextBox.Position         = UDim2.new(0, 0, 0, 22)
            TextBox.Size             = UDim2.new(1, 0, 0, option.Lines and (option.Lines * 20) or 60)
            TextBox.MultiLine        = true
            TextBox.TextWrapped      = true
            TextBox.TextXAlignment   = Enum.TextXAlignment.Left
            TextBox.TextYAlignment   = Enum.TextYAlignment.Top
            TextBox.ClearTextOnFocus = false
        else
            TextBox = Create("TextBox", textBoxProps)
            TextBox.AnchorPoint = Vector2.new(1, 0.5)
            TextBox.Position    = UDim2.new(1, 0, 0.5, 0)
            TextBox.Size        = UDim2.new(0, 95, 0, 26)
            BoxTitle.Size       = UDim2.new(1, -100, 0, 26)
        end

        Ctx.Lock.attach(option, boxFrameParent, option)

        local function applyText(raw)
            local text = raw or ""
            if option.NumericOnly then
                text = text:gsub("[^%d%-%.]", "")
                local seenDot, seenMinus = false, false
                local clean = {}
                for i = 1, #text do
                    local c = text:sub(i, i)
                    if c == "." and not seenDot then
                        seenDot = true; table.insert(clean, c)
                    elseif c == "-" and not seenMinus and i == 1 then
                        seenMinus = true; table.insert(clean, c)
                    elseif c:match("%d") then
                        table.insert(clean, c)
                    end
                end
                text = table.concat(clean)
            end
            if option.TextLimit and #text > option.TextLimit then
                text = text:sub(1, option.TextLimit)
            end
            return text
        end

        function option:SetValue(value)
            if option._isLocked and option:_isLocked() then return end
            local text = applyText(tostring(value or ""))
            self.Default = text
            if self.Flag then
                library.Flags[self.Flag] = text
            end
            if TextBox.Text ~= text then
                TextBox.Text = text
            end
            if type(self.Callback) == "function" then
                Ctx.Callback.exec(self.Callback, self, text, true)
            end
        end

        function option:SetTitle(newTitle)
            self.Title   = newTitle
            BoxTitle.Text = tostring(newTitle)
        end

        function option:GetValue()
            return TextBox.Text
        end

        if type(option.OnChange) == "function" then
            local debounceDelay = option.OnChangeDebounce or 0.15

            local function fireChange()
                local text = TextBox.Text
                if option.Flag then
                    library.Flags[option.Flag] = text
                end
                option.Default = text
                Ctx.Callback.exec(option.OnChange, option, text)
            end

            local debouncedChange = debounce(fireChange, debounceDelay)

            Ctx.SafeConnect(TextBox:GetPropertyChangedSignal("Text"), function()
                local filtered = applyText(TextBox.Text)
                if filtered ~= TextBox.Text then
                    TextBox.Text = filtered
                    return
                end
                debouncedChange()
            end)
        end

        Ctx.SafeConnect(TextBox.FocusLost, function(enterPressed)
            local finalText = applyText(TextBox.Text)
            if finalText ~= TextBox.Text then
                TextBox.Text = finalText
            end

            option:SetValue(finalText)

            if type(option.OnSubmit) == "function" and (enterPressed or option.SubmitOnBlur) then
                Ctx.Callback.exec(option.OnSubmit, option, finalText, enterPressed)
            end
        end)

        option.Instance = boxFrameParent
        return option
    end
end