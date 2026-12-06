# Toggle, Slider, Stepper & Keybind

Passing `Flag = "KeyName"` on any input control initializes `Window.Flags["KeyName"]` and keeps it synchronized whenever the value changes.

![Toggles, Sliders & Keybind Controls](../assets/elements-gunmods.png)

---

## `Toggle`

```lua
local t = sec:Toggle({
	Title = "Silent Aim",
	Icon = "crosshair", -- Optional Lucide icon
	Default = false,
	Flag = "SilentAim",
	TextColor = nil,
	Callback = function(enabled)
		print("Silent Aim:", enabled)
	end,
})

t:Set(true)
local state = t:Get() -- boolean
```

> **Automatic Thumb Contrast:** When `Theme.TrackOn` is bright (such as white `#FFFFFF`), N51va automatically flips the toggle thumb color to dark so the knob always remains clearly visible.

---

## `Slider` (Drag + Click-to-Type Numeric Input)

Users can drag the slider bar OR **click the numeric value pill on the right to type an exact number** directly (`Enter` or focus loss commits, clamps to `[Min, Max]`, and snaps to `Step`).

```lua
local fov = sec:Slider({
	Title = "Aim FOV",
	Icon = "circle-dot", -- Defaults to "sliders-horizontal"
	Min = 10,
	Max = 500,
	Default = 150,
	Step = 5,
	Decimals = 0,        -- Defaults to 2 when Step < 1, else 0
	Suffix = " px",
	Flag = "AimFOV",
	Callback = function(value)
		print("FOV:", value)
	end,
})

fov:Set(220)
local v = fov:Get()
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Slider"` | Label text |
| `Icon` | `string` | `"sliders-horizontal"` | 13px leading icon |
| `Min` / `Max` | `number` | `0` / `100` | Allowed numeric bounds |
| `Default` | `number` | `Min` | Initial value |
| `Step` | `number` | `nil` | Snap increment |
| `Decimals` | `number` | `0` or `2` | Displayed decimal precision |
| `Suffix` | `string` | `""` | Unit text appended to numeric pill (e.g. `" px"`, `"%"`) |
| `Flag` | `string` | `nil` | `Window.Flags` storage key |
| `Callback` | `function(val)` | `nil` | Fires on value change |

---

## `Stepper`

Compact `-` / value / `+` control for exact `Step` increments, with runtime `:SetStep()`.

```lua
local step = sec:Stepper({
	Title = "Fire Rate Step",
	Min = 0.05,
	Max = 1.00,
	Default = 0.15,
	Step = 0.05,
	Decimals = 2,
	Flag = "FireStep",
	Callback = function(val) end,
})

step:Set(0.25)
step:SetStep(0.01)
local cur = step:Get()
```

---

## `Keybind`

Click the key pill (`"..."`) to listen for any `Enum.KeyCode` or `MouseButton2` / `MouseButton3`. Pressing **`Escape`** or **`Backspace`** while listening clears the bind (`nil`).

- **`Callback(newKey)`**: Fires when the user **rebinds** the key.
- **`OnPress(key)`**: Fires when the bound key is **pressed** during gameplay (`gpe == false`).

```lua
local bind = sec:Keybind({
	Title = "Aim Hold Key",
	Default = Enum.UserInputType.MouseButton2, -- Or Enum.KeyCode.F
	Flag = "AimBind",
	Callback = function(newKey)
		print("Rebound to:", newKey)
	end,
	OnPress = function(key)
		print("Triggered:", key)
	end,
})

bind:Set(Enum.KeyCode.Q)
local k = bind:Get() -- Enum.KeyCode | Enum.UserInputType | nil
```
