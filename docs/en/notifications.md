# Notifications

`Window:Notify(opts)` displays animated toast cards in the bottom-right corner and includes **automatic burst coalescing (`MaxDuplicates`)** so rapid loops never flood the screen.

![Toast Notification](./assets/notify-toast.png)

![Notification Center Configuration (Stack/Overlap, Duration, Max Duplicate Burst)](./assets/settings-theme.png)

---

## Notification Modes

- **`Mode = "Stack"` *(default)*:** Stacks new cards cleanly upward without overlapping.
- **`Mode = "Overlap"`:** Layers cards like a compact stacked deck.

---

## Spam Protection (`MaxDuplicates`)

When notifications sharing the same `Id` (or `Title` if `Id` is omitted) fire more than `MaxDuplicates` *(default `3`)* times, N51va merges them into **one persistent card** with an incrementing `×N` badge and refreshes its message and expiration timer in place with zero instance churn.

```lua
-- Firing 120 updates in a tight loop keeps only 1 coalesced card ("×120")
for i = 1, 120 do
	Window:Notify({
		Id = "fps_live",
		Title = "FPS Monitor",
		Message = string.format("Frame #%d — %d FPS", i, 60),
		Icon = "activity",
		Mode = "Stack",
		Duration = 3.5,
		MaxDuplicates = 3,
		Color = Color3.fromRGB(52, 199, 89),
	})
end
```

---

## Options & Clear

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Id` | `string` | `Title` | Deduplication/coalesce key |
| `Title` | `string` | `"Notification"` | Toast header text |
| `Message` | `string` | `""` | Body text (`Content`, `Text` aliases supported) |
| `Icon` | `string` | `nil` | Leading Lucide icon |
| `Mode` | `string` | `"Stack"` | `"Stack" \| "Overlap"` (`Style` alias supported) |
| `Duration` | `number` | `3.5` | Lifetime in seconds |
| `MaxDuplicates` | `number` | `3` | Threshold before coalescing into 1 `×N` card |
| `Color` | `Color3` | `Theme.Accent` | Left accent bar and icon color (`Accent` alias supported) |

```lua
Window:ClearNotifications()
```
