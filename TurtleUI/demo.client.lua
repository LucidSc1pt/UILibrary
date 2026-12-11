--[[
    TurtleUI — Demo Script
    Semua fitur library didemokan di sini.

    Studio (Rojo):
        - Sync dist/TurtleUI.lua sebagai ModuleScript bernama "TurtleUIBundle"
          di ReplicatedStorage.
        - Jalankan file ini sebagai LocalScript.

    Executor:
        - Jalankan langsung. Akan load dist dari GitHub.
]]

-- ============================================================
-- 1. LOAD LIBRARY
-- ============================================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function loadTurtleUI(url)
    local ok, src = pcall(game.HttpGet, game, url)
    if not ok or not src or src == "" then
        error("[TurtleUI] Failed to fetch: " .. tostring(src), 0)
    end

    local fn, err = loadstring(src, "=TurtleUI")
    if not fn then
        error("[TurtleUI] Bundle syntax error:\n" .. tostring(err), 0)
    end

    local execOk, result = pcall(fn)
    if not execOk then
        error("[TurtleUI] Runtime error:\n" .. tostring(result), 0)
    end

    return result
end

local TurtleUI

if ReplicatedStorage:FindFirstChild("TurtleUIBundle") then
    -- Studio path
    TurtleUI = require(ReplicatedStorage.TurtleUIBundle)
else
    -- Executor path
    TurtleUI = loadTurtleUI(
        "https://raw.githubusercontent.com/LucidSc1pt/UILibrary/main/TurtleUI/dist/TurtleUI.lua"
    )
end

-- ============================================================
-- 2. THEME CUSTOM (opsional, demo AddTheme)
-- ============================================================
TurtleUI:AddTheme("Sunset", {
    WindowBackground        = Color3.fromRGB(45, 30, 40),
    WindowBorder            = Color3.fromRGB(60, 40, 50),
    UIWindow                = Color3.fromRGB(255, 100, 80),
    UIWindowBorder          = Color3.fromRGB(255, 100, 80),
    ElementDivider          = Color3.fromRGB(120, 80, 90),
    ElementDividerText      = Color3.fromRGB(200, 160, 170),
    TabDivider              = Color3.fromRGB(120, 80, 90),
    TabDividerText          = Color3.fromRGB(200, 160, 170),
    TabBtnBackground        = Color3.fromRGB(80, 50, 60),
    TabBtnBackgroundSelect  = Color3.fromRGB(255, 120, 100),
    Header                  = Color3.fromRGB(255, 120, 100),
    HeaderBorder            = Color3.fromRGB(255, 120, 100),
    HeaderText              = Color3.fromRGB(30, 20, 25),
    SubHeaderText           = Color3.fromRGB(80, 60, 65),
    NormalText              = Color3.fromRGB(245, 240, 240),
    NormalBackground        = Color3.fromRGB(55, 40, 45),
    DropdownOptionBackground = Color3.fromRGB(55, 40, 45),
    DropdownOptionTextHolder = Color3.fromRGB(180, 160, 165),
    DropdownOptionSelect     = Color3.fromRGB(80, 60, 65),
    BtnBorder               = Color3.fromRGB(150, 110, 120),
    ToggleFiller            = Color3.fromRGB(255, 180, 80),
    SliderFiller            = Color3.fromRGB(255, 180, 80),
})

-- ============================================================
-- 3. CREATE MAIN WINDOW
-- ============================================================
local window = TurtleUI:CreateWindow({
    Title     = "TurtleUI Demo",
    SubTitle  = "v2.0.0 — Feature Showcase",
    Size      = UDim2.new(0, 500, 0, 380),
    Position  = UDim2.new(0, 50, 0, 80),
    TabPosition = "Top",                     -- "Top" | "Bottom" | "Left" | "Right"
    ContentFillDirection = "Vertical",       -- "Vertical" | "Horizontal"
    HeaderIcon = "lucide:turtle",            -- atau "rbxassetid://..." atau angka
    IsDebugMode = true,
    Theme = "Default",                       -- atau "Sunset" dari AddTheme

    -- KeySystem (opsional, uncomment untuk test)
    -- KeySystem = true,
    -- KeySettings = {
    --     Title   = "Enter Key",
    --     Service = "luarmor",
    --     ScriptId = "your-script-id",
    --     URL     = "https://your-key-page.example.com",
    --     SaveKey = true,
    -- },

    -- Config saving (opsional)
    ConfigurationSaving = {
        Enabled          = true,
        FolderName       = "TurtleDemo",
        FileName         = "demo_config",
        AutoLoadConfig   = false,            -- load saat window dibuat
        AutoSave         = false,            -- save saat player leave
    },
})

assert(window, "Window gagal dibuat (key system ditolak?)")

-- Badge di header
window:AddBadge({ Title = "v2.0.0", Color = Color3.fromRGB(46, 204, 113), Icon = "lucide:badge-check" })

