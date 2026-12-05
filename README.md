# N51va UI Library

커스터마이징과 반응형 레이아웃, 인터랙티브 차트, 알림 시스템까지 하나의 파일로 제공하는 Roblox Luau UI 라이브러리입니다.

- **단일 파일 구조**: [N51va.lua](./N51va.lua) 하나로 바로 로드 및 실행
- **Lucide 아이콘 내장**: `lucide-roblox`를 자동 로드·캐싱하여 문자열 아이콘 이름(`"layout-dashboard"`, `"crosshair"`, `"bell"` 등) 바로 사용
- **유연한 비율 & 정렬 레이아웃**: 퍼센트(`"70%"`), 비율(`0.5`), 픽셀(`340`) 너비 지정, 섹션 스크롤 제어(`NoSlide`), 같은 행 카드 높이 자동 맞춤(`AlignRows`)
- **인터랙티브 차트 3종**: `BarChart`, `DonutChart`, `LineChart` (마우스 호버 툴팁 및 `:SetData()` 실시간 갱신)
- **알림(Notification) 스팸 방지**: `Stack` / `Overlap` 두 가지 모드와 동일 ID/제목 중복 병합(`MaxDuplicates`) 지원
- **실시간 테마/가시성 제어**: `SetTextColor`, `SetAccent`, `SetTheme`, 최소화 복구 알약(`RestorePill`), `ToggleKey` 숨김/열기

---

## Quick Start

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()

local Win = N51va:Window({
	Title = "N51va",
	Subtitle = "Control Panel",
	Version = "v1.4.0",
	Logo = "hexagon",
	Search = true,
	Size = UDim2.fromOffset(860, 600),
	ToggleKey = Enum.KeyCode.RightControl,
	User = true,
})

local MainSection = Win:TabSection("MAIN", { NoSlide = true })
local Tab = MainSection:Tab({
	Title = "Overview",
	Subtitle = "Quick start dashboard",
	Icon = "layout-dashboard",
})

local Left = Tab:Section({ Title = "Controls", Width = "50%" })
Left:Toggle({ Title = "Enable Feature", Icon = "zap", Default = true, Flag = "Enabled" })
Left:Slider({ Title = "FOV", Min = 10, Max = 500, Default = 150, Suffix = " px" })

local Right = Tab:Section({ Title = "Actions", Width = "50%" })
Right:Button({
	Title = "Notify Test",
	Callback = function()
		Win:Notify({ Title = "Ready", Message = "N51va loaded!", Mode = "Stack" })
	end,
})
```

전체 기능을 한눈에 보려면 [Example.lua](./Example.lua)를 참고하세요.

---

## Core Architecture

```
Window
 └─ TabSection (사이드바 그룹, NoSlide 설정 가능)
     └─ Tab
         ├─ Route (상단 탭바 페이지 전환, 중첩 route:Route() 지원)
         └─ Section (Width: "70%" | 0.5 | 300, Height: 340, NoSlide, AlignRows)
             ├─ Card (중첩 그룹 카드)
             └─ Controls / Charts / Headings
```

---

## Window API

### `N51va:Window(opts)`

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"N51va"` | 창 상단 메인 제목 |
| `Subtitle` | `string` | `nil` | 제목 아래 소제목 |
| `Version` | `string` | `nil` | 제목 옆 버전 배지 (예: `"v1.4.0"`) |
| `Logo` | `string` | `"hexagon"` | 헤더 Lucide 아이콘 이름 |
| `Search` | `boolean` | `true` | 상단 실시간 기능 검색창 표시 |
| `Size` | `UDim2` | `UDim2.fromOffset(760, 520)` | 초기 창 크기 (우하단 드래그 리사이즈 가능) |
| `Position` | `UDim2` | `UDim2.fromScale(0.5, 0.5)` | 초기 창 위치 |
| `ToggleKey` | `Enum.KeyCode` | `Enum.KeyCode.RightControl` | 창 숨김/복구 단축키 |
| `User` | `boolean` | `true` | 좌하단 `LocalPlayer` 프로필/아바타 표시 |
| `Theme` | `table` | `N51va.DefaultTheme` | 테마 색상/폰트 오버라이드 |

### Window 제어 메서드

| Method | Description |
| :--- | :--- |
| `Win:Show()` / `Win:Hide()` / `Win:ToggleVisibility()` | 창 표시/숨김 (`Hide()` 시 드래그 가능한 복구 필 표시) |
| `Win:SetVisible(visible)` / `Win:Close()` / `Win:Destroy()` | 표시 여부 직접 지정 또는 UI 완전 제거 |
| `Win:SetTitle(title)` / `Win:SetSubtitle(sub)` / `Win:SetVersion(ver)` | 헤더 텍스트 및 버전 배지 실시간 변경 |
| `Win:SetTextColor(primary, secondary?, muted?)` | 모든 텍스트 계열 색상 실시간 변경 (`secondary`/`muted` 생략 시 자동 파생) |
| `Win:SetAccent(color)` | 강조 색상 실시간 변경 |
| `Win:SetTheme(overrides)` | 테마 토큰 일괄 수정 |
| `Win:Flags` | `Flag` 옵션이 지정된 컨트롤의 현재 값 테이블 |

---

## Navigation & Layout

### `TabSection` & `Tab`

```lua
local sec = Win:TabSection("OVERVIEW", { NoSlide = true })
sec:SetNoSlide(false) -- 런타임 변경 가능

local tab = sec:Tab({
	Title = "Dashboard",
	Subtitle = "Analytics & settings",
	Icon = "layout-dashboard",
})
tab:Select()
tab:SetNoSlide(true)
```

