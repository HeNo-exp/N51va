# Themes, Search (Ctrl+F) & Flags

![Live Theme Controls, Accent ColorPicker & Ctrl+F Search Bar](./assets/settings-theme.png)

---

## Live Theme Updates

You can override any token at startup via `N51va:Window({ Theme = { ... } })` or mutate colors live at runtime:

```lua
-- Accent + TrackOn update together
Window:SetAccent(Color3.fromRGB(0, 122, 255))

-- Primary text + optional secondary/muted colors (auto-derived if omitted)
Window:SetTextColor(Color3.fromRGB(244, 244, 245))

-- Batch token updates
Window:SetTheme({
	WindowBg = Color3.fromRGB(17, 17, 20),
	CardBg   = Color3.fromRGB(22, 22, 26),
	Accent   = Color3.fromRGB(52, 199, 89),
})
```

### `N51va.DefaultTheme` Token Reference

| Token | Default | Purpose |
| :--- | :--- | :--- |
| `WindowBg` | `rgb(17, 17, 20)` | Main window & sidebar background |
| `ContentBg` | `rgb(12, 12, 14)` | Page body & chart plot background |
| `CardBg` | `rgb(22, 22, 26)` | `Section` card background |
| `SubCardBg` | `rgb(26, 26, 31)` | Nested `Card` background (when `Border = true`) |
| `ControlBg` / `ControlHover` | `rgb(30,30,36)` / `rgb(40,40,48)` | Interactive control surfaces |
| `PopupBg` | `rgb(20, 20, 24)` | Dropdown & ColorPicker popup surface |
| `Border` / `BorderHover` | `rgb(44,44,52)` / `rgb(74,74,86)` | Card and control strokes |
| `Divider` | `rgb(36, 36, 42)` | Hairline dividers and chart gridlines |
| `TrackOff` / `TrackOn` | `rgb(46,46,52)` / `rgb(228,228,231)` | Toggle/slider tracks (tracks `Accent` if passed in `Window.Theme`) |
| `Accent` | `rgb(255, 255, 255)` | Active highlights, primary buttons, route underline |
| `Thumb` | `rgb(255, 255, 255)` | Toggle & slider knob color |
| `TextPrimary` / `TextSecondary` / `TextMuted` | `rgb(244..)` / `rgb(198..)` / `rgb(154..)` | High-contrast 3-tier text hierarchy |
| `Danger` | `rgb(235, 87, 87)` | Danger buttons (`Style = "Danger"`) |
| `CornerRadius` | `10` | Window & section corner radius in px |
| `Font` / `FontBold` / `MonoFont` | `GothamMedium` / `GothamBold` / `Code` | Typography families |

---

## Live Feature Search (`Ctrl+F`)

When `Search = true` (default):
- Pressing **`Ctrl+F`** while the window is visible immediately focuses the top search bar.
- Typing filters controls and entire `Section` cards dynamically across the active tab and automatically updates `Grid`, `AlignRows`, or `Masonry` layouts.

---

## `Window.Flags`

Every interactive element accepting `Flag = "..."` automatically reads/writes `Window.Flags[flag]`:

```lua
sec:Toggle({ Title = "Silent Aim", Flag = "SilentAim", Default = true })
sec:Slider({ Title = "Aim FOV", Flag = "AimFOV", Min = 10, Max = 500, Default = 150 })

-- Read anywhere in your script:
if Window.Flags.SilentAim then
	local radius = Window.Flags.AimFOV
end
```
