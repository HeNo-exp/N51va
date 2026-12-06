# Sections, Cards & MainIcon

`Section` is the top-level card inside a route/tab, while `Card` nests grouped controls inside a `Section`. Both share all element methods and support **`MainIcon`** background watermarks.

![70% + 30% Section Layout with Nested Card + MainIcon Watermark](./assets/cards-masonry.png)

---

## `Section` Options & Proportional Sizing

When `Grid` is not enabled on the parent route, sections flow horizontally and wrap according to `Width`:

| `Width` Value | Behavior |
| :--- | :--- |
| `"70%"` | 70% of available width (clamped 10%–100%) |
| `0.5` | Scale `0.5` (`<= 1` treated as ratio; `1` = 100%) |
| `320` or `"320"` | Fixed `320px` width |
| `nil` (omitted) | Full `100%` width |

### `AlignRows` vs. Skyline Masonry

- **`AlignRows = true` *(default)***: Cards sitting on the same horizontal row automatically stretch to match the tallest card in that row.
- **`AlignRows = false`**: Cards pack tightly into available vertical gaps using **skyline masonry**.

### All `Section` Options & Methods

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `nil` | Optional header title (indexed by Search) |
| `Id` / `Name` / `Key` | `string` | `nil` | Key used by 12-Column `Grid.Layout` |
| `Grid` | `table` | `nil` | Inline `{ x, y, w, h }` grid specification |
| `MainIcon` | `string \| table` | `nil` | Background watermark icon spec |
| `Width` | `string \| number` | `"100%"` | Section width in non-Grid routes |
| `Height` | `number` | `nil` | Fixed height in pixels (scrollable unless `NoSlide = true`) |
| `NoSlide` | `boolean` | inherited | Expands to fit content without inner scrollbars |
| `Align` | `string` | `"Left"` | `"Left" \| "Center" \| "Right"` |
| `VerticalAlign` | `string` | `"Top"` | `"Top" \| "Center" \| "Bottom"` |

| Method | Description |
| :--- | :--- |
| `sec:SetMainIcon(iconOpts)` | Changes or removes (`nil`) the watermark icon at runtime |
| `sec:SetGrid(spec, animate?)` | Updates this section's `{ x, y, w, h }` grid coordinates |
| `sec:SetAlign(hAlign, vAlign)` | Updates content alignment |
| `sec:SetNoSlide(enabled)` | Toggles fixed-height scroll vs. auto-expansion |
| `sec.Frame` | Underlying Roblox `Frame` instance |

---

## Giant `MainIcon` Watermarks

Add oversized Lucide watermark icons behind card content (`ZIndex = 0`, clipped cleanly to `CornerRadius = 10` corners so they never cover text or controls).

### Quick String Syntax

```lua
local sec = route:Section({
	Title = "Quick Switches",
	MainIcon = "zap", -- 68px, Opacity 0.16, Position = "Right"
})
```

### Full Configuration Syntax

```lua
local kpi = route:Section({
	Id = "kpiTargets",
	MainIcon = {
		Icon = "crosshair",
		Size = 84,
		Opacity = 0.16,                       -- 0 (invisible) .. 1 (solid)
		Color = Color3.fromRGB(0, 122, 255),  -- Omit to follow Theme.TextMuted live
		Position = "Right",                   -- "Right" | "BottomRight" | "TopRight" | UDim2
		Offset = Vector2.new(-10, 0),
	},
})

-- Update live
kpi:SetMainIcon({
	Icon = "shield-check",
	Size = 86,
	Opacity = 0.20,
	Color = Color3.fromRGB(52, 199, 89),
	Position = "Right",
})

-- Remove
kpi:SetMainIcon(nil)
```

### `MainIcon` Options

| Field | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Icon` | `string` | `"activity"` | Lucide icon name or image URL |
| `Size` | `number` | `68` | Size in pixels (sizes `> 48` automatically load the 256px atlas) |
| `Opacity` | `number` | `0.16` | Visible opacity (`0..1`; maps to `ImageTransparency = 1 - Opacity`) |
| `Transparency` | `number` | `0.84` | Direct Roblox `ImageTransparency` override |
| `Color` | `Color3` | `Theme.TextMuted` | Tint color; automatically tracks theme updates when omitted |
| `Position` | `string \| UDim2` | `"Right"` | Preset (`"Right"`, `"BottomRight"`, `"TopRight"`) or custom `UDim2` |
| `Offset` | `Vector2` | `(-14, 0)` | Offset from anchor edge (`BottomRight` defaults Y `-8`, `TopRight` defaults `8`) |
| `AnchorPoint` | `Vector2` | `(0.5, 0.5)` | Anchor point used when `Position` is a custom `UDim2` |

---

## `Card` (Nested Sub-Containers)

Use `Section:Card(opts)` to group controls inside a section with an optional border or hairline divider. `Card` isolates its inner layout container so `MainIcon` watermarks render behind controls cleanly without affecting automatic height sizing.

```lua
local card = sec:Card({
	Title = "Validation Checks",
	Description = "Filters applied before locking targets",
	Border = false, -- true draws a subtle SubCardBg box + 1px border; false uses clean hairline divider
	MainIcon = {
		Icon = "shield",
		Size = 56,
		Opacity = 0.14,
		Position = "BottomRight",
		Offset = Vector2.new(-8, -6),
	},
})

card:Toggle({ Title = "Wall Check", Icon = "eye", Default = true })
card:SetMainIcon({ Icon = "shield-check", Opacity = 0.16, Position = "BottomRight" })
```
