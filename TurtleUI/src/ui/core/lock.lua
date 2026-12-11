return function(Ctx)
    local Lock = {}

    function Lock.attach(controller, targetFrame, initialConfig)
        initialConfig = initialConfig or {}
        local lockOverlay = nil
        local isLocked    = false

        function controller:_isLocked()
            return isLocked
        end

        function controller:Lock(lockConfig)
            isLocked = true
            lockConfig = type(lockConfig) == "table" and lockConfig or { Text = lockConfig }
            local lockText = lockConfig.Text or lockConfig.Reason or "🔒 Premium"

            if lockOverlay and lockOverlay.Parent then
                local label = lockOverlay:FindFirstChild("LockLabel")
                if label then label.Text = lockText end
                lockOverlay.Visible = true
                return
            end

            lockOverlay                    = Instance.new("TextButton")
            lockOverlay.Name               = "LockOverlay"
            lockOverlay.Parent             = targetFrame
            lockOverlay.Size               = UDim2.new(1, 0, 1, 0)
            lockOverlay.Position           = UDim2.new(0, 0, 0, 0)
            lockOverlay.BackgroundColor3   = Color3.fromRGB(15, 15, 20)
            lockOverlay.BackgroundTransparency = 0.35
            lockOverlay.BorderSizePixel    = 0
            lockOverlay.Text               = ""
            lockOverlay.AutoButtonColor    = false
            lockOverlay.ZIndex             = (targetFrame.ZIndex or 1) + 50
            lockOverlay.ClipsDescendants   = true
            lockOverlay.ZIndex             = 15 + Ctx.zindex  -- preserve original quirk

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 4)
            corner.Parent = lockOverlay

            local stroke = Instance.new("UIStroke")
            stroke.Color        = Color3.fromRGB(241, 196, 15)
            stroke.Transparency = 0.6
            stroke.Thickness    = 1
            stroke.Parent       = lockOverlay

            local label = Instance.new("TextLabel")
            label.Name                 = "LockLabel"
            label.Parent               = lockOverlay
            label.Size                 = UDim2.new(1, -10, 1, 0)
            label.Position             = UDim2.new(0, 5, 0, 0)
            label.BackgroundTransparency = 1
            label.Font                 = Enum.Font.SourceSansBold
            label.Text                 = lockText
            label.TextColor3           = Color3.fromRGB(255, 215, 0)
            label.TextSize             = 13
            label.ZIndex               = lockOverlay.ZIndex + 1
            label.TextTruncate         = Enum.TextTruncate.AtEnd

            lockOverlay.Visible = true
        end

        function controller:Unlock()
            isLocked = false
            if lockOverlay then lockOverlay.Visible = false end
        end

        if initialConfig.Locked then
            controller:Lock(
                (initialConfig.LockText or initialConfig.LockTitle or initialConfig.LockName) or "🔒 Premium"
            )
        end

        return controller
    end

    Ctx.Lock = Lock
end