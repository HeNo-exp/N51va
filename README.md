# N51va UI Library

Modern, single-file Roblox Luau UI library featuring a **12-Column Bento Grid**, giant **`MainIcon` card watermarks**, **interactive Bar/Donut/Line charts**, **coalescing notifications**, **`Ctrl+F` search**, and **live theming**.

![N51va Dashboard Showcase](./docs/en/assets/showcase-bento.png)

- **Documentation (English):** [docs/en/README.md](./docs/en/README.md)
- **문서 (한국어):** [docs/ko/README.md](./docs/ko/README.md)
- **Source:** [N51va.lua](./N51va.lua)
- **Showcase Script:** [Example.lua](./Example.lua)

---

## Quick Start

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()

local Window = N51va:Window({
	Title = "N51va",
	Subtitle = "Control Panel",
	Version = "v2.0.0",
	Logo = "hexagon",
	Size = UDim2.fromOffset(900, 680),
	ToggleKey = Enum.KeyCode.RightControl,
	Search = true,
	User = true,
	Theme = {
		Accent = Color3.fromRGB(0, 122, 255),
	},
})

local Overview = Window:TabSection("OVERVIEW", { NoSlide = true })
local Dashboard = Overview:Tab({
	Title = "Dashboard",
	Subtitle = "12-column Bento grid & live telemetry",
	Icon = "layout-dashboard",
	Badge = "LIVE",
	BadgeColor = Color3.fromRGB(34, 139, 76),
})

local Home = Dashboard:Route({
	Title = "Overview",
	Icon = "layout-grid",
	Grid = {
		Columns = 12,
		RowHeight = 29,
		Gap = 10,
		Layout = {
			kpi  = { x = 0, y = 0, w = 4, h = 3 },
			ctrl = { x = 4, y = 0, w = 8, h = 5 },
		},
	},
})

local Kpi = Home:Section({
	Id = "kpi",
	MainIcon = { Icon = "activity", Size = 82, Opacity = 0.16, Color = Color3.fromRGB(0, 122, 255), Position = "Right" },
})
Kpi:Stat({ Title = "Workspace Activity", Value = "128", Delta = "+12% vs baseline" })

local Controls = Home:Section({ Id = "ctrl", Title = "Quick Controls" })
Controls:Toggle({ Title = "Enable Feature", Icon = "zap", Default = true, Flag = "Enabled" })
Controls:Slider({ Title = "FOV", Icon = "circle-dot", Min = 10, Max = 500, Default = 150, Suffix = " px", Flag = "FOV" })
Controls:ButtonRow({
	{ Title = "Notify", Style = "Primary", Callback = function() Window:Notify({ Title = "Ready", Message = "N51va loaded!" }) end },
	{ Title = "Reset Accent", Style = "Secondary", Callback = function() Window:SetAccent(Color3.fromRGB(0, 122, 255)) end },
})
```

---

## Key Capabilities

- **Single-File Distribution**: Load [N51va.lua](./N51va.lua) directly; `lucide-roblox` v0.1.3 loads and caches automatically into `getgenv().__N51vaLucide`.
- **Three Layout Engines**: Explicit 12-Column Grid (`x`, `y`, `w`, `h` with animated `SetGridLayout`), proportional/pixel `Width` with `AlignRows`, and skyline Masonry (`AlignRows = false`).
- **Giant `MainIcon` Watermarks**: Place oversized Lucide icons inside `Section` and `Card` backgrounds (`Size`, `Opacity`/`Transparency`, `Color`, `Position`, `Offset`, `SetMainIcon`).
- **Complete Element Suite**: `Stat`, `Heading`, `Subheading`, `Card`, `Button`, `ButtonRow`, `Toggle`, `Slider` (draggable + click-to-type), `Stepper`, `Dropdown` (`ActionIcon`), `Picker`, `ColorPicker` (`HEX`/`RGB`), and `Keybind`.
- **Charts & Spam-Safe Notify**: Interactive hover tooltips + `:SetData()` on `BarChart`, `DonutChart`, and `LineChart`; `Stack`/`Overlap` toasts with `MaxDuplicates` burst coalescing.

## Repository Files

- [N51va.lua](./N51va.lua) — Single-file UI library source
- [Example.lua](./Example.lua) — Interactive all-in-one showcase script
- [gitbook-docs.yaml](./gitbook-docs.yaml) — Multi-language GitBook Site Sync config (`en` default + `ko`)
- [docs/en/](./docs/en/README.md) & [docs/ko/](./docs/ko/README.md) — Complete documentation in English and Korean
- [LICENSE](./LICENSE) — Apache-2.0 License