### `Route` (다단계 라우팅 지원)

```lua
local mainRoute = tab:Route({ Title = "Overview", Icon = "layout-grid" })
local subAlpha = mainRoute:Route({ Title = "Node Alpha" })
local subBeta = mainRoute:Route({ Title = "Node Beta" })

mainRoute:Navigate(subBeta) -- 또는 mainRoute:Navigate("Node Beta")
tab:Navigate(mainRoute)     -- 탭 내 최상위 라우트 전환
```

### `Section` & `Card`

- `Width`: `"70%"` (퍼센트), `0.5` (0~1 스케일), `320` (고정 픽셀) 모두 지원
- `Height`: 숫자 지정 시 고정 높이(기본 스크롤 가능), `NoSlide = true`이면 해당 섹션만 스크롤 없이 내용에 맞춰 확장
- `AlignRows`: 같은 가로 행에 나란히 배치된 섹션들의 바닥 높이를 자동으로 맞춤 (Route 기본값 `true`, `route:SetAlignRows(false)`로 비활성화 가능)
- `route:SetAlign(hAlign, vAlign)`: `"Left" | "Center" | "Right"`, `"Top" | "Center" | "Bottom"` 정렬 설정

```lua
local sec = route:Section({ Title = "Specs", Width = "70%", Height = 340, NoSlide = false })
local card = sec:Card({ Title = "Nested Card", Description = "Grouped controls" })
```

---

## Components

`Section`과 `Card` 모두 아래 메서드를 동일하게 지원합니다.

| Component | Key Options | Methods |
| :--- | :--- | :--- |
| `Heading` | `Text`, `Size` (`18`), `Color`, `Align` | `:SetText()`, `:SetSize()`, `:SetColor()` |
| `Subheading` | `Text`, `Size` (`12`), `Color`, `Align` | `:SetText()`, `:SetSize()`, `:SetColor()` |
| `Button` | `Title`, `Callback` | `:SetText()` |
| `Toggle` | `Title`, `Icon`, `Default`, `Flag`, `Callback` | `:Set(bool)`, `:Get()` |
| `Slider` | `Title`, `Icon`, `Min`, `Max`, `Default`, `Step`, `Decimals`, `Suffix`, `Flag`, `Callback` | `:Set(num)`, `:Get()` |
| `Stepper` | `Title`, `Min`, `Max`, `Default`, `Step`, `Decimals`, `Flag`, `Callback` | `:Set(num)`, `:Get()`, `:SetStep(num)` |
| `Dropdown` | `Title`, `Options`, `Default`, `Multi`, `Multis`, `Flag`, `Callback` | `:Set(val)`, `:Get()`, `:SetOptions(opts)` |
| `Picker` | `Title`, `Options`, `Default`, `Multi`, `Multis`, `Flag`, `Callback` | `:Set(val)`, `:Get()`, `:SetOptions(opts)` |
| `ColorPicker` | `Title`, `Default`, `Format` (`"RGB" \| "HEX"`), `Flag`, `Callback` | `:Set(Color3)`, `:Get()`, `:SetFormat(fmt)` |
| `Keybind` | `Title`, `Default` (`Enum.KeyCode \| Enum.UserInputType`), `Flag`, `Callback`, `OnTrigger` | `:Set(key)`, `:Get()` |

---

## Charts

세 차트 모두 동일한 데이터 배열 형식을 받으며, 마우스를 올리면 정확한 수치와 비율(%) 툴팁을 표시합니다.

```lua
local data = {
	{ Label = "Jan", Value = 120, Color = Color3.fromRGB(0, 122, 255) },
	{ Label = "Feb", Value = 175, Color = Color3.fromRGB(255, 149, 0) },
	{ Label = "Mar", Value = 240, Color = Color3.fromRGB(52, 199, 89) },
}

local bar = sec:BarChart({ Title = "Monthly Throughput", Height = 134, Data = data })
local donut = sec:DonutChart({ Title = "Resource Share", Subtitle = "Hover ring", Size = 112, Thickness = 20, Data = data })
local line = sec:LineChart({ Title = "Latency Trend", Height = 128, Color = Color3.fromRGB(52, 199, 89), Data = data })

-- 실시간 데이터 갱신
bar:SetData(newData)
donut:SetData(newData)
line:SetData(newData)
```

---

## Notifications

`Win:Notify(opts)`는 두 가지 표시 형식과 중복 스팸 억제 기능을 제공합니다.

- **`Mode = "Stack"`**: 새 알림이 아래에 쌓이며 기존 알림을 위로 밀어 올립니다.
- **`Mode = "Overlap"`**: 우하단 데크 형태로 겹쳐 표시됩니다.
- **중복 병합 (`MaxDuplicates`, 기본 `3`)**: 동일한 `Id`(또는 `Title`)의 알림이 최대 3개까지 생성된 이후에는 새 카드를 계속 추가하지 않고 1개의 고정 카드(`×N` 배지)의 내용과 만료 시간만 제자리에서 갱신합니다. (매 프레임 FPS 알림 전송 등에 안전)

```lua
Win:Notify({
	Id = "fps_live",
	Title = "FPS Monitor",
	Message = "144 FPS",
	Icon = "activity",
	Mode = "Stack", -- "Stack" | "Overlap"
	Duration = 3.5,
	MaxDuplicates = 3,
	Color = Color3.fromRGB(52, 199, 89),
})

Win:ClearNotifications()
```

---

## Repository Files

- [N51va.lua](./N51va.lua) — UI 라이브러리 본체
- [Example.lua](./Example.lua) — 전체 기능 쇼케이스 및 실행 예제
- [LICENSE](./LICENSE) — Apache-2.0 License
