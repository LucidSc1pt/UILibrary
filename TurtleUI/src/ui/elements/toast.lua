return function(Ctx)
    local library      = Ctx.Library
    local TweenService = Ctx.Services.TweenService
    local Create       = Ctx.Instance.create
    local ScreenGui    = Ctx.ScreenGui

    local function getToastContainer()
        local container = ScreenGui:FindFirstChild("ToastContainer")
        if not container then
            container = Create("Frame", {
                Name                  = "ToastContainer",
                Parent                = ScreenGui,
                AnchorPoint           = Vector2.new(0.5, 0),
                Position              = UDim2.new(0.5, 0, 0, 18),
                Size                  = UDim2.new(0, 500, 1, -18),
                BackgroundTransparency = 1,
                ClipsDescendants      = false,
                ZIndex                = 99999999999999,
            })

            Create("UIListLayout", {
                Parent              = container,
                SortOrder           = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment   = Enum.VerticalAlignment.Top,
                Padding             = UDim.new(0, 6),
            })
        end
        return container
    end

    function library:Toast(ToastConfig)
        if type(ToastConfig) == "string" then
            ToastConfig = { Text = ToastConfig }
        end

        local text     = ((ToastConfig.Title or ToastConfig.Text or ToastConfig.Name) or (ToastConfig.title or ToastConfig.text or ToastConfig.name)) or "Notification"
        local icon     = ((ToastConfig.Icon or ToastConfig.Image or ToastConfig.Img) or (ToastConfig.icon or ToastConfig.image or ToastConfig.img)) or ""
        local duration = ((ToastConfig.Time or ToastConfig.Duration) or (ToastConfig.time or ToastConfig.duration)) or 2.5
        local isDismissed = false

        -- // Theme fix (multi-theme support) // --
        local themeName = ToastConfig.Theme or library.SelectedTheme
        local theme     = library.Themes[themeName] or library.Themes.Default

        local accentColors = {
            Info    = Color3.fromRGB(52, 152, 219),
            Success = Color3.fromRGB(46, 204, 113),
            Warning = Color3.fromRGB(241, 196, 15),
            Error   = Color3.fromRGB(231, 76, 60),
        }
        local accentColor = accentColors[ToastConfig.Type] or accentColors.Info

        local container = getToastContainer()

        local toastFrame = Create("Frame", {
            Parent                = container,
            Size                  = UDim2.fromOffset(0, 0),
            AutomaticSize         = Enum.AutomaticSize.None,
            BackgroundColor3      = theme.WindowBackground,
            BackgroundTransparency = 1,
            BorderSizePixel       = 0,
            ClipsDescendants      = false,
        })

        local toastbtnFrame = Create("TextButton", {
            Parent                = toastFrame,
            Size                  = UDim2.fromScale(1, 1),
            AutomaticSize         = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            BorderSizePixel       = 0,
        })

        Create("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent       = toastFrame,
        })

        local stroke = Create("UIStroke", {
            Color        = accentColor,
            Thickness    = 1,
            Transparency = 1,
            Parent       = toastFrame,
        })

        Create("UIPadding", {
            PaddingLeft  = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 14),
            Parent       = toastbtnFrame,
        })

        Create("UIListLayout", {
            Parent              = toastbtnFrame,
            FillDirection       = Enum.FillDirection.Horizontal,
            VerticalAlignment   = Enum.VerticalAlignment.Center,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            Padding             = UDim.new(0, 2),
        })

        local iconLabel = Create("ImageLabel", {
            AnchorPoint           = Vector2.new(0, 0.5),
            Position              = UDim2.new(0, 0, 0.5, 0),
            Size                  = UDim2.new(0, 16, 0, 16),
            BackgroundTransparency = 1,
            ImageColor3           = Color3.fromRGB(240, 240, 240),
            Name                  = "Icon",
            LayoutOrder           = 1,
            Parent                = toastbtnFrame,
        })

        if icon and icon ~= "" then
            Ctx.Icons.apply(iconLabel, icon)
        else
            iconLabel:Destroy()
        end

        local textLabel = Create("TextLabel", {
            LayoutOrder           = 2,
            Parent                = toastbtnFrame,
            Size                  = UDim2.new(0, -16, 1, 0),
            AutomaticSize         = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text                  = text,
            Font                  = Enum.Font.GothamMedium,
            TextSize              = 13,
            TextColor3            = Color3.fromRGB(230, 230, 235),
            TextTransparency      = 1,
        })

        local function DismissToast()
            if isDismissed then return end
            isDismissed = true
            if not toastFrame or not toastFrame.Parent then return end

            local tweenOut = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            TweenService:Create(textLabel, tweenOut, { TextTransparency = 1 }):Play()
            TweenService:Create(stroke,    tweenOut, { Transparency = 1 }):Play()
            if iconLabel then
                TweenService:Create(iconLabel, tweenOut, { ImageTransparency = 1 }):Play()
            end

            toastFrame.Size          = UDim2.new(0, toastbtnFrame.AbsoluteSize.X, 0, 40)
            toastFrame.AutomaticSize = Enum.AutomaticSize.None
            task.wait(0.25)

            local fadeOut = TweenService:Create(toastFrame, tweenOut, { BackgroundTransparency = 1 })
            TweenService:Create(toastFrame, tweenOut, { Size = UDim2.new(0, 0, 0, 0) }):Play()
            fadeOut:Play()

            fadeOut.Completed:Connect(function()
                toastFrame:Destroy()
            end)
        end

        local tweenIn = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        TweenService:Create(toastFrame, tweenIn, { BackgroundTransparency = 0 }):Play()
        TweenService:Create(stroke,     tweenIn, { Transparency = 0.4 }):Play()
        if iconLabel then
            TweenService:Create(iconLabel, tweenIn, { ImageTransparency = 0 }):Play()
        end

        local SizeIn = TweenService:Create(toastFrame, tweenIn, { Size = UDim2.new(0, toastbtnFrame.AbsoluteSize.X, 0, 40) })
        SizeIn:Play()
        SizeIn.Completed:Connect(function()
            TweenService:Create(textLabel, tweenIn, { TextTransparency = 0 }):Play()
            toastFrame.AutomaticSize = Enum.AutomaticSize.X
            if (typeof(duration) == "string" and duration == "inf") or duration == 0 then
                -- no auto-dismiss
            else
                task.delay(duration, function()
                    if not isDismissed then DismissToast() end
                end)
            end
        end)

        toastbtnFrame.MouseButton1Click:Connect(DismissToast)
    end
end