return function(Ctx)
    local library      = Ctx.Library
    local TweenService = Ctx.Services.TweenService
    local ScreenGui    = Ctx.ScreenGui
    local zindex       = Ctx.zindex  -- snapshot

    function library:Popup(config)
        config = config or {}
        config.Title      = config.Title or "Confirmation"
        config.Content    = config.Content or "Are you sure you want to proceed?"
        config.Mode       = config.Mode or "Alert"
        config.AcceptText = config.AcceptText or (config.Mode == "YesNo" and "Yes" or "OK")
        config.CancelText = config.CancelText or "No"
        config.OnAccept   = config.OnAccept or function() end
        config.OnCancel   = config.OnCancel or function() end

        local overlay = Instance.new("TextButton")
        overlay.Name                  = "PopupOverlay"
        overlay.Parent                = ScreenGui
        overlay.BackgroundColor3      = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 1
        overlay.Size                  = UDim2.new(1, 0, 1, 0)
        overlay.Text                  = ""
        overlay.AutoButtonColor       = false
        overlay.ZIndex                = 15 + zindex

        local popupFrame   = Instance.new("Frame")
        local popupCorner  = Instance.new("UICorner")
        local popupStroke  = Instance.new("UIStroke")
        local titleLabel   = Instance.new("TextLabel")
        local contentLabel = Instance.new("TextLabel")
        local buttonHolder = Instance.new("Frame")
        local buttonLayout = Instance.new("UIListLayout")

        popupFrame.Name                  = "PopupFrame"
        popupFrame.Parent                = overlay
        popupFrame.AnchorPoint           = Vector2.new(0.5, 0.5)
        popupFrame.Position              = UDim2.new(0.5, 0, 0.5, 0)
        popupFrame.Size                  = UDim2.new(0, 320, 0, 160)
        popupFrame.BackgroundColor3      = Color3.fromRGB(35, 39, 42)
        popupFrame.ClipsDescendants      = true
        popupFrame.ZIndex                = 15 + zindex

        popupCorner.CornerRadius = UDim.new(0, 8)
        popupCorner.Parent       = popupFrame

        popupStroke.Color   = Color3.fromRGB(60, 64, 72)
        popupStroke.Thickness = 1
        popupStroke.Parent  = popupFrame

        titleLabel.Name                  = "Title"
        titleLabel.Parent                = popupFrame
        titleLabel.BackgroundTransparency = 1
        titleLabel.Position              = UDim2.new(0, 15, 0, 12)
        titleLabel.Size                  = UDim2.new(1, -30, 0, 20)
        titleLabel.Font                  = Enum.Font.SourceSansBold
        titleLabel.Text                  = config.Title
        titleLabel.TextColor3            = Color3.fromRGB(245, 246, 250)
        titleLabel.TextSize              = 16
        titleLabel.TextXAlignment        = Enum.TextXAlignment.Left

        contentLabel.Name                  = "Content"
        contentLabel.Parent                = popupFrame
        contentLabel.BackgroundTransparency = 1
        contentLabel.Position              = UDim2.new(0, 15, 0, 38)
        contentLabel.Size                  = UDim2.new(1, -30, 0, 60)
        contentLabel.Font                  = Enum.Font.SourceSans
        contentLabel.Text                  = config.Content
        contentLabel.TextColor3            = Color3.fromRGB(189, 195, 199)
        contentLabel.TextSize              = 14
        contentLabel.TextWrapped           = true
        contentLabel.TextXAlignment        = Enum.TextXAlignment.Left
        contentLabel.TextYAlignment        = Enum.TextYAlignment.Top

        buttonHolder.Name                  = "ButtonHolder"
        buttonHolder.Parent                = popupFrame
        buttonHolder.BackgroundTransparency = 1
        buttonHolder.Position              = UDim2.new(0, 15, 1, -42)
        buttonHolder.Size                  = UDim2.new(1, -30, 0, 30)

        buttonLayout.Parent              = buttonHolder
        buttonLayout.FillDirection       = Enum.FillDirection.Horizontal
        buttonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        buttonLayout.Padding             = UDim.new(0, 8)

        local function createButton(text, bgCol, callback)
            local btn       = Instance.new("TextButton")
            local btnCorner = Instance.new("UICorner")
            local btnConn

            btn.Parent           = buttonHolder
            btn.Size             = UDim2.new(0, config.Mode == "YesNo" and 90 or 100, 1, 0)
            btn.BackgroundColor3 = bgCol
            btn.Font             = Enum.Font.SourceSansBold
            btn.Text             = text
            btn.TextColor3       = Color3.fromRGB(245, 246, 250)
            btn.TextSize         = 14
            btn.ZIndex           = 1002

            btnCorner.CornerRadius = UDim.new(0, 4)
            btnCorner.Parent       = btn

            btnConn = btn.MouseButton1Click:Connect(function()
                local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                TweenService:Create(overlay, tweenInfo, { BackgroundTransparency = 1 }):Play()
                local closeTween = TweenService:Create(popupFrame, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) })
                closeTween:Play()
                closeTween.Completed:Connect(function()
                    if btnConn then btnConn:Disconnect() end
                    overlay:Destroy()
                    if callback then
                        Ctx.Callback.exec(callback, config)
                    end
                end)
            end)
        end

        if config.Mode == "YesNo" then
            createButton(config.CancelText, Color3.fromRGB(72, 84, 96), config.OnCancel)
            createButton(config.AcceptText, Color3.fromRGB(232, 65, 24), config.OnAccept)
        else
            createButton(config.AcceptText, Color3.fromRGB(9, 132, 227), config.OnAccept)
        end

        popupFrame.Size = UDim2.new(0, 320, 0, 0)
        local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        TweenService:Create(overlay, TweenInfo.new(0.2), { BackgroundTransparency = 0.6 }):Play()
        TweenService:Create(popupFrame, tweenInfo, { Size = UDim2.new(0, 320, 0, 160) }):Play()
    end
end