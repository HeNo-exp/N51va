# Charts (`BarChart`, `DonutChart`, `LineChart`)

All three charts consume the same normalized `Data` format, show exact values & percentage tooltips on hover, and support live animated updates via `:SetData(newData)`.

![BarChart, DonutChart & LineChart Showcase](./assets/showcase-bento.png)

---

## Data Format

### Object Array (Recommended)

```lua
local data = {
	{ Label = "Inmates", Value = 10, Color = Color3.fromRGB(255, 149, 0) },
	{ Label = "Guards",  Value = 6,  Color = Color3.fromRGB(0, 122, 255) },
	{ Label = "Crims",   Value = 3,  Color = Color3.fromRGB(255, 59, 48) },
	{ Label = "Neutral", Value = 1,  Color = Color3.fromRGB(142, 142, 147) },
}
```

### Numeric Array + `Labels`

```lua
sec:LineChart({
	Title = "FPS History",
	Labels = { "T-5", "T-4", "T-3", "T-2", "T-1", "Now" },
	Data = { 59, 60, 58, 60, 60, 60 },
})
```

---

## `BarChart`

Displays numeric labels above every bar and renders zero-value items as clean baseline hairlines.

```lua
local bar = sec:BarChart({
	Title = "Live Server Telemetry",
	Subtitle = "Players by team",
	Height = 130, -- Default: 170
	Data = data,
})

bar:SetData(updatedData)
```

---

## `DonutChart`

Displays the summed center total automatically and highlights slices when hovering either the ring segments or legend rows.

```lua
local donut = sec:DonutChart({
	Title = "Target Breakdown",
	Subtitle = "Hover ring or legend",
	Size = 104,     -- Diameter in px (default: 140)
	Thickness = 18, -- Ring stroke thickness in px (default: 24)
	Data = data,
})

donut:SetData(updatedData)
```

---

## `LineChart`

Uses a **0 baseline (`Min = 0`)** by default so steady FPS or telemetry metrics stay honest instead of exaggerating tiny jitter.

```lua
local line = sec:LineChart({
	Title = "Client Frame Pacing",
	Subtitle = "0-baseline telemetry",
	Height = 82,                        -- Default: 155
	Min = 0,                            -- Default: 0
	Max = 120,                          -- Default: maxValue * 1.25
	Color = Color3.fromRGB(0, 122, 255),
	Data = {
		{ Label = "T-5", Value = 59 },
		{ Label = "T-4", Value = 60 },
		{ Label = "T-3", Value = 58 },
		{ Label = "T-2", Value = 60 },
		{ Label = "T-1", Value = 60 },
		{ Label = "Now", Value = 60 },
	},
})

line:SetData(updatedData)
```
