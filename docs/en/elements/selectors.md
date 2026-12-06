# Dropdown, Picker & ColorPicker

![Picker Chips, ColorPicker & ButtonRow](../assets/settings-theme.png)

---

## `Dropdown` (Single / Multi + Inline `ActionIcon`)

Opens an animated overlay menu. Supports both single selection and capped multi-selection (`Multi = true`, `Multis = N`), plus an optional **right-side `32×32` icon button** (`ActionIcon` + `ActionCallback`) for instant reset/refresh actions.

```lua
local hitbox
hitbox = sec:Dropdown({
	Title = "Aimbot Hitbox",
	Icon = "target",            -- Optional leading trigger icon
	Options = { "Head", "Neck", "UpperTorso", "HumanoidRootPart" },
	Default = "Neck",
	Flag = "Hitbox",
	ActionIcon = "rotate-ccw",  -- Optional inline icon button on the right
	ActionCallback = function()
		hitbox:Set("Neck")
	end,
	Callback = function(selected)
		print("Hitbox:", selected)
	end,
})

local teams = sec:Dropdown({
	Title = "Target Teams (Max 3)",
	Options = { "Inmates", "Guards", "Criminals", "Neutral" },
	Multi = true,
	Multis = 3, -- Max / MaxSelect aliases also work
	Default = { "Inmates", "Criminals" },
	Flag = "TargetTeams",
	Callback = function(selectedList)
		print("Selected count:", #selectedList)
	end,
})

teams:SetOptions({ "Alpha", "Beta", "Gamma" })
teams:Set({ "Alpha" })
local val = teams:Get()
```

---

## `Picker` (Inline Chip Selector)

Displays options directly as clickable chips inside the section/card without opening a popup. In `Multi` mode, a live counter (`2/3`) appears at the top right.

```lua
local checks = sec:Picker({
	Title = "Validation Checks (Max 2)",
	Options = { "Wall", "ForceField", "Dead", "Friend" },
	Multi = true,
	Multis = 2,
	Default = { "Wall", "Dead" },
	Flag = "Checks",
	Callback = function(selectedList) end,
})

checks:Set({ "Wall" })
checks:SetOptions({ "Wall", "ForceField", "Team" })
local cur = checks:Get()
```

---

## `ColorPicker` (HSV Spectrum + HEX/RGB)

Opens an interactive HSV spectrum square, hue bar, HEX input box, and `RGB ↔ HEX` format switcher.

```lua
local cp = sec:ColorPicker({
	Title = "FOV Circle Color",
	Default = Color3.fromRGB(0, 122, 255),
	Format = "HEX", -- "HEX" | "RGB"
	Flag = "FovColor",
	Callback = function(col)
		fovCircle.Color = col
	end,
})

cp:Set(Color3.fromRGB(255, 95, 86))
cp:SetFormat("RGB") -- Switches display readout to "255,95,86"
local col = cp:Get()
```
