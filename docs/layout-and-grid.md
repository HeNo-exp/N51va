# Layout, 12-Column Grid & MainIcon

N51va의 계층 구조는 다음과 같습니다.

```
Window
 └─ TabSection (사이드바 그룹, NoSlide / AlignRows 기본값 상속)
     └─ Tab (사이드바 탭 + Badge 카운터)
         ├─ Route (상단 탭 전환, 중첩 route:Route() 및 12-Column Grid 지원)
         └─ Section (Grid 배치 / 비율 너비 / MainIcon 워터마크)
             ├─ Card (중첩 그룹 카드 + MainIcon 워터마크)
             └─ Controls / Stat / Charts / Headings
```

---

## `TabSection` & `Tab`

`Tab`은 둥근 활성 필과 오른쪽 배지(`Badge` / `:SetBadge()`)를 지원합니다.

```lua
local Overview = Win:TabSection("OVERVIEW", {
	NoSlide = true,
	AlignRows = true,
})

local Dash = Overview:Tab({
	Title = "Dashboard",
	Subtitle = "Telemetry & controls",
	Icon = "layout-dashboard",
	Badge = "16",
	BadgeColor = Color3.fromRGB(34, 139, 76),
})

Dash:Select()
Dash:SetBadge("24", Color3.fromRGB(0, 122, 255))
Dash:SetBadge("") -- 빈 문자열 또는 nil 전달 시 배지 숨김
```

| Method | Description |
| :--- | :--- |
| `Tab:Select()` | 해당 탭을 즉시 활성화 |
| `Tab:Navigate(routeOrTitle)` | 탭 내부 최상위 `Route` 전환 |
| `Tab:SetBadge(text, color?)` | 사이드바 탭 우측 배지 텍스트/색상 갱신 (`nil`/`""` 시 숨김) |
| `Tab:SetNoSlide(enabled)` / `TabSection:SetNoSlide(enabled)` | 섹션 내부 스크롤 비활성화 및 자동 확장 |
| `Tab:SetAlignRows(enabled)` | 동일 행 섹션 바닥 높이 맞춤(`true`) 또는 메이슨리 패킹(`false`) 전환 |

---

## 12-Column Grid 레이아웃

`Route` 또는 `Tab`에 `Grid` 옵션을 전달하면 자유로운 12열 그리드로 카드를 배치할 수 있습니다.

### 배치 규칙

1. **Grid 맵 방식**: `Route({ Grid = { Columns = 12, RowHeight = 29, Gap = 10, Layout = { ... } } })`에서 각 `Section`의 `Id`(또는 `Name` / `Key`)에 `{ x, y, w, h }`를 매핑합니다.
2. **인라인 방식**: `route:Section({ Grid = { x = 0, y = 0, w = 6, h = 4 } })`로 섹션 자체에 직접 지정할 수도 있습니다.
3. **동일 `y` 정렬 규칙**: 같은 `y` 값을 가진 카드는 **선언 순서(`order`)대로** 정렬됩니다. `x`를 생략하면 해당 `y` 행의 왼쪽에서부터 이전 카드 너비(`w`) 다음 칸에 순차 배치됩니다.
4. **오버플로우 스크롤**: 지정된 `h`보다 내부 콘텐츠가 길면 해당 카드만 내부 스크롤바가 자동으로 활성화됩니다.

```lua
local layoutA = {
	Columns = 12,
	RowHeight = 29,
	Gap = 10,
	Layout = {
		telemetry = { x = 0, y = 0, w = 7, h = 5 },
		targets   = { x = 7, y = 0, w = 5, h = 5 },
		switches  = { x = 0, y = 5, w = 4, h = 4 },
		fps       = { x = 4, y = 5, w = 8, h = 4 },
	},
}

local route = dashTab:Route({ Title = "Bento", Grid = layoutA })
local secTelemetry = route:Section({ Id = "telemetry" })
local secTargets   = route:Section({ Id = "targets" })

-- 런타임에 Grid 프리셋을 트윈 애니메이션과 함께 즉시 교체
route:SetGridLayout(layoutB, true)

-- 특정 Section 하나의 Grid 좌표/크기만 변경
secTelemetry:SetGrid({ x = 0, y = 0, w = 12, h = 4 }, true)
```

