# Lucide Icons & FAQ

---

## Using Lucide Icons

N51va fetches `lucide-roblox` (`v0.1.3`) automatically on first load and caches it in `getgenv().__N51vaLucide`.

### Accepted Icon Formats

1. **Lucide name string**: `"layout-dashboard"`, `"crosshair"`, `"users"`, `"activity"`, `"zap"`, `"shield-check"`, `"bell"`, `"settings"`, `"palette"`
2. **Prefixed or built-in aliases**: `"lucide/crosshair"` or aliases (`aimbot`, `visuals`, `misc`, `grid`, `config`, `dots`, `chart`, `bar`, `dot`, `n51`)
3. **Direct asset URLs**: `"rbxassetid://12345678"` or `"https://..."`

> **Automatic High-Res Selection:** Standard UI icons (`<= 48px`) use the `48px` sprite atlas, while oversized icons (`> 48px`, such as `MainIcon`) automatically use the crisp `256px` atlas.

---

## Best Practices & Troubleshooting

### Why did a Grid card get a tiny scrollbar?
The contents inside that `Section` are taller than `h * RowHeight + (h - 1) * Gap`. Either increase `h` by `1` in `Grid.Layout`, or reduce inner chart `Height` by `10–20px` so everything fits without scrolling.

### Why didn't `Grid` apply on my Route?
Explicit `Grid` layouts activate on leaf routes without nested sub-routes (`route:Route()`). Put your `Grid` table on the innermost routes instead of a parent route that holds sub-routes.

### Always clean up on reload & avoid blocking `WaitForChild`
- Destroy `getgenv().__MyN51vaWin` at the top of your script before creating a new `Window`.
- Wrap game-specific `WaitForChild(...)` calls inside `task.spawn` or use `FindFirstChild` so your UI never freezes if executed in another place/lobby.
