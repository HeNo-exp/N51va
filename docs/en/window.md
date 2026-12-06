# Window

`N51va:Window(opts)` creates the root `ScreenGui`, draggable header bar, resize handle (bottom-right), sidebar, top search input (`Ctrl+F`), and bottom `LocalPlayer` footer.

![Window Controls, Live Theme & Keybind Settings](./assets/settings-theme.png)

---

## Creating a Window

```lua
local Window = N51va:Window({
	Name = "PrecisionHubUI",
	Title = "Precision Hub",
	Subtitle = "Prison Life • by 2knw",
	Version = "v0.6.8",
	Logo = "crosshair",
	Search = true,
	Size = UDim2.fromOffset(900, 680),
	Position = UDim2.fromScale(0.5, 0.5),
	ToggleKey = Enum.KeyCode.RightControl,
	User = true,
	AlignRows = true,
	Theme = {
		Accent = Color3.fromRGB(0, 122, 255),
	},
})
```

### Window Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | `"N51vaUI"` | Name of the created `ScreenGui` instance |
| `Title` | `string` | `"N51va"` | Main header title |
| `Subtitle` | `string` | `nil` | Small text rendered beneath `Title` |
| `Version` | `string` | `nil` | Monospace version pill rendered beside `Title` |
| `Logo` | `string` | `"hexagon"` | Lucide icon name or `rbxassetid://` URL for header logo |
| `Search` | `boolean` | `true` | Enables live feature search bar and `Ctrl+F` capture shortcut |
| `Size` | `UDim2` | `UDim2.fromOffset(760, 520)` | Initial window size (resizable via bottom-right corner handle) |
| `Position` | `UDim2` | `UDim2.fromScale(0.5, 0.5)` | Initial window screen position (`AnchorPoint = 0.5, 0.5`) |
| `ToggleKey` | `Enum.KeyCode` | `Enum.KeyCode.RightControl` | Keybind that toggles window visibility |
| `User` | `boolean` | `true` | Displays `LocalPlayer` headshot avatar, display name, and handle at sidebar footer |
| `AlignRows` | `boolean` | `true` | Default `AlignRows` behavior inherited by all tabs and routes |
| `Theme` | `table` | `N51va.DefaultTheme` | Theme token overrides |

---

## Window Methods & Properties

| Method / Field | Signature / Type | Description |
| :--- | :--- | :--- |
| `Show` | `Window:Show()` | Restores the window from hidden/minimized state |
| `Hide` | `Window:Hide()` | Hides the window and shows a draggable top **Restore Pill** |
| `ToggleVisibility` | `Window:ToggleVisibility()` | Toggles between shown and hidden |
| `SetVisible` | `Window:SetVisible(visible: boolean)` | Explicitly shows or hides the window |
| `Close` / `Destroy` | `Window:Close()` / `Window:Destroy()` | Disconnects all tracked connections and destroys `ScreenGui` |
| `SetTitle` | `Window:SetTitle(title: string)` | Updates header title text at runtime |
| `SetSubtitle` | `Window:SetSubtitle(subtitle: string)` | Updates header subtitle text at runtime |
| `SetVersion` | `Window:SetVersion(version: string)` | Updates or hides (`""`/`nil`) the version badge |
| `SetAccent` | `Window:SetAccent(color: Color3)` | Live-updates `Theme.Accent` and `Theme.TrackOn` |
| `SetTextColor` | `Window:SetTextColor(primary, secondary?, muted?)` | Live-updates all bound text colors (`secondary`/`muted` auto-derived if omitted) |
| `SetTheme` | `Window:SetTheme(overrides: table)` | Batch-updates multiple theme tokens at once |
| `TabSection` | `Window:TabSection(titleOrOpts, extraOpts?)` | Creates a sidebar `TabSection` group |
| `Tab` | `Window:Tab(tabOpts)` | Shorthand to add a `Tab` without creating a `TabSection` |
| `Notify` | `Window:Notify(opts)` | Displays a `Stack` or `Overlap` toast notification |
| `ClearNotifications` | `Window:ClearNotifications()` | Immediately clears all active toast notifications |
| `Flags` | `table` | Map of `[Flag] = currentValue` updated by controls |
| `Theme` | `table` | Currently active theme token table |
| `MainFrame` | `Frame` | Root main window `Frame` instance |
| `ScreenGui` | `ScreenGui` | Root `ScreenGui` instance |

---

## Minimize & Restore Pill

Clicking the minimize (`-`) header button or calling `Window:Hide()` shrinks the window smoothly and displays a compact, draggable **Restore Pill** showing the window logo, title, and `"Open"` hint. Clicking the pill (or pressing `ToggleKey`) reopens the window.