---

## `Section` & `Card` (고전 비율 레이아웃 포함)

`Grid`를 사용하지 않는 일반 `Route`/`Tab`에서는 비율(`Width`)과 자동 정렬을 사용합니다.

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `nil` | 섹션 상단 제목 (검색 인덱싱 포함) |
| `Id` | `string` | `nil` | 12-Column Grid 매핑 키 (`Name` / `Key` 별칭 지원) |
| `Grid` | `table` | `nil` | `{ x, y, w, h }` 인라인 Grid 좌표/크기 |
| `MainIcon` | `string \| table` | `nil` | 대형 배경 워터마크 아이콘 설정 |
| `Width` | `string \| number` | `"100%"` | `"70%"`, `0.5`, `320` 등 비율/픽셀 너비 (비-Grid 모드) |
| `Height` | `number` | `nil` | 고정 높이 지정(스크롤 가능) |
| `NoSlide` | `boolean` | 상속 | `true` 시 섹션 스크롤 끄고 콘텐츠 높이에 맞춤 |
| `Align` / `VerticalAlign` | `string` | `"Left"` / `"Top"` | 내부 요소 정렬 (`"Left"\|"Center"\|"Right"`, `"Top"\|"Center"\|"Bottom"`) |

`AlignRows = false`를 주면 같은 행 높이를 강제로 맞추지 않고 빈 공간을 채우는 **스카이라인 메이슨리(Masonry)** 로 자동 배치됩니다.

---

## 거대 `MainIcon` 워터마크

`Section`과 `Card` 모두 배경 레이어(`ZIndex = 0`, 10px 라운드 클리핑)에 거대한 Lucide 아이콘 워터마크를 추가할 수 있습니다.

```lua
local kpi = route:Section({
	Id = "kpiTargets",
	MainIcon = {
		Icon = "crosshair",
		Size = 84,
		Opacity = 0.16, -- 0(완전 투명) ~ 1(불투명). Transparency 직접 지정도 가능
		Color = Color3.fromRGB(0, 122, 255), -- 생략 시 테마 TextMuted 추적
		Position = "Right", -- "Right" | "BottomRight" | "TopRight" | UDim2
		Offset = Vector2.new(-10, 0),
	},
})

-- 런타임 변경 (nil 전달 시 제거)
kpi:SetMainIcon({ Icon = "shield-check", Size = 86, Opacity = 0.2, Color = Color3.fromRGB(52, 199, 89) })
```

| Field | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Icon` | `string` | `"activity"` | Lucide 아이콘 이름 |
| `Size` | `number` | `68` | 아이콘 px 크기 (`> 48`일 때 256px 고해상도 에셋 자동 사용) |
| `Opacity` | `number` | `0.16` | 가시 불투명도 (`0 ~ 1`, `Transparency = 1 - Opacity`) |
| `Transparency` | `number` | `0.84` | Roblox `ImageTransparency` 직접 지정 |
| `Color` | `Color3` | `Theme.TextMuted` | 아이콘 색상 (생략 시 실시간 테마 변경에 자동 반응) |
| `Position` | `string \| UDim2` | `"Right"` | `"Right"`, `"BottomRight"`, `"TopRight"`, 또는 `UDim2` |
| `Offset` | `Vector2` | `(-14, 0)` | 기준 모서리에서의 여백 오프셋 |
| `AnchorPoint` | `Vector2` | `(0.5, 0.5)` | `Position`이 `UDim2`일 때 사용할 앵커 |

`Card`에서도 동일하게 `MainIcon` 옵션 및 `card:SetMainIcon(iconOpts)`를 사용할 수 있습니다.
