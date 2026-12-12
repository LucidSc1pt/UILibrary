# 🐢 TurtleUI

UI Library modular untuk Roblox dengan dukungan multi-window, multi-theme, key system, config saving, dan loadstring-ready.



- **Modular source** — 32 file di `src/`, di-bundle oleh `build.lua` jadi satu file.
- **Loadstring-ready** — `dist/TurtleUI.lua` bisa langsung di-`loadstring`.
- **Multi-window** — buat banyak window dengan tema berbeda dalam satu script.
- **Extensible** — `:AddTheme`, `:AddTab`, dan element builder bisa dipanggil dari mana saja.
- **CI/CD** — GitHub Actions auto-build `dist/` tiap push ke `src/`.

## Daftar Isi

- [Installation](#-installation)
- [Quick Start](#-quick-start)
- [Window Configuration](#-window-configuration)
- [Tabs](#-tabs)
- [Elements](#-elements)
- [Notifications](#-notifications)
- [Config Saving](#-config-saving)
- [Theming](#-theming)
- [Multi-Window](#-multi-window)
- [Public API](#-public-api)
- [Icon Packs](#️-icon-packs)
- [Project Structure](#-project-structure)
- [Development](#-development)

---

## 📦 Installation

### Executor (loadstring)

```lua
local TurtleUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/LucidSc1pt/UILibrary/main/TurtleUI/dist/TurtleUI.lua"
))()
```

### Studio (Rojo)

1. Sync `TurtleUI/dist/TurtleUI.lua` sebagai ModuleScript bernama `TurtleUIBundle` di `ReplicatedStorage`.
2. Di LocalScript:

```lua
local TurtleUI = require(game:GetService("ReplicatedStorage").TurtleUIBundle)
```

### Develop (edit source)

```bash
git clone https://github.com/LucidSc1pt/UILibrary
cd UILibrary/TurtleUI
lua build.lua             # rebuild dist/TurtleUI.lua
```

---

## 🚀 Quick Start

```lua
local window = TurtleUI:CreateWindow({
    Title    = "My Script",
    SubTitle = "v1.0.0",
    Size     = UDim2.new(0, 450, 0, 350),
    Position = UDim2.new(0, 50, 0, 80),
})

local tab = window:AddTab({ Title = "Main", Icon = "lucide:home" })

tab:AddButton({
    Title = "Click Me",
    Callback = function()
        TurtleUI:Notification({ Title = "Hello!", Type = "Info" })
    end,
})

tab:AddToggle({
    Title = "Auto Farm",
    Default = false,
    Flag = "AutoFarm",
    Callback = function(state) print("AutoFarm:", state) end,
})
```

---

## 🪟 Window Configuration

```lua
TurtleUI:CreateWindow({
    Title                = "My Script",           -- judul header
    SubTitle             = "v1.0.0",              -- sub judul (bisa dikosongkan)
    Size                 = UDim2.new(0, 450, 0, 350),
    Position             = UDim2.new(0, 50, 0, 80),
    HeaderIcon           = "lucide:turtle",       -- string icon atau rbxassetid

    TabPosition          = "Top",                 -- "Top" | "Bottom" | "Left" | "Right"
    ContentFillDirection = "Vertical",            -- "Vertical" | "Horizontal"

    Theme                = "Default",             -- string nama theme
    IsDebugMode          = true,                  -- tampilkan warning internal

    Keybind              = "LeftControl",         -- toggle visibility UI (butuh Size.X >= 380)
    MobileUI             = false,
    MobileUIText         = "Show UI",

    -- Key system (opsional)
    KeySystem            = false,
    KeySettings = {
        Title    = "Enter Key",
        Subtitle = "Masukkan key untuk akses",
        Service  = "luarmor",                     -- "luarmor" | "pandadevelopment" | "platoboost"
        ScriptId = "...",                         -- atau ServiceId
        URL      = "https://...",                 -- URL tombol "Get Key"
        FileName = "SavedKey.txt",
        SaveKey  = true,
        Keys     = { "abc123" },                  -- atau local keys (fallback)
        ApiUrl   = "https://.../{key}?hwid={hwid}", -- atau custom API endpoint
        CustomValidator = function(key) return key == "secret" end, -- atau custom
    },

    -- Config saving (opsional)
    ConfigurationSaving = {
        Enabled        = true,
        FolderName     = "MyScript",
        FileName       = "config",
        AutoLoadConfig = false,
        AutoSave       = false,
    },
})
```

> **Mengembalikan:** window object, atau `nil` jika key system ditolak.

---

## 📑 Tabs

### Membuat Tab

```lua
local tab = window:AddTab({
    Title = "Main",              -- wajib
    Icon  = "lucide:home",       -- opsional
})
```

### Tab-Specific Helpers

| Method | Keterangan |
| --- | --- |
| `window:AddBadge({ Title, Color, TitleColor, Icon })` | Badge di header |
| `window:AddTabDivider({ Title, Size, Color, TextColor, XAlignment })` | Divider di sidebar (hanya `TabPosition = Left/Right`) |
| `window:AddTabLabel({ Title, Color, ColorTime, XAlignment })` | Label di sidebar (hanya `Left/Right`) |

---

## 🧩 Elements

Semua element dipanggil dari tab atau group / columns / grid object.

### `:AddButton(config)`

```lua
:AddButton({ 
	Title = "Click Me",
	Callback = function()
		print("Clicked!")
	end
})
```

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Button"` |
| Callback | function | - |
| Locked | boolean | `false` |
| LockText | string | `"🔒 Premium"` |

### `:AddToggle(config)`

```lua
:AddToggle({
	Title = "Auto Farm", 
	Default = false,
	Delay = 1,
	Loop = false,
	Flag = "AutoFarm",
	Callback = function(val)
		print("Auto Farm: "..tostring(val))
	end
})
```

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Toggle"` |
| Default | boolean | `false` |
| Flag | string | Title |
| Callback | function(state) | - |
| Delay | number | `0` |
| Loop | boolean | `false` (auto-fire tiap Delay detik) |

**Methods:** `:SetValue(state)`, `:SetTitle(title)`

### `:AddSlider(config)`

```lua
:AddSlider({
	Title = "Walkspeed",
	Min = 1,
	Max = 100,
	Increment = 1,
	Default = 10, 
	Flag = "ws",
	Callback = function(val)
		print("Ws set to: "..tostring(val))
	end
})
```

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Slider"` |
| Min | number | `1` |
| Max | number | `100` |
| Increment | number | `1` |
| Default | number | `Max / 2` |
| Flag | string | Title |
| Callback | function(value) | - |

**Methods:** `:SetValue(value)`, `:SetTitle(title)`

### `:AddDropdown(config)`

```lua
:AddDropdown({
	Title = "Fruit", 
	Items = {"Apple", "Orange", "Lemon"},
	MultiSelect = false,
	Floating = true,
	Default = "Apple", 
	Flag = "myFruit",
	Callback = function(val)
		print("I love: "..tostring(val))
	end
})
```

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Dropdown"` |
| Items | table<string> | `{}` |
| MultiSelect | boolean | `false` |
| Floating | boolean | `false` (drag-able dropdown) |
| Default | string / table | `nil` / `{}` |
| Flag | string | Title |
| Callback | function(value) | - |

**Methods:** `:SetValue(value)`, `:SetTitle(title)`, `:Refresh(items)`, `:Open()`, `:Close()`

### `:AddTextBox(config)`

```lua
:AddTextBox({
	Title = "Write", 
	Default = "writing some text...",
	TextDisappear = false,
	Flag = "wr",
	Callback = function(val)
		print("You are writing: "..tostring(val))
	end
})
```

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"TextBox"` |
| Default | string | `""` |
| TextDisappear | boolean | `false` (clear saat focus) |
| Flag | string | Title |
| Callback | function(text) | - |

**Methods:** `:SetValue(text)`, `:SetTitle(title)`

### `:AddColorPicker(config)`

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Color Picker"` |
| Default | Color3 / boolean | `Color3.fromRGB(255, 0, 0)` |
| Floating | boolean | `false` |
| Flag | string | Title |
| Callback | function(color) | - |

> `Default = true` akan mengaktifkan rainbow mode sejak awal.

**Methods:** `:SetValue(color, skipRainbowStop)`, `:SetTitle(title)`, `:Open()`, `:Close()`

### `:AddKeybind(config)`

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Keybind"` |
| Default | string (KeyCode name) | `"F"` |
| Mode | string | `"Toggle"` — `"Toggle"` / `"Press"` / `"Hold"` |
| Modifier | string | `nil` — `"LeftShift"`, `"LeftControl"`, dll |
| Flag | string | Title |
| Callback | function(state) | - |
| OnChanged | function(key, modifier) | - (dipanggil saat user reassign key) |

**Behavior per mode:**

- **Toggle:** `state = boolean`, toggle tiap press.
- **Press:** `state = key string`, tiap press.
- **Hold:** `state = boolean`, `true` saat press, `false` saat release.

**Interaction:**

- Klik tombol keybind → `"Press key..."` → tahan modifier + tekan key.
- Escape (tanpa modifier) → cancel capture.
- Flag otomatis di-save sebagai key string (integrasi dengan `:SaveConfig`).

**Methods:** `:SetValue(key, modifier)`, `:GetValue()`, `:SetTitle(title)`

### `:AddLabel(config)`

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Label"` |
| XAlignment | string | `"Left"` |
| Color | Color3 / `"Rainbow"` | white |
| ColorTime | number | `0.01` (delay rainbow tick) |

**Methods:** `:SetTitle(title)`

### `:AddDivider(config)`

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `""` (boleh kosong) |
| Size | UDim2 | `UDim2.new(1, 0, 0, 1)` |
| Color | Color3 | theme `ElementDivider` |
| TextColor | Color3 | theme `ElementDividerText` |
| XAlignment | string | `"Left"` |

### `:AddGroup(config)`

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Group Box"` |
| Collapsible | boolean | `false` |
| Open | boolean | `true` |
| Icon | string | `""` |

**Mengembalikan:** group object dengan method `:Add*` yang sama.

```lua
window:AddTab({ Title = "Main" })
    :AddGroup({ Title = "Settings", Collapsible = true })
    :AddToggle({ Title = "Foo" })
    :AddSlider({ Title = "Bar", Default = 5 })
```

### `:AddColumns(config)`

| Field | Tipe | Default |
| --- | --- | --- |
| Count | number | `2` |

**Mengembalikan:** `table.unpack` dari Count column object.

```lua
local col1, col2 = tab:AddColumns({ Count = 2 })
col1:AddButton({ Title = "Left" })
col2:AddButton({ Title = "Right" })
```

### `:AddGrid(config)`

| Field | Tipe | Default |
| --- | --- | --- |
| CellSize | UDim2 | `UDim2.new(0, 80, 0, 80)` |
| CellPadding | UDim2 | `UDim2.new(0, 6, 0, 6)` |

**Mengembalikan:** grid object dengan `:Add*` method.

---

## 🔔 Notifications

### `TurtleUI:Notification(config)`

```lua
TurtleUI:Notification({ Title = "Hello!", Type = "Info" })
```

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Notification"` |
| Content | string | `"Hello World"` |
| Type | string | `"Info"` — `"Info"` / `"Success"` / `"Warning"` / `"Error"` |
| Time | number / `"inf"` | `5` |
| Icon | string / number | `4384403532` |
| Theme | string | `nil` (ikut SelectedTheme) |

### `TurtleUI:Toast(config)`

Sama seperti Notification tapi muncul di atas-tengah dan auto-dismiss lebih cepat.

### `TurtleUI:Popup(config)`

| Field | Tipe | Default |
| --- | --- | --- |
| Title | string | `"Confirmation"` |
| Content | string | `"Are you sure?"` |
| Mode | string | `"Alert"` — `"Alert"` / `"YesNo"` |
| AcceptText | string | `"OK"` / `"Yes"` |
| CancelText | string | `"No"` |
| OnAccept | function | - |
| OnCancel | function | - |

---

## 💾 Config Saving

```lua
-- Simpan flags
TurtleUI:SaveConfig("MyScript", "config")

-- Load flags (SetValue otomatis dipanggil pada element yang punya Flag)
TurtleUI:LoadConfig("MyScript", "config")
```

**Path:** `<workspace>/TurtleLib/MyScript/Configs/config.json`

**Auto-mode via `ConfigurationSaving`:**

```lua
ConfigurationSaving = {
    Enabled        = true,
    FolderName     = "MyScript",
    FileName       = "config",
    AutoLoadConfig = true,   -- load saat CreateWindow
    AutoSave       = true,   -- save saat player leave
}
```

---

## 🎨 Theming

### Built-in Theme

`"Default"` — tema bawaan.

### Tambah Theme

```lua
TurtleUI:AddTheme("Dark", {
    WindowBackground = Color3.fromRGB(30, 30, 35),
    Header           = Color3.fromRGB(50, 50, 60),
    NormalText       = Color3.fromRGB(245, 246, 250),
    -- ... lihat src/ui/core/themes.lua untuk daftar lengkap
})
```

### Ganti Theme

```lua
TurtleUI:SetTheme("Dark")     -- semua ThemeObjects ikut berubah
```

### Per-window Theme

```lua
local w = TurtleUI:CreateWindow({
    Title = "Second Window",
    Theme = "Sunset",         -- override SelectedTheme untuk window ini
})
```

---

## 🪟 Multi-Window

```lua
local w1 = TurtleUI:CreateWindow({ Title = "Main",  Position = UDim2.new(0, 50,  0, 80) })
local w2 = TurtleUI:CreateWindow({ Title = "Tools", Position = UDim2.new(0, 600, 0, 80), Theme = "Sunset" })
```

Setiap window punya:

- Z-index terpisah (auto-scale).
- SelectedTheme lokal via Theme field.
- OpenWindows entry terpisah untuk auto-save.
- Keybind independen (jika `Size.X >= 380`).

---

## 🔌 Public API

| Field | Keterangan |
| --- | --- |
| `TurtleUI.Flags` | table semua flag aktif |
| `TurtleUI.Elements` | table semua element by flag |
| `TurtleUI.OpenWindows` | array window aktif |
| `TurtleUI.Themes` | table semua theme |
| `TurtleUI.SelectedTheme` | nama theme aktif |
| `TurtleUI.IsDebug` | boolean debug warning |
| `TurtleUI.GlobalAutoSave` | boolean auto-save on destroy |
| `TurtleUI.Services` | shortcut `game:GetService` cache |
| `TurtleUI.Utility` | Lerp, randomNameString |
| `TurtleUI.IconPacks` | table icon packs (lucide, solar, dll) |
| `TurtleUI.Auth` | getHWID, verify, saveKey, getSavedKey |
| `TurtleUI:Destroy()` | cleanup semua (disconnect, save config jika autosave) |

---

## 🖼️ Icon Packs

6 pack pre-loaded (di-cache di `<workspace>/TurtleLib/Cache/`):

| Pack | Prefix | Source |
| --- | --- | --- |
| lucide | `lucide:<name>` | SiriusSoftwareLtd/Rayfield |
| solar | `solar:<name>` | Footagesus/Icons |
| craft | `craft:<name>` | Footagesus/Icons |
| geist | `geist:<name>` | Footagesus/Icons |
| sfsymbols | `sfsymbols:<name>` | Footagesus/Icons |
| gravity | `gravity:<name>` | Footagesus/Icons |

Fallback (tanpa prefix): default ke `lucide:<name>`.

**Format lain yang didukung:**

- `rbxassetid://123456` (string)
- `123456` (number)
- `{ Image = 123, ImageRectSize = Vector2, ImageRectOffset = Vector2 }`

---

## 🐢 Project Structure

```
TurtleUI/
├── src/                          # ← edit di sini
│   ├── init.lua                  # entry point
│   ├── auth/
│   │   ├── validators.lua        # luarmor / pandadevelopment / platoboost
│   │   ├── key-manager.lua       # isKeyValid / saveKey / getSavedKey
│   │   └── key-window.lua        # UI key input
│   ├── saving/
│   │   └── saving-manager.lua    # SaveConfig / LoadConfig
│   └── ui/
│       ├── window.lua            # CreateWindow
│       ├── inject.lua            # AddButton / AddToggle / dst. facade
│       ├── elements/
│       │   ├── button.lua        # ... 15 element builder
│       │   ├── toggle.lua
│       │   ├── slider.lua
│       │   ├── dropdown.lua
│       │   ├── textbox.lua
│       │   ├── colorpicker.lua
│       │   ├── keybind.lua       # Toggle/Press/Hold + modifier
│       │   ├── label.lua
│       │   ├── divider.lua
│       │   ├── group.lua
│       │   ├── columns.lua
│       │   ├── grid.lua
│       │   ├── notification.lua
│       │   ├── toast.lua
│       │   └── popup.lua
│       └── core/
│           ├── services.lua      # game services
│           ├── config.lua        # constants
│           ├── themes.lua        # theme data
│           ├── theme-methods.lua # AddTheme / SetTheme
│           ├── utility.lua       # Lerp, randomNameString
│           ├── instance.lua      # Create helper
│           ├── filesystem.lua    # folder / cache helpers
│           ├── protect-gui.lua   # CoreGui hijack
│           ├── library.lua       # central state (Flags, Elements, ...)
│           ├── connection.lua    # SafeConnect / GiveSignal
│           ├── icons.lua         # icon pack loader
│           ├── icon-parser.lua   # icon resolution
│           ├── drag.lua          # MakeDraggable
│           ├── callback.lua      # execCallback with pcall
│           ├── lock.lua          # attachLockSystem
│           ├── flags.lua         # registerFlag
│           ├── keybind.lua       # uiKeybind (visibility toggle)
│           ├── destroy.lua       # library:Destroy
│           └── screen-gui.lua    # root ScreenGui
├── examples/
│   └── demo.client.lua           # ← full demo
├── dist/
│   └── TurtleUI.lua              # ← generated by build.lua (auto-commit)
├── build.lua                     # bundler (Lua 5.x)
├── README.md
└── .github/workflows/
    └── build-turtleui.yml
```

---

## 🔧 Development

```bash
cd TurtleUI
lua build.lua             # output: dist/TurtleUI.lua
```

### Build System

- Monorepo-safe (arg[0]-relative paths — bisa dipanggil dari mana saja).
- Setiap file `src/*.lua` = `return function(Ctx, require) ... end`.
- Bundler wrap semua file jadi `__factories["name"] = function() ... end`, di-require lazy via cache.

### Nambah Element Baru

1. Buat `src/ui/elements/nama.lua` — `return function(Ctx) function Ctx.Elements.nama(option, parent) ... end end`.
2. `require("ui.elements.nama")(Ctx)` di `init.lua`.
3. Tambah `targetContainer:AddNama(config)` di `src/ui/inject.lua`.
4. Rebuild.
