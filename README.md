# N51va UI Library

**N51va**는 **12-Column Bento Grid**, **거대 `MainIcon` 카드 워터마크**, **실시간 인터랙티브 차트**, **알림 스팸 병합**, **실시간 테마 커스터마이징**을 단일 Luau 파일로 제공하는 Roblox UI 라이브러리입니다.

- **단일 파일 구조**: [N51va.lua](./N51va.lua) 하나로 바로 로드 및 실행
- **12-Column Grid 레이아웃**: `{ id = { x, y, w, h } }` 좌표/크기 자유 배치, 동일 `y` 선언 순 정렬, `SetGridLayout()` 실시간 트윈 재배열
- **거대 `MainIcon` 워터마크**: `Section` 및 `Card` 배경에 Lucide 아이콘을 크기·불투명도·색상·위치별로 자유롭게 배치
- **모던 KPI & 사이드바**: `Stat` KPI 위젯, 사이드바 둥근 활성 필 + `Badge` / `SetBadge()`, `Ctrl+F` 기능 검색
- **반응형 레이아웃 & 정렬**: 퍼센트(`"70%"`)·비율(`0.5`)·픽셀(`340`), `NoSlide`, `AlignRows` 행 높이 자동 맞춤 및 `AlignRows = false` 스카이라인 메이슨리
- **인터랙티브 차트 3종**: `BarChart`, `DonutChart`, `LineChart` (호버 툴팁 + `:SetData()` 실시간 갱신)
- **알림 스팸 방지**: `Stack` / `Overlap` 모드 + 동일 키 중복 병합(`MaxDuplicates`)

---

## Quick Start

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()

local Win = N51va:Window({
	Title = "N51va",
	Subtitle = "Control Panel",
	Version = "v2.0.0",
	Logo = "hexagon",
	Search = true,
	Size = UDim2.fromOffset(900, 680),
	ToggleKey = Enum.KeyCode.RightControl,
	User = true,
	Theme = { Accent = Color3.fromRGB(0, 122, 255) },
})

local Overview = Win:TabSection("OVERVIEW", { NoSlide = true })
local Dash = Overview:Tab({
	Title = "Dashboard",
	Subtitle = "12-column Bento workspace",
	Icon = "layout-dashboard",
	Badge = "LIVE",
	BadgeColor = Color3.fromRGB(34, 139, 76),
})

local Bento = Dash:Route({
	Title = "Telemetry",
	Icon = "layout-grid",
	Grid = {
		Columns = 12,
		RowHeight = 29,
		Gap = 10,
		Layout = {
			kpi  = { x = 0, y = 0, w = 4, h = 3 },
			ctrl = { x = 4, y = 0, w = 8, h = 3 },
		},
	},
})

local KpiSec = Bento:Section({
	Id = "kpi",
	MainIcon = { Icon = "activity", Size = 82, Opacity = 0.16, Color = Color3.fromRGB(0, 122, 255), Position = "Right" },
})
KpiSec:Stat({ Title = "Workspace Activity", Value = "128", Delta = "+12% vs baseline" })

local CtrlSec = Bento:Section({ Id = "ctrl", Title = "Quick Controls" })
CtrlSec:Toggle({ Title = "Enable Feature", Icon = "zap", Default = true, Flag = "Enabled" })
CtrlSec:ButtonRow({
	{ Title = "Notify", Style = "Primary", Callback = function() Win:Notify({ Title = "Ready", Message = "N51va loaded!" }) end },
	{ Title = "Reset", Style = "Secondary", Callback = function() Win:SetAccent(Color3.fromRGB(0, 122, 255)) end },
})
```

전체 기능 예제는 [Example.lua](./Example.lua)에서 바로 확인할 수 있습니다.

---

## Documentation (GitBook)

- [Layout, 12-Column Grid & MainIcon](./docs/layout-and-grid.md) — `TabSection`, `Tab` + `Badge`, `Route`, **12-Column Grid**, `Section` & `Card` + **`MainIcon`**, `AlignRows` & Masonry
- [Components & Controls](./docs/components.md) — `Stat`, `Button` / `ButtonRow`, `Toggle`, `Slider`, `Stepper`, `Dropdown` (`ActionIcon`), `Picker`, `ColorPicker`, `Keybind`
- [Charts, Notifications & Window API](./docs/charts-and-notify.md) — `BarChart`, `DonutChart`, `LineChart`, `Notify`, `Window` 옵션 및 실시간 테마 메서드

---

## Repository Files

- [N51va.lua](./N51va.lua) — UI 라이브러리 본체
- [Example.lua](./Example.lua) — 전체 기능 쇼케이스 및 실행 예제
- [SUMMARY.md](./SUMMARY.md) & [.gitbook.yaml](./.gitbook.yaml) — GitBook Git Sync 목차 및 설정
- [LICENSE](./LICENSE) — Apache-2.0 License
