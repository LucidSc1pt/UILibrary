return function(Ctx)
    local library      = Ctx.Library
    local TweenService = Ctx.Services.TweenService
    local Create       = Ctx.Instance.create
    local ScreenGui    = Ctx.ScreenGui

    local function getNotificationContainer()
        local container = ScreenGui:FindFirstChild("NotificationHolder")
        if not container then
            container = Create("Frame", {
                Name                  = "NotificationHolder",
                Parent                = ScreenGui,
                AnchorPoint           = Vector2.new(1, 1),
                Position              = UDim2.new(1, -25, 1, -25),
                Size                  = UDim2.new(0, 280, 1, -25),
                BackgroundTransparency = 1,
                ClipsDescendants      = false,
                ZIndex                = 99999999999999,
            })

            Create("UIListLayout", {
                Parent              = container,
                SortOrder           = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment   = Enum.VerticalAlignment.Bottom,
                Padding             = UDim.new(0, 5),
            })
        end
        return container
    end

    function library:Notification(NotificationConfig)
        task.spawn(function()
            NotificationConfig = NotificationConfig or {}
            NotificationConfig.Title   = (NotificationConfig.Title or NotificationConfig.Name or NotificationConfig.Text) or "Notification"
            NotificationConfig.Content = (NotificationConfig.Content or NotificationConfig.Desc or NotificationConfig.Description) or "Hello World"
            NotificationConfig.Image   = (NotificationConfig.Image or NotificationConfig.Icon) or 4384403532
            NotificationConfig.Type    = NotificationConfig.Type or "Info"
            NotificationConfig.Time    = ((NotificationConfig.Time or NotificationConfig.Duration) or NotificationConfig.duration) or 5

local themeName = NotificationConfig.Theme or library.SelectedTheme
local theme     = library.Themes[themeName] or library.Themes.Default


            local NotificationHolder = getNotificationContainer()

            local accentColors = {
                Info    = Color3.fromRGB(52, 152, 219),
                Success = Color3.fromRGB(46, 204, 113),
                Warning = Color3.fromRGB(241, 196, 15),
                Error   = Color3.fromRGB(231, 76, 60),
            }
            local accentColor = accentColors[NotificationConfig.Type] or accentColors.Info

            local isDismissed = false

            local NotificationParent = Create("Frame", {
                Size                  = UDim2.new(1, 0, 0, 0),
                AutomaticSize         = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                ClipsDescendants      = false,
                Parent                = NotificationHolder,
            })

            local NotificationFrame = Create("Frame", {
                Size                  = UDim2.new(1, 0, 1, 0),
                Position              = UDim2.new(1, 50, 0, 0),
                AutomaticSize         = Enum.AutomaticSize.Y,
                BackgroundColor3      = theme.WindowBackground,
                BackgroundTransparency = 1,
                Parent                = NotificationParent,
            })

            Create("UICorner", {
                CornerRadius = UDim.new(0.1, 0),
                Parent       = NotificationFrame,
            })

            local NotificationFrame_Stroke = Create("UIStroke", {
                Parent          = NotificationFrame,
                Thickness       = 1.2,
                Color           = accentColor,
                Transparency    = 0,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Enabled         = true,
            })

            local Padding = Instance.new("UIPadding")
            Padding.Parent        = NotificationFrame
            Padding.PaddingTop    = UDim.new(0, 8)
            Padding.PaddingBottom = UDim.new(0, 12)
            Padding.PaddingLeft   = UDim.new(0, 10)
            Padding.PaddingRight  = UDim.new(0, 10)

            local closeNotifButton = Instance.new("ImageButton")
            closeNotifButton.AnchorPoint          = Vector2.new(1, 0)
            closeNotifButton.Size                 = UDim2.new(0, 20, 0, 20)
            closeNotifButton.Position             = UDim2.new(1, 0, 0, 0)
            closeNotifButton.BackgroundTransparency = 1
            closeNotifButton.Image                = "rbxassetid://7072725342"
            closeNotifButton.ImageColor3          = Color3.fromRGB(255, 255, 255)
            closeNotifButton.Parent               = NotificationFrame

            local contentHolder = Create("Frame", {
                Size                  = UDim2.new(1, 0, 0, 0),
                AutomaticSize         = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent                = NotificationFrame,
            })

            Create("UIListLayout", {
                FillDirection       = Enum.FillDirection.Vertical,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment   = Enum.VerticalAlignment.Center,
                Padding             = UDim.new(0, 8),
                SortOrder           = Enum.SortOrder.LayoutOrder,
                Parent              = contentHolder,
            })

            local textHolder = Create("Frame", {
                Size                  = UDim2.new(1, -25, 0, 0),
                AutomaticSize         = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder           = 1,
                Parent                = contentHolder,
            })

            Create("UIListLayout", {
                FillDirection       = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment   = Enum.VerticalAlignment.Center,
                Padding             = UDim.new(0, 8),
                SortOrder           = Enum.SortOrder.LayoutOrder,
                Parent              = textHolder,
            })

            local Icon = Create("ImageLabel", {
                Size                  = UDim2.new(0, 24, 0, 24),
                BackgroundTransparency = 1,
                ImageColor3           = Color3.fromRGB(240, 240, 240),
                Name                  = "Icon",
                LayoutOrder           = 1,
                ImageTransparency     = 1,
                Parent                = textHolder,
            })

            local Title = Instance.new("TextLabel")
            Title.Parent              = textHolder
            Title.Size                = UDim2.new(1, -32, 0, 0)
            Title.AutomaticSize       = Enum.AutomaticSize.Y
            Title.BackgroundTransparency = 1
            Title.Font                = Enum.Font.GothamBold
            Title.TextColor3          = Color3.fromRGB(255, 255, 255)
            Title.TextSize            = 14
            Title.TextWrapped         = true
            Title.TextXAlignment      = Enum.TextXAlignment.Left
            Title.Text                = NotificationConfig.Title
            Title.TextTransparency    = 1
            Title.LayoutOrder         = 2

            if NotificationConfig.Image and NotificationConfig.Image ~= "" then
                Ctx.Icons.apply(Icon, NotificationConfig.Image)
            else
                Icon:Destroy()
                Title.Size = UDim2.new(1, 0, 0, 0)
            end

            local Content = Create("TextLabel", {
                Parent              = contentHolder,
                Size                = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                AutomaticSize       = Enum.AutomaticSize.Y,
                Font                = Enum.Font.GothamSemibold,
                TextColor3          = Color3.fromRGB(220, 220, 220),
                TextSize            = 12,
                TextXAlignment      = Enum.TextXAlignment.Left,
                TextWrapped         = true,
                TextTransparency    = 1,
                LayoutOrder         = 2,
                Text                = NotificationConfig.Content,
            })

            local ProgressBarParent = Instance.new("Frame")
            ProgressBarParent.AnchorPoint           = Vector2.new(0, 1)
            ProgressBarParent.Parent                = NotificationFrame
            ProgressBarParent.Size                  = UDim2.new(1, 0, 0, 3)
            ProgressBarParent.Position              = UDim2.new(0, 0, 1, 5)
            ProgressBarParent.BackgroundTransparency = 1
            ProgressBarParent.BackgroundColor3      = Color3.fromRGB(60, 60, 60)
            ProgressBarParent.BorderSizePixel       = 0
            Instance.new("UICorner", ProgressBarParent).CornerRadius = UDim.new(0, 3)

            local ProgressBar = Instance.new("Frame")
            ProgressBar.Parent                = ProgressBarParent
            ProgressBar.Size                  = UDim2.new(1, 0, 1, 0)
            ProgressBar.Position              = UDim2.new(0, 0, 0, 0)
            ProgressBar.BackgroundTransparency = 1
            ProgressBar.BackgroundColor3      = accentColor
            ProgressBar.BorderSizePixel       = 0
            Instance.new("UICorner", ProgressBar).CornerRadius = UDim.new(0, 3)

            local SlideInTween = TweenService:Create(
                NotificationFrame,
                TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0 }
            )

            local barTween = TweenService:Create(
                ProgressBar,
                TweenInfo.new(NotificationConfig.Time, Enum.EasingStyle.Linear),
                { Size = UDim2.new(0, 0, 1, 0) }
            )

            SlideInTween:Play()

            local function DismissNotification()
                if isDismissed then return end
                isDismissed = true
                barTween:Cancel()

                NotificationParent.Size          = UDim2.new(1, 0, 0, NotificationFrame.AbsoluteSize.Y)
                NotificationParent.AutomaticSize = Enum.AutomaticSize.None

                TweenService:Create(NotificationFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                    Position             = UDim2.new(1, 50, 0, 0),
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(NotificationFrame_Stroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
                TweenService:Create(Title,    TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
                TweenService:Create(Content,  TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
                TweenService:Create(ProgressBarParent, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
                TweenService:Create(ProgressBar,       TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
                if Icon and Icon.Parent then
                    TweenService:Create(Icon, TweenInfo.new(0.2), { ImageTransparency = 1 }):Play()
                end

                task.wait(0.25)

                local shrinkTween = TweenService:Create(
                    NotificationParent,
                    TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                    { Size = UDim2.new(1, 0, 0, 0) }
                )
                shrinkTween:Play()
                shrinkTween.Completed:Connect(function()
                    NotificationParent:Destroy()
                end)
            end

            SlideInTween.Completed:Connect(function()
                TweenService:Create(NotificationFrame_Stroke, TweenInfo.new(0.2), { Transparency = 0 }):Play()
                TweenService:Create(Title,   TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
                TweenService:Create(Content, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
                TweenService:Create(ProgressBarParent, TweenInfo.new(0.2), { BackgroundTransparency = 0 }):Play()
                TweenService:Create(ProgressBar,       TweenInfo.new(0.2), { BackgroundTransparency = 0 }):Play()
                if Icon and Icon.Parent then
                    TweenService:Create(Icon, TweenInfo.new(0.2), { ImageTransparency = 0 }):Play()
                end

                task.wait(0.25)

                if (typeof(NotificationConfig.Time) == "string" and NotificationConfig.Time == "inf")
                   or NotificationConfig.Time == 0 then
                    ProgressBarParent:Destroy()
                else
                    barTween:Play()
                    task.delay(NotificationConfig.Time, function()
                        if not isDismissed then
                            DismissNotification()
                        end
                    end)
                end
            end)

            closeNotifButton.MouseButton1Click:Connect(DismissNotification)
        end)
    end
end