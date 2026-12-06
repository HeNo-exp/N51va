# Headers, KPI Stat & Buttons

Both `Section` and `Card` expose all element constructors below. Every element is indexed automatically for the top `Ctrl+F` search bar.

![KPI Stat Cards with MainIcon Watermarks & ButtonRow](../assets/showcase-bento.png)

---

## `Heading` & `Subheading`

```lua
local h = sec:Heading({
	Text = "Realtime Telemetry",
	Size = 18,
	Color = Color3.fromRGB(244, 244, 245), -- Omit to bind Theme.TextPrimary
	Align = "Left", -- "Left" | "Center" | "Right"
})

local sub = sec:Subheading({
	Text = "Updated every frame",
	Size = 11,
	Color = Color3.fromRGB(154, 154, 166), -- Omit to bind Theme.TextMuted
	Align = "Left",
})

h:SetText("Live Metrics")
h:SetSize(20)
h:SetColor(Color3.fromRGB(0, 122, 255))
sub:SetText("Connected")
```

---

## `Stat` (KPI Card Content)

Renders a compact metric title, large bold value, and optional delta footer—designed to pair with a right-aligned `MainIcon` watermark.

```lua
local stat = kpiSec:Stat({
	Title = "Eligible Targets",
	Value = "9",
	ValueSize = 26,
	ValueColor = Color3.fromRGB(244, 244, 245), -- Omit to bind Theme.TextPrimary
	Delta = "64% lockable",
	DeltaColor = Color3.fromRGB(52, 199, 89),
})

-- Update value, delta text, and optional delta color
stat:SetValue("12", "75% lockable", Color3.fromRGB(0, 122, 255))
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Metric"` | Upper metric label |
| `Value` | `string \| number` | `"0"` | Bold numeric/KPI value |
| `ValueSize` | `number` | `26` | Value font size in px |
| `ValueColor` | `Color3` | `Theme.TextPrimary` | Custom value color |
| `Delta` | `string` | `nil` | Secondary delta/status text beneath `Value` |
| `DeltaColor` | `Color3` | `rgb(52, 199, 89)` | Delta label color |

---

## `Button` & `ButtonRow`

Supports spring press scaling and three visual presets via `Style`: `"Primary"` (filled with `Theme.Accent`), `"Secondary"` *(default)*, and `"Danger"` (alias `"Destructive"`).

### Single `Button`

```lua
local btn = sec:Button({
	Title = "Apply Changes", -- Text alias also supported
	Style = "Primary",
	TextColor = nil,
	Callback = function()
		print("Clicked!")
	end,
})

btn:SetText("Saved!")
-- btn.Instance gives direct access to the TextButton
```

### Horizontal `ButtonRow`

Splits a list of button option tables evenly across one horizontal row with `6px` gaps:

```lua
sec:ButtonRow({
	{ Title = "Refresh",   Style = "Primary",   Callback = function() refresh() end },
	{ Title = "Swap Grid", Style = "Secondary", Callback = function() swap() end },
	{ Title = "Unload",    Style = "Danger",    Callback = function() Window:Destroy() end },
})
```
