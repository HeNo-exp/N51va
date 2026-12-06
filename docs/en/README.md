# Getting Started

**N51va** is a modern, single-file Roblox Luau UI library built for high-density script hubs and clean dashboards. It ships with a **12-Column Bento Grid**, giant **`MainIcon` background watermarks**, **interactive Bar/Donut/Line charts**, **burst-coalescing notifications**, **`Ctrl+F` instant search**, and **live theme switching** inside one standalone file.

> **Language:** You are viewing the **English** documentation. Use the top site switcher to switch to **한국어**.

![N51va 12-Column Orbit Bento Showcase](./assets/showcase-bento.png)

---

## Booting the Library

Load N51va directly from GitHub inside your executor script:

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()
```

> **Tip (Bypassing GitHub Raw CDN Cache):** GitHub caches `main` raw URLs for a few minutes after a commit. During active development, replace `main` with a commit hash (for example `.../N51va/00000ce/N51va.lua`) to pull the exact commit immediately.

### Recommended Loader Boilerplate (Local First + Cleanup)

If you reload your script frequently during development, destroy any existing window instance first and prefer local workspace copies when `readfile` is available:

```lua
if getgenv and getgenv().__N51vaWindow then
	pcall(function()
		getgenv().__N51vaWindow:Destroy()
	end)
end

local function loadN51va()
	if getgenv and getgenv().N51va then
		return getgenv().N51va
	end
	if readfile then
		for _, path in ipairs({ "N51va.lua", "N51va Lib/N51va.lua" }) do
			local ok, src = pcall(readfile, path)
			if ok and type(src) == "string" and #src > 0 then
				return loadstring(src)()
			end
		end
	end
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()
end

local N51va = assert(loadN51va(), "Failed to load N51va library")
```

---

## UI Hierarchy Overview

N51va organizes every screen into a predictable 5-level hierarchy:

```
Window
 └─ TabSection          -- Sidebar uppercase group header (e.g. "OVERVIEW", "COMBAT")
     └─ Tab             -- Sidebar pill button + optional right-side Badge counter
         └─ Route       -- Top underlined tab page (supports nested route:Route() & Grid)
             └─ Section -- Content card (Grid coordinates or Width/Height + MainIcon)
                 ├─ Card -- Nested sub-group container (+ MainIcon)
                 └─ Elements / Stat / Charts / Headings
```

> **Shorthand helpers:** For simple scripts, you can skip levels cleanly:
> - `Window:Tab(opts)` creates a sidebar tab without an explicit `TabSection`.
> - `Tab:Section(opts)` places sections directly inside the tab without a top route bar.

---

## Complete Quick Start Example

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()

local Window = N51va:Window({
	Title = "Precision Hub",
	Subtitle = "Control Center",
	Version = "v2.0.0",
	Logo = "crosshair",
	Size = UDim2.fromOffset(900, 680),
	ToggleKey = Enum.KeyCode.RightControl,
	Search = true,
	User = true,
	Theme = {
		Accent = Color3.fromRGB(0, 122, 255),
	},
})

if getgenv then
	getgenv().__N51vaWindow = Window
end

local Overview = Window:TabSection("OVERVIEW", { NoSlide = true })
local Dash = Overview:Tab({
	Title = "Dashboard",
	Subtitle = "12-column Bento grid workspace",
	Icon = "layout-dashboard",
	Badge = "LIVE",
	BadgeColor = Color3.fromRGB(34, 139, 76),
})

local Bento = Dash:Route({
	Title = "Telemetry",
	Icon = "layout-grid",
	Grid = {
		Columns = 12,
		RowHeight = 29,
		Gap = 10,
		Layout = {
			kpi  = { x = 0, y = 0, w = 4, h = 3 },
			main = { x = 4, y = 0, w = 8, h = 5 },
		},
	},
})

local KpiSec = Bento:Section({
	Id = "kpi",
	MainIcon = { Icon = "activity", Size = 82, Opacity = 0.16, Color = Color3.fromRGB(0, 122, 255), Position = "Right" },
})
KpiSec:Stat({ Title = "Workspace Activity", Value = "128", Delta = "+12% vs baseline" })

local MainSec = Bento:Section({ Id = "main", Title = "Quick Switches" })
MainSec:Toggle({
	Title = "Master Pipeline",
	Icon = "zap",
	Default = true,
	Flag = "MasterEnabled",
	Callback = function(state)
		Window:Notify({ Title = "Pipeline", Message = state and "Enabled" or "Disabled", Icon = "zap" })
	end,
})
MainSec:Slider({
	Title = "Aim FOV",
	Icon = "circle-dot",
	Min = 10,
	Max = 500,
	Default = 150,
	Suffix = " px",
	Flag = "AimFOV",
})
```

For a runnable showcase covering every widget, chart, and route pattern, see `Example.lua` in the repository.
