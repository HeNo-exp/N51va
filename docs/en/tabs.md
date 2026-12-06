# TabSections, Tabs & Badges

Use `TabSection` to group sidebar items under uppercase section labels, and `Tab` for each rounded navigation pill in the left sidebar.

![Sidebar TabSections, Active Pill & LIVE Badge](./assets/showcase-bento.png)

---

## Layout Property Inheritance

Container layout options cascade automatically from parent to child unless overridden locally:

- **`NoSlide` chain:** `TabSection.NoSlide` → `Tab.NoSlide` → `Route.NoSlide` → `Section.NoSlide`
- **`AlignRows` chain:** `Window.AlignRows` *(default `true`)* → `TabSection.AlignRows` → `Tab.AlignRows` → `Route.AlignRows`

---

## `Window:TabSection(titleOrOpts, extraOpts?)`

Creates a sidebar group header and inherits `NoSlide` / `AlignRows` defaults to its tabs.

```lua
-- Positional string + options
local Overview = Window:TabSection("OVERVIEW", {
	NoSlide = true,
	AlignRows = true,
})

-- Or single table form
local Combat = Window:TabSection({
	Title = "COMBAT",
	NoSlide = false,
	AlignRows = true,
})
```

### Options & Methods

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `""` | Header label rendered in uppercase |
| `NoSlide` | `boolean` | `false` | Disables inner section scrolling and auto-expands sections |
| `AlignRows` | `boolean` | `Window.AlignRows` | Matches card bottom heights across horizontal rows |

| Method | Description |
| :--- | :--- |
| `tabSec:Tab(tabOpts)` | Adds a `Tab` under this sidebar group |
| `tabSec:SetTitle(newTitle)` | Updates group label text (uppercased automatically) |
| `tabSec:SetNoSlide(enabled)` | Updates `NoSlide` across all child tabs & sections |
| `tabSec:SetAlignRows(enabled)` | Updates `AlignRows` across all child tabs & routes |

---

## `Tab` & Sidebar `Badge`

Every `Tab` renders a rounded (`8px`) active pill with a `3px` accent indicator bar, Lucide icon, title, and optional right-aligned **Badge** pill (`Badge` / `:SetBadge()`). The **first tab** added to a window is selected automatically.

```lua
local Dashboard = Overview:Tab({
	Title = "Dashboard",
	Subtitle = "Live server stats & controls",
	Icon = "layout-dashboard",
	Badge = "16",
	BadgeColor = Color3.fromRGB(34, 139, 76),
	NoSlide = true,
	AlignRows = true,
})
```

### Tab Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Tab"` | Sidebar button and content header title |
| `Subtitle` | `string` | `nil` | Subtitle displayed under the page title |
| `Icon` | `string` | `"circle-dot"` | Lucide icon name or asset URL |
| `Badge` | `string \| number` | `nil` | Optional right-aligned sidebar badge text |
| `BadgeColor` | `Color3` | `rgb(34, 139, 76)` | Background color of the badge pill |
| `NoSlide` | `boolean` | inherited | Overrides `NoSlide` for sections in this tab |
| `AlignRows` | `boolean` | inherited | Overrides `AlignRows` for routes in this tab |
| `Grid` | `table` | `nil` | Default 12-Column Grid spec inherited by routes/sections |

### Tab Methods

| Method | Description |
| :--- | :--- |
| `tab:Select(noAnim?)` | Activates this tab (`noAnim = true` skips entrance slide) |
| `tab:Route(routeOpts)` | Creates a top-bar `Route` inside this tab |
| `tab:Navigate(routeOrTitle)` | Navigates to a top-level `Route` by reference or `Title` |
| `tab:Section(secOpts)` | Shorthand to add a `Section` directly without creating explicit routes |
| `tab:SetBadge(text, color?)` | Live-updates badge text/color (pass `nil` or `""` to hide) |
| `tab:SetNoSlide(enabled)` | Updates `NoSlide` on all routes inside this tab |
| `tab:SetAlignRows(enabled)` | Updates `AlignRows` on all routes inside this tab |

### Live Badge Example

```lua
Players.PlayerAdded:Connect(function()
	Dashboard:SetBadge(tostring(#Players:GetPlayers()), Color3.fromRGB(34, 139, 76))
end)

-- Alert state, then hide
Dashboard:SetBadge("HOT", Color3.fromRGB(235, 87, 87))
task.delay(3, function()
	Dashboard:SetBadge("")
end)
```
