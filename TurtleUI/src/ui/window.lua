return function(Ctx)
    local library   = Ctx.Library
    local Create    = Ctx.Instance.create
    local ScreenGui = Ctx.ScreenGui
    local ThemeReg  = Ctx.ThemeRegistry

    local ALIGN_MAP = {
        Left   = Enum.TextXAlignment.Left,
        Center = Enum.TextXAlignment.Center,
        Right  = Enum.TextXAlignment.Right,
    }

    local function resolveTheme()
        return library.Themes[library.SelectedTheme] or library.Themes.Default
    end

    function library:CreateWindow(WinConfig)
        WinConfig = WinConfig or {}

        -- // Defaults // --
        WinConfig.Title                = WinConfig.Title or "TurtleUiLib"
        WinConfig.SubTitle             = WinConfig.SubTitle or "Ui Library V2"
        WinConfig.Size                 = WinConfig.Size or UDim2.new(0, 220, 0, 288)
        WinConfig.Keybind              = WinConfig.Keybind or "LeftControl"
        WinConfig.MobileUI             = WinConfig.MobileUI or false
        WinConfig.MobileUIText         = WinConfig.MobileUIText or "Show TurtleUiLib"
        WinConfig.Position             = WinConfig.Position or UDim2.new(0, Ctx.xOffset, 0, 90)
        WinConfig.TabPosition          = WinConfig.TabPosition or "Top"
        WinConfig.ContentFillDirection = WinConfig.ContentFillDirection or "Vertical"
        WinConfig.HeaderIcon           = WinConfig.HeaderIcon or ""

        -- ✅ fix: `or true` sebelumnya memaksa selalu true
        if WinConfig.IsDebugMode == nil then
            WinConfig.IsDebugMode = true
        end

        -- // Window counters & z-index // --
        Ctx.windowCount = (Ctx.windowCount or 0) + 1
        local winCount  = Ctx.windowCount
        Ctx.zindex      = Ctx.zindex * winCount

        if WinConfig.IsDebugMode then
            library.IsDebug = true
        end

        -- // Config saving // --
        local configSettings   = WinConfig.ConfigurationSaving or {}
        local folderName       = configSettings.FolderName or "TurtleUI_Settings"
        local defaultFileName  = (configSettings.FileName and configSettings.FileName ~= "")
            and configSettings.FileName
            or  tostring(game.GameId)

        Ctx.CurrentConfigName = defaultFileName
        Ctx.CurrentFolderName = folderName

        -- // Key system (blocking) // --
        if WinConfig.KeySystem and WinConfig.KeySettings then
            local keySettings = WinConfig.KeySettings
            local fileName    = keySettings.FileName or "SavedKey.txt"
            local savedKey    = Ctx.Auth.getSavedKey(folderName, fileName, keySettings)
            local isVerified  = false

            if savedKey then
                isVerified = true
            else
                local keySignal = Instance.new("BindableEvent")

                Ctx.Auth.createKeyWindow(
                    keySettings,
                    folderName,
                    function()
                        isVerified = true
                        keySignal:Fire(true)
                    end,
                    function()
                        isVerified = false
                        keySignal:Fire(false)
                    end
                )

                local success = keySignal.Event:Wait()
                keySignal:Destroy()

                if not success or not isVerified then
                    return nil
                end
            end
        end

        -- // Theme override per-window // --
        if typeof(WinConfig.Theme) == "string" and WinConfig.Theme ~= "" then
            library.SelectedTheme = WinConfig.Theme
        end

        -- // Root window frame // --
        local UiWindow = Create("Frame", {
            Name                  = "UiWindow_" .. Ctx.windowCount,
            Parent                = ScreenGui,
            BackgroundTransparency = 1,
            BorderColor3          = Color3.fromRGB(0, 151, 230),
            Position              = WinConfig.Position,
            Size                  = WinConfig.Size,
            ZIndex                = 4 + Ctx.zindex,
            Active                = false,
            ClipsDescendants      = true,
        })

        Create("UIListLayout", {
            FillDirection       = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment   = Enum.VerticalAlignment.Top,
            Padding             = UDim.new(0, 0),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = UiWindow,
        })

        Ctx.xOffset = Ctx.xOffset + 230

        -- // Header // --
        local Header = Create("Frame", {
            Name            = "Header",
            Parent          = UiWindow,
            BorderSizePixel = 0,
            Size            = UDim2.new(1, 0, 0, 33),
            ZIndex          = 5 + Ctx.zindex,
            Active          = true,
        })
        ThemeReg.add(Header, "Header", "BackgroundColor3")

        local HeaderContentHolder = Create("Frame", {
            AnchorPoint           = Vector2.new(0, 0.5),
            Name                  = "HeaderContentHolder",
            Parent                = Header,
            BackgroundTransparency = 1,
            Position              = UDim2.new(0, 0, 0.5, 0),
            Size                  = UDim2.new(1, -67, 1, 0),
            ZIndex                = 5 + Ctx.zindex,
            Active                = false,
        })

        Create("UIListLayout", {
            FillDirection       = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment   = Enum.VerticalAlignment.Center,
            Padding             = UDim.new(0, 2),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = HeaderContentHolder,
        })

        Create("UIPadding", {
            Parent        = HeaderContentHolder,
            PaddingTop    = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingLeft   = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 5),
        })

        local HeaderIconLabel = Create("ImageLabel", {
            Size                  = UDim2.new(0, 30, 0, 30),
            BackgroundTransparency = 1,
            ImageColor3           = Color3.fromRGB(240, 240, 240),
            Name                  = "HeaderIconLabel",
            LayoutOrder           = 1,
            ZIndex                = 8 + Ctx.zindex,
            Parent                = HeaderContentHolder,
        })
        ThemeReg.add(HeaderIconLabel, "HeaderText", "ImageColor3")

        if WinConfig.HeaderIcon and WinConfig.HeaderIcon ~= "" then
            Ctx.Icons.apply(HeaderIconLabel, WinConfig.HeaderIcon)
        else
            HeaderIconLabel:Destroy()
        end

        local HeaderTextHolder = Create("Frame", {
            LayoutOrder           = 2,
            AnchorPoint           = Vector2.new(0, 0),
            Name                  = "HeaderTextHolder",
            AutomaticSize         = Enum.AutomaticSize.X,
            Parent                = HeaderContentHolder,
            BackgroundTransparency = 1,
            Position              = UDim2.new(0, 0, 0, 0),
            Size                  = UDim2.new(0, 30, 1, 0),
            ZIndex                = 5 + Ctx.zindex,
            Active                = false,
        })

        Create("UIListLayout", {
            FillDirection       = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment   = Enum.VerticalAlignment.Top,
            Padding             = UDim.new(0, 0),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = HeaderTextHolder,
        })

        local HeaderText = Create("TextLabel", {
            LayoutOrder           = 1,
            Parent                = HeaderTextHolder,
            Name                  = "HeaderText",
            AutomaticSize         = Enum.AutomaticSize.X,
            Size                  = UDim2.new(0, 30, 0.5, 0),
            Position              = UDim2.new(0, 0, 0, 0),
            Font                  = Enum.Font.SourceSansBold,
            TextSize              = 18,
            BackgroundTransparency = 1,
            Text                  = WinConfig.Title,
            TextXAlignment        = Enum.TextXAlignment.Left,
            ZIndex                = 6 + Ctx.zindex,
            Active                = false,
        })
        ThemeReg.add(HeaderText, "HeaderText", "TextColor3")

        local SubHeaderText = Create("TextLabel", {
            LayoutOrder           = 2,
            Parent                = HeaderTextHolder,
            Name                  = "SubHeaderText",
            AutomaticSize         = Enum.AutomaticSize.X,
            Size                  = UDim2.new(0, 30, 0.5, 0),
            Position              = UDim2.new(0, 0, 0, 0),
            Font                  = Enum.Font.SourceSansBold,
            TextSize              = 12,
            BackgroundTransparency = 1,
            Text                  = WinConfig.SubTitle,
            TextXAlignment        = Enum.TextXAlignment.Left,
            ZIndex                = 6 + Ctx.zindex,
            Active                = false,
        })
        ThemeReg.add(SubHeaderText, "SubHeaderText", "TextColor3")

        -- ✅ fix: original `SubTitle and (SubTitle == nil and ...)` tidak pernah fire
        if not WinConfig.SubTitle or WinConfig.SubTitle == "" then
            HeaderText.Size = UDim2.new(1, 0, 1, 0)
            SubHeaderText:Destroy()
        end

        Ctx.Drag.make(Header, UiWindow)

        -- // Body // --
        local Window = Create("Frame", {
            Name            = "Window",
            Parent          = UiWindow,
            BorderSizePixel = 0,
            Position        = UDim2.new(0, 0, 0, 0),
            Size            = UDim2.new(1, 0, 1, -33),
            ZIndex          = 1 + Ctx.zindex,
            Active          = false,
        })
        ThemeReg.add(Window, "WindowBackground", "BackgroundColor3")

        local winsLayoutHolder = Create("UIListLayout", {
            FillDirection       = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment   = Enum.VerticalAlignment.Top,
            Padding             = UDim.new(0, 2),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = Window,
        })

        -- // Window utility buttons // --
        local utilityButt = Create("Frame", {
            AnchorPoint           = Vector2.new(1, 0.5),
            Size                  = UDim2.new(0, 22, 0, 22),
            Position              = UDim2.new(1, -5, 0.5, 0),
            AutomaticSize         = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Parent                = Header,
        })

        Create("UIListLayout", {
            FillDirection       = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment   = Enum.VerticalAlignment.Center,
            Padding             = UDim.new(0, 2),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = utilityButt,
        })

        local Minimise = Instance.new("TextButton")
        Minimise.Name                  = "Minimise"
        Minimise.Parent                = utilityButt
        Minimise.BackgroundColor3      = Color3.fromRGB(0, 168, 255)
        Minimise.BackgroundTransparency = 1
        Minimise.BorderColor3          = Color3.fromRGB(0, 168, 255)
        Minimise.Position              = UDim2.new(0, 0, 0, 0)
        Minimise.Size                  = UDim2.new(0, 22, 0, 22)
        Minimise.ZIndex                = 7 + Ctx.zindex
        Minimise.Font                  = Enum.Font.SourceSansBold
        Minimise.Text                  = "–"
        Minimise.TextSize              = 20
        ThemeReg.add(Minimise, "HeaderText", "TextColor3")

        Ctx.SafeConnect(Minimise.MouseButton1Click, function()
            Window.Visible   = not Window.Visible
            Minimise.Text    = Window.Visible and "–" or "+"
        end)

        -- // Close button & keybind (hanya untuk window lebar ≥ 380) // --
        if UiWindow.Size.X.Offset >= 380 then
            local CloseWindowBtn = Create("ImageButton", {
                Size                  = UDim2.new(0, 22, 0, 22),
                BackgroundTransparency = 1,
                ZIndex                = 7 + Ctx.zindex,
                Parent                = utilityButt,
                Image                 = "rbxassetid://7072725342",
            })
            ThemeReg.add(CloseWindowBtn, "HeaderText", "ImageColor3")

            if WinConfig.Keybind then
                Ctx.Keybind.toggle(WinConfig.Keybind, UiWindow)
            end

            local MobileUIToggle = Create("Frame", {
                AnchorPoint           = Vector2.new(0.5, 0.5),
                AutomaticSize         = Enum.AutomaticSize.X,
                Parent                = ScreenGui,
                Size                  = UDim2.new(0.1, 0, 0, 40),
                Position              = UDim2.new(0.5, 0, 0.1, 0),
                BackgroundTransparency = 0.05,
                Visible               = false,
            })
            ThemeReg.add(MobileUIToggle, "WindowBackground", "BackgroundColor3")

            local MobileUIButton = Create("TextButton", {
                Parent                = MobileUIToggle,
                AutomaticSize         = Enum.AutomaticSize.X,
                Name                  = "Click",
                BackgroundTransparency = 1,
                ZIndex                = 15 + Ctx.zindex,
                Size                  = UDim2.new(1, 0, 1, 0),
            })

            Create("UIPadding", {
                Parent        = MobileUIButton,
                PaddingTop    = UDim.new(0, 2),
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft   = UDim.new(0, 8),
                PaddingRight  = UDim.new(0, 8),
            })

            local uiMobileDragPoint = Create("ImageLabel", {
                Parent                = MobileUIButton,
                Name                  = "DragPoint",
                Active                = true,
                BackgroundTransparency = 1,
                AnchorPoint           = Vector2.new(0, 0.5),
                Position              = UDim2.new(0, 0, 0.5, 0),
                Size                  = UDim2.new(0, 20, 0, 20),
                ZIndex                = 15 + Ctx.zindex,
                Image                 = "rbxassetid://7072725342",
            })

            local uiMobileTitle = Create("TextLabel", {
                Parent                = MobileUIButton,
                AnchorPoint           = Vector2.new(0, 0.5),
                AutomaticSize         = Enum.AutomaticSize.X,
                Size                  = UDim2.new(0, 0, 1, 0),
                Position              = UDim2.new(0, 25, 0.5, 0),
                Font                  = Enum.Font.GothamBlack,
                BackgroundTransparency = 1,
                ZIndex                = 15 + Ctx.zindex,
                Text                  = WinConfig.MobileUIText,
                TextSize              = 14,
            })
            ThemeReg.add(uiMobileTitle, "NormalText", "TextColor3")

            Ctx.Drag.make(uiMobileDragPoint, MobileUIToggle)

            Ctx.SafeConnect(MobileUIButton.MouseButton1Click, function()
                UiWindow.Visible = not UiWindow.Visible
                if WinConfig.MobileUI then
                    MobileUIToggle.Visible = false
                end
            end)

            Ctx.SafeConnect(CloseWindowBtn.MouseButton1Click, function()
                UiWindow.Visible = not UiWindow.Visible
                if WinConfig.MobileUI then
                    MobileUIToggle.Visible = true
                end
            end)
        end

        -- // Tab holder // --
        local TabHolder = Create("ScrollingFrame", {
            Name                  = "TabFrame",
            Parent                = Window,
            BackgroundColor3      = Color3.fromRGB(45, 45, 45),
            BorderSizePixel       = 0,
            CanvasSize            = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize   = Enum.AutomaticSize.X,
            ScrollingDirection    = Enum.ScrollingDirection.X,
            ElasticBehavior       = Enum.ElasticBehavior.Never,
            ScrollBarThickness    = 0,
            Size                  = UDim2.new(1, 0, 0, 35),
            ZIndex                = 8 + Ctx.zindex,
            Visible               = false,
            Active                = true,
        })

        Create("UIListLayout", {
            Name                = "TabHolderListLayout",
            FillDirection       = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment   = Enum.VerticalAlignment.Center,
            Padding             = UDim.new(0, 5),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = TabHolder,
        })

        Create("UIPadding", {
            PaddingRight = UDim.new(0, 5),
            PaddingLeft  = UDim.new(0, 5),
            Parent       = TabHolder,
        })

        -- // Content area // --
        local contentArea = Instance.new("Frame")
        contentArea.Name                  = "contentArea"
        contentArea.ZIndex                = 9 + Ctx.zindex
        contentArea.BackgroundTransparency = 1
        contentArea.Position              = UDim2.new(0, 0, 0, 0)
        contentArea.Size                  = UDim2.new(1, 0, 1, 0)
        contentArea.Parent                = Window

        local WindowScroll = Create("ScrollingFrame", {
            Name                = "WindowScroll",
            Parent              = contentArea,
            BackgroundTransparency = 1,
            BorderSizePixel     = 0,
            CanvasSize          = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection  = Enum.ScrollingDirection.Y,
            ScrollBarThickness  = 0,
            ElasticBehavior     = Enum.ElasticBehavior.Never,
            Size                = UDim2.new(1, 0, 1, 0),
            ZIndex              = 10 + Ctx.zindex,
            Visible             = true,
            Active              = true,
        })

        Create("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            PaddingTop    = UDim.new(0, 5),
            PaddingRight  = UDim.new(0, 0),
            PaddingLeft   = UDim.new(0, 0),
            Parent        = WindowScroll,
        })

        Create("UIListLayout", {
            FillDirection       = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment   = Enum.VerticalAlignment.Top,
            Padding             = UDim.new(0, 5),
            SortOrder           = Enum.SortOrder.LayoutOrder,
            Parent              = WindowScroll,
        })

        -- // Window object // --
        local window = {
            _autoSaveConnected = false,
            gui                = ScreenGui,
            mainFrame          = UiWindow,
            contentArea        = contentArea,
            sidebarFrame       = TabHolder,
            fastScroll         = WindowScroll,
            FolderName         = folderName,
            ConfigName         = defaultFileName,
            tabs               = {},
            isInitialized      = false,
            isTabMode          = false,
            activeTab          = nil,
        }

        Ctx.Inject(window, window.fastScroll, WinConfig)

        -- // AddBadge // --
        function window:AddBadge(BadgeConfig)
            BadgeConfig = BadgeConfig or {}
            BadgeConfig.Title      = BadgeConfig.Title or "V1.0.0"
            BadgeConfig.Color      = BadgeConfig.Color or Color3.fromRGB(255, 68, 68)
            BadgeConfig.TitleColor = BadgeConfig.TitleColor or Color3.fromRGB(255, 255, 255)
            BadgeConfig.Icon       = BadgeConfig.Icon or ""

            local BagdeFrame = Create("Frame", {
                Name                  = BadgeConfig.Title,
                LayoutOrder           = 3,
                Parent                = HeaderContentHolder,
                BackgroundColor3      = BadgeConfig.Color,
                BackgroundTransparency = 0,
                BorderSizePixel       = 0,
                Position              = UDim2.new(0, 0, 0, 0),
                Size                  = UDim2.new(0.25, 0, 0, 30),
                ZIndex                = 8 + Ctx.zindex,
                Visible               = true,
                Active                = false,
            })

            Create("UIListLayout", {
                FillDirection       = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment   = Enum.VerticalAlignment.Center,
                Padding             = UDim.new(0, 6),
                SortOrder           = Enum.SortOrder.LayoutOrder,
                Parent              = BagdeFrame,
            })

            Create("UIPadding", {
                PaddingBottom = UDim.new(0, 5),
                PaddingTop    = UDim.new(0, 5),
                PaddingRight  = UDim.new(0, 5),
                PaddingLeft   = UDim.new(0, 5),
                Parent        = BagdeFrame,
            })

            Create("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent       = BagdeFrame,
            })

            local Iccon = Create("ImageLabel", {
                Size                  = UDim2.new(0, 24, 0, 24),
                BackgroundTransparency = 1,
                ImageColor3           = Color3.fromRGB(240, 240, 240),
                Name                  = "Icon",
                LayoutOrder           = 1,
                ZIndex                = 8 + Ctx.zindex,
                Parent                = BagdeFrame,
            })

            if BadgeConfig.Icon and BadgeConfig.Icon ~= "" then
                Ctx.Icons.apply(Iccon, BadgeConfig.Icon)
            else
                Iccon:Destroy()
            end

            Create("TextLabel", {
                LayoutOrder      = 2,
                Parent           = BagdeFrame,
                BackgroundTransparency = 1,
                BorderSizePixel  = 0,
                Position         = UDim2.new(0, 0, 0, 0),
                Size             = UDim2.new(1, -29, 1, 0),
                Font             = Enum.Font.Gotham,
                Text             = BadgeConfig.Title,
                TextSize         = 14,
                TextColor3       = BadgeConfig.TitleColor,
                TextXAlignment   = Enum.TextXAlignment.Left,
                ZIndex           = 8 + Ctx.zindex,
                Visible          = true,
                Active           = false,
            })

            return BagdeFrame
        end

        -- // AddTab // --
        function window:AddTab(TabConfig)
            TabConfig = TabConfig or {}
            TabConfig.Title = TabConfig.Title or "Main"
            TabConfig.Icon  = TabConfig.Icon  or "sword"

            if not window.isTabMode then
                window.isTabMode          = true
                window.fastScroll.Visible = false
                window.sidebarFrame.Visible = true
            end

            local tab = {
                type              = "tab",
                title             = TabConfig.Title,
                buttonInstance    = nil,
                containerInstance = nil,
            }

            if WinConfig.TabPosition == "Top" then
                winsLayoutHolder.FillDirection = Enum.FillDirection.Vertical
                window.sidebarFrame.LayoutOrder  = 1
                window.contentArea.Size          = UDim2.new(1, 0, 1, -35)
                window.contentArea.LayoutOrder   = 2
                window.sidebarFrame.TabHolderListLayout.FillDirection     = Enum.FillDirection.Horizontal
                window.sidebarFrame.TabHolderListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            elseif WinConfig.TabPosition == "Bottom" then
                winsLayoutHolder.FillDirection = Enum.FillDirection.Vertical
                window.sidebarFrame.LayoutOrder  = 2
                window.contentArea.Size          = UDim2.new(1, 0, 1, -35)
                window.contentArea.LayoutOrder   = 1
                window.sidebarFrame.TabHolderListLayout.FillDirection     = Enum.FillDirection.Horizontal
                window.sidebarFrame.TabHolderListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            elseif WinConfig.TabPosition == "Left" then
                winsLayoutHolder.FillDirection = Enum.FillDirection.Horizontal
                window.sidebarFrame.LayoutOrder  = 1
                window.sidebarFrame.Size         = UDim2.new(0, 65, 1, 0)
                window.contentArea.Size          = UDim2.new(1, -65, 1, 0)
                window.contentArea.LayoutOrder   = 2
                window.sidebarFrame.TabHolderListLayout.FillDirection     = Enum.FillDirection.Vertical
                window.sidebarFrame.TabHolderListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
            elseif WinConfig.TabPosition == "Right" then
                winsLayoutHolder.FillDirection = Enum.FillDirection.Horizontal
                window.sidebarFrame.LayoutOrder  = 2
                window.sidebarFrame.Size         = UDim2.new(0, 65, 1, 0)
                window.contentArea.Size          = UDim2.new(1, -65, 1, 0)
                window.contentArea.LayoutOrder   = 1
                window.sidebarFrame.TabHolderListLayout.FillDirection     = Enum.FillDirection.Vertical
                window.sidebarFrame.TabHolderListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
            end

            local theme = resolveTheme()

            -- ✅ fix: original `~= "Right" or ~= "Left"` selalu true. Ganti `and`.
            local tabSize = (WinConfig.TabPosition ~= "Left" and WinConfig.TabPosition ~= "Right")
                and UDim2.new(0.25, 0, 0, 30)
                or  UDim2.new(1, 0, 0, 30)

            local tabButtonFrame = Create("Frame", {
                Name                  = TabConfig.Title,
                Parent                = window.sidebarFrame,
                BackgroundColor3      = theme.TabBtnBackground,
                BackgroundTransparency = 0,
                BorderSizePixel       = 0,
                Position              = UDim2.new(0, 0, 0, 0),
                Size                  = tabSize,
                ZIndex                = 8 + Ctx.zindex,
                Visible               = true,
                Active                = true,
            })

            local tabButton = Create("TextButton", {
                Name                  = "_Button",
                Parent                = tabButtonFrame,
                BackgroundColor3      = Color3.fromRGB(25, 25, 25),
                BackgroundTransparency = 1,
                BorderSizePixel       = 0,
                Position              = UDim2.new(0, 0, 0, 0),
                Size                  = UDim2.new(1, 0, 1, 0),
                Font                  = Enum.Font.GothamSemibold,
                TextTransparency      = 1,
                ZIndex                = 8 + Ctx.zindex,
                Visible               = true,
                Active                = false,
            })

            Create("UIListLayout", {
                FillDirection       = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment   = Enum.VerticalAlignment.Center,
                Padding             = UDim.new(0, 6),
                SortOrder           = Enum.SortOrder.LayoutOrder,
                Parent              = tabButton,
            })

            Create("UIPadding", {
                PaddingBottom = UDim.new(0, 5),
                PaddingTop    = UDim.new(0, 5),
                PaddingRight  = UDim.new(0, 5),
                PaddingLeft   = UDim.new(0, 5),
                Parent        = tabButton,
            })

            local Iccon = Create("ImageLabel", {
                Size                  = UDim2.new(0, 24, 0, 24),
                BackgroundTransparency = 1,
                ImageColor3           = Color3.fromRGB(240, 240, 240),
                Name                  = "Icon",
                LayoutOrder           = 1,
                ZIndex                = 8 + Ctx.zindex,
                Parent                = tabButton,
            })

            if TabConfig.Icon and TabConfig.Icon ~= "" then
                Ctx.Icons.apply(Iccon, TabConfig.Icon)
            else
                Iccon:Destroy()
            end

            local tabButtonTitle = Create("TextLabel", {
                LayoutOrder           = 2,
                Parent                = tabButton,
                BackgroundColor3      = Color3.fromRGB(25, 25, 25),
                BackgroundTransparency = 1,
                BorderSizePixel       = 0,
                Position              = UDim2.new(0, 0, 0, 0),
                Size                  = UDim2.new(1, -29, 1, 0),
                Font                  = Enum.Font.GothamSemibold,
                Text                  = TabConfig.Title,
                TextSize              = 14,
                TextXAlignment        = Enum.TextXAlignment.Left,
                ZIndex                = 8 + Ctx.zindex,
                Visible               = true,
                Active                = false,
            })
            ThemeReg.add(tabButtonTitle, "NormalText", "TextColor3")

            tab.buttonInstance = tabButtonFrame

            local tabContainer = Create("ScrollingFrame", {
                Name                  = "Content_" .. TabConfig.Title,
                Parent                = window.contentArea,
                BackgroundTransparency = 1,
                BorderSizePixel       = 0,
                CanvasSize            = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize   = Enum.AutomaticSize.Y,
                ScrollingDirection    = Enum.ScrollingDirection.Y,
                ElasticBehavior       = Enum.ElasticBehavior.Never,
                ScrollBarThickness    = 0,
                ZIndex                = 10 + Ctx.zindex,
                Size                  = UDim2.new(1, 0, 1, 0),
                Visible               = false,
                Active                = true,
            })

            Create("UIPadding", {
                PaddingBottom = UDim.new(0, 5),
                PaddingTop    = UDim.new(0, 5),
                PaddingRight  = UDim.new(0, 0),
                PaddingLeft   = UDim.new(0, 0),
                Parent        = tabContainer,
            })

            Create("UIListLayout", {
                FillDirection       = Enum.FillDirection[WinConfig.ContentFillDirection],
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment   = Enum.VerticalAlignment.Top,
                Padding             = UDim.new(0, 6),
                SortOrder           = Enum.SortOrder.LayoutOrder,
                Parent              = tabContainer,
            })

            tab.containerInstance = tabContainer

            Ctx.Inject(tab, tab.containerInstance, WinConfig)

            function tab:Select()
                local themeNow = resolveTheme()
                for _, otherTab in ipairs(window.tabs) do
                    if otherTab.containerInstance then
                        otherTab.containerInstance.Visible = false
                    end
                    if otherTab.buttonInstance then
                        otherTab.buttonInstance.BackgroundColor3 = themeNow.TabBtnBackground
                    end
                end

                tab.containerInstance.Visible = true
                tab.buttonInstance.BackgroundColor3 = themeNow.TabBtnBackgroundSelect
                window.activeTab = tab
            end

            Ctx.SafeConnect(tabButton.MouseButton1Click, function()
                tab:Select()
            end)

            table.insert(window.tabs, tab)

            if #window.tabs == 1 and window.activeTab == nil then
                tab:Select()
            end

            return tab
        end

        -- // AddTabDivider // --
        function window:AddTabDivider(config)
            -- ✅ fix: warning hanya muncul untuk TabPosition Top/Bottom
            if WinConfig.TabPosition ~= "Left" and WinConfig.TabPosition ~= "Right" and library.IsDebug then
                warn("AddTabDivider works only when TabPosition is 'Right' or 'Left'")
                return
            end

            config = type(config) == "table" and config or {}
            local theme = resolveTheme()
            config.Title      = config.Title or config.Name or config.Text or "Label"
            config.XAlignment = config.XAlignment or "Left"
            config.Size       = config.Size or UDim2.new(1, 0, 0, 1)
            config.Color      = config.Color or theme.ElementDivider or Color3.fromRGB(60, 64, 72)
            config.TextColor  = config.TextColor or theme.ElementDividerText or Color3.fromRGB(245, 246, 250)

            local divFrameParent = Create("Frame", {
                Parent                = window.sidebarFrame,
                Size                  = UDim2.new(1, 0, 0, 2),
                BackgroundTransparency = 1,
                Name                  = "_TabDiv_",
                AutomaticSize         = Enum.AutomaticSize.Y,
                ZIndex                = 8 + Ctx.zindex,
            })

            Create("UIPadding", {
                PaddingLeft   = UDim.new(0, 5),
                PaddingRight  = UDim.new(0, 5),
                PaddingBottom = UDim.new(0, 5),
                PaddingTop    = UDim.new(0, 5),
                Parent        = divFrameParent,
            })

            Create("UIListLayout", {
                FillDirection       = Enum.FillDirection.Vertical,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment   = Enum.VerticalAlignment.Top,
                Padding             = UDim.new(0, 5),
                SortOrder           = Enum.SortOrder.LayoutOrder,
                Parent              = divFrameParent,
            })

            Create("Frame", {
                LayoutOrder      = 2,
                Parent           = divFrameParent,
                Size             = config.Size,
                BackgroundColor3 = config.Color,
                BorderSizePixel  = 0,
                Name             = "Div",
                ZIndex           = 8 + Ctx.zindex,
            })

            if config.Title and config.Title ~= "" then
                Create("TextLabel", {
                    LayoutOrder           = 1,
                    AnchorPoint           = Vector2.new(0, 0),
                    Name                  = "DivText",
                    Parent                = divFrameParent,
                    BackgroundTransparency = 1,
                    Position              = UDim2.new(0, 0, 0, 0),
                    Size                  = UDim2.new(1, 0, 0, 5),
                    Font                  = Enum.Font.SourceSans,
                    Text                  = config.Title,
                    TextColor3            = config.TextColor,
                    TextSize              = 16,
                    TextWrapped           = true,
                    ZIndex                = 8 + Ctx.zindex,
                    TextXAlignment        = ALIGN_MAP[config.XAlignment] or Enum.TextXAlignment.Left,
                    AutomaticSize         = Enum.AutomaticSize.Y,
                    Active                = false,
                })
            end

            return divFrameParent
        end

        -- // AddTabLabel // --
        function window:AddTabLabel(config)
            if WinConfig.TabPosition ~= "Left" and WinConfig.TabPosition ~= "Right" and library.IsDebug then
                warn("AddTabLabel works only when TabPosition is 'Right' or 'Left'")
                return
            end

            config = type(config) == "table" and config or {}
            config.Title      = config.Title or config.Name or config.Text or "Label"
            config.XAlignment = config.XAlignment or "Left"
            config.Color      = config.Color or Color3.new(1, 1, 1)
            config.ColorTime  = config.ColorTime or 0.01

            local labelFrameParent = Create("Frame", {
                Parent                = window.sidebarFrame,
                Size                  = UDim2.new(1, 0, 0, 10),
                AutomaticSize         = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                ZIndex                = 8 + Ctx.zindex,
                Name                  = "_TabLabelHolder_",
            })

            local labelFrame = Create("Frame", {
                Parent                = labelFrameParent,
                AutomaticSize         = Enum.AutomaticSize.Y,
                Size                  = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                ZIndex                = 8 + Ctx.zindex,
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
                Text                  = config.Title,
                TextColor3            = Color3.fromRGB(245, 246, 250),
                TextSize              = 16,
                TextWrapped           = true,
                TextXAlignment        = ALIGN_MAP[config.XAlignment] or Enum.TextXAlignment.Left,
                ZIndex                = 8 + Ctx.zindex,
                Active                = false,
            })

            if typeof(config.Color) == "string" and config.Color == "Rainbow" then
                task.spawn(function()
                    local speed = config.ColorTime or 0.01
                    while Label.Parent and task.wait(speed) do
                        local hue = os.clock() % 5 / 5
                        Label.TextColor3 = Color3.fromHSV(hue, 1, 1)
                    end
                end)
            elseif typeof(config.Color) == "Color3" then
                Label.TextColor3 = config.Color
            end

            return labelFrameParent
        end

        -- // Auto-load config // --
        if configSettings.Enabled and configSettings.AutoLoadConfig then
            task.defer(function()
                pcall(function()
                    library:LoadConfig(folderName, defaultFileName)
                    library:Notification({
                        Title   = "Configuration",
                        Content = "Auto-loaded configuration.",
                        Time    = 5,
                    })
                end)
            end)
        end

        -- // Auto-save on leave // --
        if configSettings.Enabled and configSettings.AutoSave then
            if not window._autoSaveConnected then
                window._autoSaveConnected    = true
                library.GlobalAutoSave       = true

                Ctx.SafeConnect(Ctx.Services.Players.LocalPlayer.AncestryChanged, function(_, parent)
                    if not parent then
                        pcall(function()
                            library:SaveConfig(folderName, defaultFileName)
                            warn("[TurtleUI] Auto-saved configuration")
                        end)
                    end
                end)
            end
        end

        table.insert(library.OpenWindows, window)

        return window
    end
end