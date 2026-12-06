# 12-Column Grid Layout

The **12-Column Grid** lets you position and size every `Section` card freely using `{ x, y, w, h }` grid coordinates, with live animated layout swapping via `SetGridLayout()`.

![Default 12-Column Bento Grid Layout](./assets/showcase-bento.png)

*Live swapped preset using `route:SetGridLayout(gridSwapped, true)`:*

![Swapped 12-Column Bento Grid Layout](./assets/grid-bento.png)

---

## Why 12 Columns?

Because `12` divides evenly by `2`, `3`, `4`, and `6`, you can combine **3-up KPI cards (`w = 4`)**, **50/50 cards (`w = 6`)**, and **asymmetric Bento splits (`7 + 5` or `4 + 8`)** on a single screen with pixel-aligned gutters.

---

## Usage: Layout Map vs. Inline Grid

### Option 1: `Route.Grid` Map + `Section.Id` (Recommended)

Defining layouts in named tables makes it effortless to switch presets at runtime with `SetGridLayout()`.

```lua
local gridDefault = {
	Columns = 12,   -- Total grid columns (default: 12)
	RowHeight = 29, -- Height of 1 row unit in px (default: 34)
	Gap = 10,       -- Spacing between cells in px (default: 10)
	Layout = {
		kpiTargets = { x = 0, y = 0, w = 4, h = 3 },
		kpiPlayers = { x = 4, y = 0, w = 4, h = 3 },
		kpiPerf    = { x = 8, y = 0, w = 4, h = 3 },
		telemetry  = { x = 0, y = 3, w = 7, h = 5 },
		targets    = { x = 7, y = 3, w = 5, h = 5 },
		switches   = { x = 0, y = 8, w = 4, h = 5 },
		fps        = { x = 4, y = 8, w = 8, h = 5 },
	},
}

local BentoRoute = Dashboard:Route({
	Title = "Telemetry Bento",
	Icon = "layout-grid",
	Grid = gridDefault,
})

local secTelemetry = BentoRoute:Section({ Id = "telemetry" })
local secTargets   = BentoRoute:Section({ Id = "targets" })
```

> **Shorthand:** You may also omit the nested `Layout` key (`Grid = { telemetry = { x = 0, y = 0, w = 7, h = 4 }, ... }`), or set `Columns`, `RowHeight`, `Gap` explicitly alongside `Layout = { ... }`.

### Option 2: Inline `Section.Grid`

```lua
local Route = Dashboard:Route({ Title = "Inline Grid", Grid = true })

local Left  = Route:Section({ Title = "Left",  Grid = { x = 0, y = 0, w = 7, h = 5 } })
local Right = Route:Section({ Title = "Right", Grid = { x = 7, y = 0, w = 5, h = 5 } })
```

---

## Coordinate Math & Ordering Rules

### 1. Pixel Formula

- `colW = (availableWidth - (Columns - 1) * Gap) / Columns`
- `px = x * (colW + Gap)`
- `pw = w * colW + (w - 1) * Gap`
- `py = y * (RowHeight + Gap)`
- `ph = h * RowHeight + (h - 1) * Gap`

With `RowHeight = 29` and `Gap = 10`:
- `h = 3` → `107px` (ideal for KPI `Stat` cards)
- `h = 5` → `185px` (ideal for charts or 3–4 compact controls)

### 2. Same-`y` Declaration Ordering

Sections are sorted by **`y` ascending**, and **when two cards share the same `y`, they are ordered strictly by declaration order** (`_declOrder`).
- If `x` is **provided**: places at `clamp(x, 0, Columns - w)`.
- If `x` is **omitted (`nil`)**: places sequentially after the previous card on row `y`.

```lua
-- Even with x omitted, cards on y=0 pack left-to-right in declaration order (cols 0, 4, 8)
local autoRow = {
	Columns = 12,
	RowHeight = 29,
	Gap = 10,
	Layout = {
		first  = { y = 0, w = 4, h = 3 },
		second = { y = 0, w = 4, h = 3 },
		third  = { y = 0, w = 4, h = 3 },
	},
}
```

### 3. Automatic Overflow Scrolling

If a card's inner content exceeds its computed height `ph`, N51va automatically enables an unobtrusive `2px` internal vertical scrollbar on that section only so content is never cut off.

---

## Live Layout Swapping (`SetGridLayout` & `SetGrid`)

```lua
local gridSwapped = {
	Columns = 12,
	RowHeight = 29,
	Gap = 10,
	Layout = {
		kpiPerf    = { x = 0, y = 0, w = 4, h = 3 },
		kpiTargets = { x = 4, y = 0, w = 4, h = 3 },
		kpiPlayers = { x = 8, y = 0, w = 4, h = 3 },
		targets    = { x = 0, y = 3, w = 5, h = 5 },
		telemetry  = { x = 5, y = 3, w = 7, h = 5 },
		fps        = { x = 0, y = 8, w = 8, h = 5 },
		switches   = { x = 8, y = 8, w = 4, h = 5 },
	},
}

local swapped = false
secFps:Button({
	Title = "Swap 12-Col Grid",
	Callback = function()
		swapped = not swapped
		BentoRoute:SetGridLayout(swapped and gridSwapped or gridDefault, true)
	end,
})

-- Or resize/move a single section dynamically:
secTelemetry:SetGrid({ x = 0, y = 3, w = 12, h = 6 }, true)
```

> **Note:** Grid layout activates on leaf routes (`#route._subRoutes == 0`). If a route has nested sub-routes (`route:Route()`), apply `Grid` to the child sub-routes instead.
