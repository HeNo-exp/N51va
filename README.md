# N51va UI Library

**N51va**는 단일 Luau 파일([N51va.lua](./N51va.lua))만으로 **12-Column Bento Grid**, **거대 `MainIcon` 카드 워터마크**, **실시간 인터랙티브 차트 3종**, **중복 병합 알림(Notify)**, **실시간 테마/검색(`Ctrl+F`)/리사이즈**를 모두 제공하는 Roblox UI 라이브러리입니다.

---

## 주요 특징 한눈에 보기

| 영역 | 제공 기능 |
| :--- | :--- |
| **단일 파일 배포** | `N51va.lua` 파일 1개만 로드하면 의존성 없이 즉시 실행 (`lucide-roblox` 자동 로드 & 캐싱) |
| **레이아웃 엔진 3종** | 1) **12-Column Grid** (`x/y/w/h` 자유 배치 & 실시간 트윈 전환) <br>2) **비율/고정폭 + AlignRows** (행 높이 자동 맞춤) <br>3) **Masonry (`AlignRows = false`)** (빈 공간 자동 채움) |
| **거대 `MainIcon`** | `Section`과 `Card` 배경에 크기·투명도·색상·모서리 위치 지정형 워터마크 아이콘 배치 |
| **네비게이션** | `TabSection`(사이드바 섹션) → `Tab`(`Badge` 카운터 지원) → 다단계 중첩 `Route` |
| **컨트롤 12종** | `Stat`, `Heading`, `Subheading`, `Card`, `Button`, `ButtonRow`, `Toggle`, `Slider`(숫자 직접 입력 지원), `Stepper`, `Dropdown`(`ActionIcon` 버튼 지원), `Picker`, `ColorPicker`(RGB/HEX), `Keybind` |
| **차트 3종** | `BarChart`, `DonutChart`, `LineChart` (마우스 호버 툴팁 + `:SetData()` 실시간 갱신) |
| **알림 시스템** | `Stack` / `Overlap` 2모드 + 동일 `Id`/`Title` 반복 호출 시 `×N` 카드로 자동 병합(`MaxDuplicates`) |
| **창 편의 기능** | 드래그 이동, 우하단 드래그 리사이즈, `Hide()` 시 복구 알약(`RestorePill`), `ToggleKey` 숨김/열기, `Ctrl+F` 실시간 검색 |

---

## 설치 및 로드 방법

### 1) GitHub에서 바로 로드 (권장)

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()
```

> **Tip (CDN 캐시 우회):** 방금 업데이트된 최신 커밋을 즉시 로드하려면 `main` 대신 커밋 해시(예: `.../N51va/e622b8e/N51va.lua`)를 사용하면 GitHub Raw 5분 캐시 없이 바로 최신본을 받습니다.

### 2) 로컬 파일 우선 + 원격 폴백 패턴 (스크립트 개발용)

중복 실행 시 기존 창을 자동 파기(`:Destroy()`)하고, 로컬 `N51va.lua`가 있으면 우선 로드하는 실전 보일러플레이트입니다.

```lua
if getgenv and getgenv().__MyN51vaWin then
	pcall(function()
		getgenv().__MyN51vaWin:Destroy()
	end)
end

local function loadN51va()
	if getgenv and getgenv().N51va then
		return getgenv().N51va
	end
	if readfile then
		for _, path in ipairs({ "N51va.lua", "N51va Lib/N51va.lua" }) do
			local ok, src = pcall(readfile, path)
			if ok and type(src) == "string" and #src > 0 then
				return loadstring(src)()
			end
		end
	end
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()
end

local N51va = assert(loadN51va(), "Failed to load N51va")
```

---

## 5분 Quick Start

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()

local Win = N51va:Window({
	Title = "My Hub",
	Subtitle = "Prison Life • v1.0",
	Version = "v1.0.0",
	Logo = "hexagon",
	Size = UDim2.fromOffset(900, 680),
	ToggleKey = Enum.KeyCode.RightControl,
	Search = true,
	User = true,
	Theme = {
		Accent = Color3.fromRGB(0, 122, 255),
	},
})

if getgenv then
	getgenv().__MyN51vaWin = Win
end

local Overview = Win:TabSection("OVERVIEW", { NoSlide = true })
local Dash = Overview:Tab({
	Title = "Dashboard",
	Subtitle = "Live stats and quick controls",
	Icon = "layout-dashboard",
	Badge = "LIVE",
	BadgeColor = Color3.fromRGB(34, 139, 76),
})

local Home = Dash:Route({
	Title = "Overview",
	Icon = "layout-grid",
	Grid = {
		Columns = 12,
		RowHeight = 29,
		Gap = 10,
		Layout = {
			kpi  = { x = 0, y = 0, w = 4, h = 3 },
			main = { x = 4, y = 0, w = 8, h = 5 },
		},
	},
})

local KpiSec = Home:Section({
	Id = "kpi",
	MainIcon = { Icon = "activity", Size = 82, Opacity = 0.16, Color = Color3.fromRGB(0, 122, 255), Position = "Right" },
})
local kpi = KpiSec:Stat({ Title = "FPS", Value = "60", Delta = "Stable" })

local MainSec = Home:Section({ Id = "main", Title = "Quick Switches" })
MainSec:Toggle({
	Title = "Auto Farm",
	Icon = "zap",
	Default = false,
	Flag = "AutoFarm",
	Callback = function(v)
		Win:Notify({ Title = "Auto Farm", Message = v and "Enabled" or "Disabled", Icon = "zap" })
	end,
})
MainSec:Slider({
	Title = "WalkSpeed",
	Icon = "gauge",
	Min = 16,
	Max = 120,
	Default = 16,
	Suffix = " st/s",
	Flag = "WalkSpeed",
})
```

전체 데모 스크립트는 [Example.lua](./Example.lua)에서 확인할 수 있습니다.

---

## 문서 목차

1. **핵심 구조와 레이아웃**
   - [계층 구조, TabSection, Tab & Badge](./docs/navigation.md)
   - [Route 및 다단계 중첩 라우팅](./docs/routing.md)
   - [12-Column Grid 레이아웃 완전 정복](./docs/grid-layout.md)
   - [Section, Card & 거대 MainIcon 워터마크](./docs/sections-and-mainicon.md)
2. **컴포넌트 & 컨트롤**
   - [텍스트, KPI Stat, Card & 버튼](./docs/basic-components.md)
   - [입력 컨트롤 (Toggle / Slider / Stepper / Keybind)](./docs/input-controls.md)
   - [선택 & 색상 컨트롤 (Dropdown / Picker / ColorPicker)](./docs/selectors-and-color.md)
3. **데이터 시각화, 알림 & 시스템**
   - [차트 3종 (BarChart / DonutChart / LineChart)](./docs/charts.md)
   - [알림 시스템 (Notify Stack / Overlap / 스팸 병합)](./docs/notifications.md)
   - [Window API, 테마 토큰, 검색(Ctrl+F) & Flags](./docs/window-and-theme.md)
   - [Lucide 아이콘 & 실전 패턴 / FAQ](./docs/icons-and-patterns.md)