-- ============================================================
-- 4. TAB — MAIN (semua element umum)
-- ============================================================
local mainTab = window:AddTab({ Title = "Main", Icon = "lucide:home" })

mainTab:AddLabel({
    Title = "Selamat datang di demo TurtleUI!",
    XAlignment = "Left",
})

mainTab:AddDivider({ Title = "Interactive Elements" })

mainTab:AddButton({
    Title = "Klik Saya",
    Callback = function()
        TurtleUI:Notification({
            Title   = "Button clicked!",
            Content = "Callback berjalan dengan baik.",
            Type    = "Success",
            Time    = 3,
        })
    end,
})

mainTab:AddToggle({
    Title    = "Auto Save",
    Default  = false,
    Flag     = "AutoSaveEnabled",
    Callback = function(state)
        print("[Demo] AutoSave:", state)
    end,
})

mainTab:AddSlider({
    Title     = "WalkSpeed",
    Min       = 16,
    Max       = 100,
    Increment = 1,
    Default   = 16,
    Flag      = "WalkSpeed",
    Callback  = function(value)
        local char = game:GetService("Players").LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = value end
    end,
})

mainTab:AddTextBox({
    Title    = "Player Name",
    Default  = "",
    Flag     = "TargetPlayer",
    Callback = function(value)
        print("[Demo] TargetPlayer:", value)
    end,
})

mainTab:AddDropdown({
    Title    = "Select Mode",
    Items    = { "Normal", "Advanced", "Turbo", "Custom" },
    Default  = "Normal",
    Flag     = "Mode",
    Callback = function(value)
        print("[Demo] Mode:", value)
    end,
})

mainTab:AddDropdown({
    Title       = "Multi Select",
    Items       = { "ESP", "Aimbot", "Fly", "Speed", "Jump" },
    MultiSelect = true,
    Default     = {},
    Flag        = "Features",
    Callback    = function(values)
        print("[Demo] Features:", table.concat(values, ", "))
    end,
})

mainTab:AddDropdown({
    Title    = "Floating Dropdown",
    Items    = { "Option A", "Option B", "Option C" },
    Floating = true,
    Flag     = "FloatingOpt",
})

-- ============================================================
-- 5. TAB — VISUALS (colorpicker, keybind)
-- ============================================================
local visualsTab = window:AddTab({ Title = "Visuals", Icon = "lucide:palette" })

visualsTab:AddColorPicker({
    Title    = "ESP Color",
    Default  = Color3.fromRGB(0, 170, 255),
    Flag     = "ESPColor",
    Callback = function(color)
        print("[Demo] ESP Color:", color)
    end,
})

visualsTab:AddColorPicker({
    Title    = "Rainbow Pick",
    Default  = true,                -- boolean = rainbow mode
    Flag     = "RainbowMode",
})

visualsTab:AddDivider({ Title = "Hotkeys" })

visualsTab:AddKeybind({
    Title    = "Toggle ESP",
    Default  = "F",
    Mode     = "Toggle",
    Flag     = "ESPKey",
    Callback = function(state)
        print("[Demo] ESP:", state)
    end,
})

visualsTab:AddKeybind({
    Title    = "Panic Key",
    Default  = "Delete",
    Mode     = "Press",             -- sekali tekan
    Flag     = "PanicKey",
    Callback = function(key)
        print("[Demo] Panic key pressed:", key)
    end,
})

visualsTab:AddKeybind({
    Title    = "Sprint",
    Default  = "LeftShift",
    Mode     = "Hold",              -- tahan = true, lepas = false
    Flag     = "SprintKey",
    Callback = function(held)
        print("[Demo] Sprint:", held)
    end,
})

-- ============================================================
-- 6. TAB — LAYOUT (group, columns, grid)
-- ============================================================
local layoutTab = window:AddTab({ Title = "Layout", Icon = "lucide:layout-grid" })

layoutTab:AddGroup({
    Title       = "Grouped Settings",
    Collapsible = true,
    Open        = true,
}):AddToggle({ Title = "Group Toggle 1", Default = false })
  :AddToggle({ Title = "Group Toggle 2", Default = true })

layoutTab:AddDivider({ Title = "Columns" })

local col1, col2 = layoutTab:AddColumns({ Count = 2 })
col1:AddButton({ Title = "Left 1", Callback = function() print("L1") end })
col1:AddButton({ Title = "Left 2", Callback = function() print("L2") end })
col2:AddButton({ Title = "Right 1", Callback = function() print("R1") end })
col2:AddButton({ Title = "Right 2", Callback = function() print("R2") end })

layoutTab:AddDivider({ Title = "Grid" })

layoutTab:AddGrid({
    CellSize    = UDim2.new(0, 100, 0, 30),
    CellPadding = UDim2.new(0, 6, 0, 6),
}):AddButton({ Title = "G1", Callback = function() print("G1") end })
  :AddButton({ Title = "G2", Callback = function() print("G2") end })
  :AddButton({ Title = "G3", Callback = function() print("G3") end })
  :AddButton({ Title = "G4", Callback = function() print("G4") end })

