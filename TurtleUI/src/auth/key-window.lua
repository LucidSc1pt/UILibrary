return function(Ctx)
    local library   = Ctx.Library
    local Create    = Ctx.Instance.create
    local ScreenGui = Ctx.ScreenGui

    local function resolveTheme(themeName)
        themeName = themeName or library.SelectedTheme
        return library.Themes[themeName] or library.Themes.Default
    end

    function Ctx.Auth.createKeyWindow(keySettings, folderName, onSuccess, onCancel)
        keySettings = keySettings or {}
        local fileName = keySettings.FileName or "SavedKey.txt"
        local checkKeyBtn
        local closeKeyWindowBtn
        local getKeyBtn

        local theme = resolveTheme(keySettings.Theme)

        local overlay = Create("Frame", {
            Name                  = "KeyOverlay",
            Parent                = ScreenGui,
            Size                  = UDim2.new(1, 0, 1, 0),
            BackgroundColor3      = Color3.fromRGB(10, 10, 12),
            BackgroundTransparency = 0.2,
            ZIndex                = 16 + Ctx.zindex,
        })

        local keyFrame = Create("Frame", {
            Name             = "KeyFrame",
            Parent           = overlay,
            AnchorPoint      = Vector2.new(0.5, 0.5),
            Position         = UDim2.new(0.5, 0, 0.5, 0),
            Size             = UDim2.new(0, 340, 0, 210),
            BackgroundColor3 = theme.WindowBackground,
            ZIndex           = 2001,
        })

        Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = keyFrame })
        Create("UIStroke", { Color = theme.WindowBorder, Thickness = 1, Parent = keyFrame })

        local btnClose = Create("TextButton", {
            Name                  = "CloseButton",
            Parent                = keyFrame,
            AnchorPoint           = Vector2.new(1, 0),
            Position              = UDim2.new(1, -10, 0, 10),
            Size                  = UDim2.new(0, 24, 0, 24),
            BackgroundTransparency = 1,
            Font                  = Enum.Font.SourceSansBold,
            Text                  = "✕",
            TextColor3            = Color3.fromRGB(160, 165, 175),
            TextSize              = 16,
            ZIndex                = 2002,
        })

        local function cleanup()
            if checkKeyBtn then checkKeyBtn:Disconnect() end
            if closeKeyWindowBtn then closeKeyWindowBtn:Disconnect() end
            if getKeyBtn then getKeyBtn:Disconnect() end
            if overlay and overlay.Parent then overlay:Destroy() end
        end

        closeKeyWindowBtn = btnClose.MouseButton1Click:Connect(function()
            cleanup()
            if type(onCancel) == "function" then
                local ok, err = pcall(onCancel)
                if not ok then warn("[TurtleUI] key-window onCancel error: " .. tostring(err)) end
            end
        end)

        Create("TextLabel", {
            Parent                = keyFrame,
            Position              = UDim2.new(0, 15, 0, 12),
            Size                  = UDim2.new(1, -55, 0, 20),
            Font                  = Enum.Font.SourceSansBold,
            Text                  = keySettings.Title or "Key System",
            TextColor3            = Color3.fromRGB(245, 246, 250),
            TextSize              = 16,
            TextXAlignment        = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1,
        })

        Create("TextLabel", {
            Parent                = keyFrame,
            Position              = UDim2.new(0, 15, 0, 32),
            Size                  = UDim2.new(1, -30, 0, 18),
            Font                  = Enum.Font.SourceSans,
            Text                  = keySettings.Subtitle or "Enter key to access script",
            TextColor3            = Color3.fromRGB(160, 165, 175),
            TextSize              = 13,
            TextXAlignment        = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1,
        })

        local keyInput = Create("TextBox", {
            Parent           = keyFrame,
            Position         = UDim2.new(0, 15, 0, 60),
            Size             = UDim2.new(1, -30, 0, 36),
            BackgroundColor3 = Color3.fromRGB(20, 22, 26),
            Font             = Enum.Font.SourceSans,
            PlaceholderText  = "Paste Key Here...",
            Text             = "",
            TextColor3       = Color3.fromRGB(240, 240, 240),
            TextSize         = 14,
            ClearTextOnFocus = false,
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = keyInput })
        local inputStroke = Create("UIStroke", { Color = Color3.fromRGB(45, 48, 55), Parent = keyInput })

        Create("TextLabel", {
            Parent                = keyFrame,
            Position              = UDim2.new(0, 15, 0, 102),
            Size                  = UDim2.new(1, -30, 0, 18),
            Font                  = Enum.Font.SourceSansItalic,
            Text                  = keySettings.Note or "",
            TextColor3            = Color3.fromRGB(241, 196, 15),
            TextSize              = 12,
            TextXAlignment        = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1,
        })

        local btnCheck = Create("TextButton", {
            Parent           = keyFrame,
            Position         = UDim2.new(0, 15, 1, -48),
            Size             = UDim2.new(0, 150, 0, 34),
            BackgroundColor3 = Color3.fromRGB(46, 204, 113),
            Font             = Enum.Font.SourceSansBold,
            Text             = "Submit Key",
            TextColor3       = Color3.fromRGB(255, 255, 255),
            TextSize         = 14,
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btnCheck })

        local btnGetKey = Create("TextButton", {
            Parent           = keyFrame,
            Position         = UDim2.new(1, -165, 1, -48),
            Size             = UDim2.new(0, 150, 0, 34),
            BackgroundColor3 = Color3.fromRGB(52, 152, 219),
            Font             = Enum.Font.SourceSansBold,
            Text             = "Get Key (Copy Link)",
            TextColor3       = Color3.fromRGB(255, 255, 255),
            TextSize         = 14,
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btnGetKey })

        local isChecking = false

        checkKeyBtn = btnCheck.MouseButton1Click:Connect(function()
            if isChecking then return end
            isChecking = true
            btnCheck.Text = "Checking..."

            task.spawn(function()
                local input = keyInput.Text
                local isValid, reason = Ctx.Auth.isKeyValid(input, keySettings)

                if isValid then
                    if keySettings.SaveKey ~= false then
                        Ctx.Auth.saveKey(folderName, fileName, input)
                    end
                    cleanup()
                    if type(onSuccess) == "function" then
                        local ok, err = pcall(onSuccess)
                        if not ok then warn("[TurtleUI] key-window onSuccess error: " .. tostring(err)) end
                    end
                else
                    inputStroke.Color              = Color3.fromRGB(231, 76, 60)
                    keyInput.Text                  = ""
                    keyInput.PlaceholderText       = (reason == "NETWORK_ERROR")
                        and "Network Error! Try again..."
                        or  "Invalid Key! Try Again..."
                    btnCheck.Text                  = "Submit Key"
                    isChecking                     = false

                    task.delay(2, function()
                        if inputStroke and inputStroke.Parent then
                            inputStroke.Color        = Color3.fromRGB(45, 48, 55)
                            keyInput.PlaceholderText = "Paste Key Here..."
                        end
                    end)
                end
            end)
        end)

        getKeyBtn = btnGetKey.MouseButton1Click:Connect(function()
            if keySettings.URL and setclipboard then
                setclipboard(keySettings.URL)
                btnGetKey.Text = "Copied to Clipboard!"
                task.delay(1.5, function()
                    if btnGetKey and btnGetKey.Parent then
                        btnGetKey.Text = "Get Key (Copy Link)"
                    end
                end)
            end
        end)
    end
end