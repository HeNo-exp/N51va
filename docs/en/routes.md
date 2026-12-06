# Routes & Nested Routing

When a tab grows large, split its features across top-bar **Routes** (`tab:Route()`). N51va also supports **nested sub-routes** inside any route (`route:Route()`), rendering a secondary pill bar automatically.

![Top Route Navigation Bar (Mod & Switcher, Cosmetics & Audio, Effects & Logs)](./assets/elements-gunmods.png)

---

## Top-Level `tab:Route(opts)`

Calling `tab:Route()` renders a top tab bar inside the page with icons, titles, and an animated accent underline indicator.

```lua
local CombatTab = CombatSection:Tab({
	Title = "Combat",
	Subtitle = "Targeting & validation checks",
	Icon = "crosshair",
})

local AimRoute = CombatTab:Route({
	Title = "Silent Aim",
	Icon = "target",
})

local ChecksRoute = CombatTab:Route({
	Title = "Validation",
	Icon = "shield",
})

-- Navigate programmatically by object or title
CombatTab:Navigate(ChecksRoute)
CombatTab:Navigate("Silent Aim")
```

> **Note:** Prefer choosing either `tab:Route()` OR direct `tab:Section()` within a single tab so pages stay cleanly structured.

### Route Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Route"` | Label shown in the route bar |
| `Icon` | `string` | `nil` | Optional 14px Lucide icon before title |
| `NoSlide` | `boolean` | inherited | Disables scrolling inside child sections |
| `AlignRows` | `boolean` | inherited | Equalizes card heights per row (`false` enables skyline masonry) |
| `Align` | `string` | `"Left"` | Horizontal alignment in non-Grid mode (`"Left" \| "Center" \| "Right"`) |
| `VerticalAlign` | `string` | `"Top"` | Vertical alignment in non-Grid mode (`"Top" \| "Center" \| "Bottom"`) |
| `Grid` | `table` | `Tab.Grid` | 12-Column Grid definition for this route |

---

## Nested Sub-Routes (`route:Route`)

Calling `route:Route()` inside an existing route automatically attaches a compact pill bar at the top of that route.

```lua
local NetworkTab = SystemSec:Tab({ Title = "Network", Icon = "globe" })
local RelayRoute = NetworkTab:Route({ Title = "Relays", Icon = "git-branch" })

local NodeAlpha = RelayRoute:Route({ Title = "Node Alpha" })
local NodeBeta  = RelayRoute:Route({ Title = "Node Beta" })

local sA = NodeAlpha:Section({ Title = "Alpha Config", Width = "60%" })
sA:Toggle({ Title = "Alpha Sync", Default = true })
sA:Button({
	Title = "Switch to Node Beta",
	Style = "Primary",
	Callback = function()
		RelayRoute:Navigate(NodeBeta)
	end,
})

local sB = NodeBeta:Section({ Title = "Beta Relay", Width = 1 })
sB:Slider({ Title = "Gain", Min = 0, Max = 100, Default = 72 })
sB:Button({
	Title = "Back to Alpha",
	Callback = function()
		RelayRoute:Navigate("Node Alpha")
	end,
})
```

---

## Route Methods

| Method | Description |
| :--- | :--- |
| `route:Section(secOpts)` | Creates a `Section` card inside this route |
| `route:Route(subOpts)` | Creates a nested sub-route under this route |
| `route:Navigate(target)` | Switches active sub-route (`Route` object or `Title` string) |
| `route:SetGridLayout(layoutMap, animate?)` | Replaces the 12-Column Grid layout at runtime (`animate` defaults to `true`) |
| `route:SetAlignRows(enabled)` | Switches between row alignment and skyline masonry |
| `route:SetAlign(hAlign, vAlign)` | Updates horizontal/vertical alignment in non-Grid mode |
| `route:SetNoSlide(enabled)` | Updates `NoSlide` across all child sections |