-- ============================================================
-- 7. TAB — NOTIFICATIONS (toast, popup, notif)
-- ============================================================
local notifTab = window:AddTab({ Title = "Notif", Icon = "lucide:bell" })

notifTab:AddButton({
    Title = "Show Notification (Info)",
    Callback = function()
        TurtleUI:Notification({
            Title   = "Info",
            Content = "Ini notifikasi info.",
            Type    = "Info",
            Time    = 3,
        })
    end,
})

notifTab:AddButton({
    Title = "Show Notification (Success)",
    Callback = function()
        TurtleUI:Notification({
            Title   = "Berhasil!",
            Content = "Operasi sukses.",
            Type    = "Success",
            Time    = 3,
            Icon    = "lucide:check-circle",
        })
    end,
})

notifTab:AddButton({
    Title = "Show Notification (Error, infinite)",
    Callback = function()
        TurtleUI:Notification({
            Title   = "Error",
            Content = "Klik X untuk dismiss.",
            Type    = "Error",
            Time    = "inf",
            Icon    = "lucide:x-circle",
        })
    end,
})

notifTab:AddButton({
    Title = "Show Toast",
    Callback = function()
        TurtleUI:Toast({
            Title = "Saved!",
            Icon  = "lucide:save",
            Type  = "Success",
            Time  = 2,
        })
    end,
})

notifTab:AddButton({
    Title = "Show Popup (YesNo)",
    Callback = function()
        TurtleUI:Popup({
            Title      = "Konfirmasi",
            Content    = "Apakah kamu yakin ingin melanjutkan?",
            Mode       = "YesNo",
            AcceptText = "Ya",
            CancelText = "Tidak",
            OnAccept   = function()
                TurtleUI:Notification({ Title = "OK", Content = "Diterima", Type = "Success" })
            end,
            OnCancel   = function()
                TurtleUI:Notification({ Title = "Batal", Content = "Dibatalkan", Type = "Warning" })
            end,
        })
    end,
})

-- ============================================================
-- 8. TAB — CONFIG (save/load/theme)
-- ============================================================
local cfgTab = window:AddTab({ Title = "Config", Icon = "lucide:settings" })

cfgTab:AddButton({
    Title = "Save Config",
    Callback = function()
        local ok = TurtleUI:SaveConfig("TurtleDemo", "demo_config")
        TurtleUI:Toast({
            Title = ok and "Config saved!" or "Save failed",
            Type  = ok and "Success" or "Error",
        })
    end,
})

cfgTab:AddButton({
    Title = "Load Config",
    Callback = function()
        local ok = TurtleUI:LoadConfig("TurtleDemo", "demo_config")
        TurtleUI:Toast({
            Title = ok and "Config loaded!" or "Load failed",
            Type  = ok and "Success" or "Error",
        })
    end,
})

cfgTab:AddDivider({ Title = "Theme" })

cfgTab:AddDropdown({
    Title    = "Select Theme",
    Items    = { "Default", "Sunset" },
    Default  = "Default",
    Callback = function(themeName)
        TurtleUI:SetTheme(themeName)
        TurtleUI:Toast({ Title = "Theme: " .. themeName, Type = "Info" })
    end,
})

cfgTab:AddButton({
    Title = "Print All Flags",
    Callback = function()
        print("=== Current Flags ===")
        for k, v in pairs(TurtleUI.Flags) do
            print(("  %s = %s"):format(k, tostring(v)))
        end
    end,
})

-- ============================================================
-- 9. SECOND WINDOW — Multi-window demo
-- ============================================================
local window2 = TurtleUI:CreateWindow({
    Title      = "Second Window",
    SubTitle   = "Multi-window test",
    Size       = UDim2.new(0, 340, 0, 260),
    Position   = UDim2.new(0, 600, 0, 80),
    TabPosition = "Left",
    Theme      = "Sunset",
    IsDebugMode = false,
})

local w2tab = window2:AddTab({ Title = "Tools", Icon = "lucide:wrench" })
w2tab:AddLabel({ Title = "Window ini pakai theme Sunset." })
w2tab:AddSlider({ Title = "Volume", Min = 0, Max = 100, Default = 50, Flag = "Volume" })
w2tab:AddToggle({ Title = "Mute", Default = false, Flag = "Mute" })

window2:AddTabLabel({ Title = "Side Label" })
window2:AddTabDivider({ Title = "Divider" })

-- ============================================================
-- 10. BOOT NOTIFICATION
-- ============================================================
TurtleUI:Notification({
    Title   = "TurtleUI Ready",
    Content = "Semua fitur demo dimuat. Cek setiap tab!",
    Type    = "Success",
    Time    = 5,
    Icon    = "lucide:turtle",
})

print("[Demo] TurtleUI loaded. Try tabs: Main, Visuals, Layout, Notif, Config.")
print("[Demo] Second window juga sudah dibuka (theme Sunset).")