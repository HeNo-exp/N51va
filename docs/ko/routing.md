# Route 및 다단계 중첩 라우팅

한 탭 안에 기능이 많아질 때는 `Route`를 사용해 본문 상단에 서브탭 바를 만들 수 있습니다. N51va는 **Route 안에 또 다른 Route를 중첩(`route:Route()`)** 하는 것도 지원합니다.

![상단 Route 네비게이션 바 예시](./assets/elements-gunmods.png)

---

## 기본 `Route` 생성 및 전환

탭에서 `tab:Route(...)`를 1개 이상 만들면 본문 상단에 아이콘·텍스트·파란 언더라인 인디케이터가 있는 라우트 바가 자동으로 나타납니다.

```lua
local CombatTab = CombatSection:Tab({
	Title = "Combat",
	Subtitle = "Silent Aim, Hitbox & Trigger settings",
	Icon = "crosshair",
})

local MainRoute = CombatTab:Route({
	Title = "Silent Aim",
	Icon = "target",
})

local FilterRoute = CombatTab:Route({
	Title = "Filters & Checks",
	Icon = "shield",
})

-- 코드로 특정 라우트 전환 (객체 또는 Title 문자열 둘 다 가능)
CombatTab:Navigate(FilterRoute)
CombatTab:Navigate("Silent Aim")
```

> **Note:** `tab:Section(...)`으로 먼저 섹션을 만든 뒤 `tab:Route(...)`를 호출하는 경우, 별도 `Route` 페이지들이 분리 관리되므로 한 탭에서는 `Route` 방식 또는 직접 `Section` 방식 중 하나로 일관되게 작성하는 것을 권장합니다.

---

## `tab:Route(opts)` 옵션

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Route"` | 상단 서브탭에 표시할 이름 |
| `Icon` | `string` | `nil` | 제목 왼쪽 14px Lucide 아이콘 (미지정 시 텍스트만 표시) |
| `NoSlide` | `boolean` | `Tab` 상속 | 이 라우트 안의 섹션 스크롤 비활성화 |
| `AlignRows` | `boolean` | `Tab` 상속 | 같은 행 카드 바닥 높이 자동 맞춤 (`false` 시 메이슨리) |
| `Align` | `string` | `"Left"` | 비-Grid 모드 가로 정렬 (`"Left" \| "Center" \| "Right"`) |
| `VerticalAlign` | `string` | `"Top"` | 비-Grid 모드 세로 정렬 (`"Top" \| "Center" \| "Bottom"`) |
| `Grid` | `table` | `Tab.Grid` | 이 라우트에 적용할 12-Column Grid 레이아웃 정의 |

---

## 다단계 중첩 라우팅 (`route:Route`)

`Route` 내부에 또 다른 `Route`를 만들면 2차 알약(Pill) 서브바가 자동 생성됩니다.

```lua
local NetworkTab = SystemSec:Tab({ Title = "Network", Icon = "globe" })
local RelayRoute = NetworkTab:Route({ Title = "Relays", Icon = "git-branch" })

-- RelayRoute 안에 3개의 하위 라우트 생성
local NodeAlpha = RelayRoute:Route({ Title = "Node Alpha" })
local NodeBeta  = RelayRoute:Route({ Title = "Node Beta" })
local NodeGamma = RelayRoute:Route({ Title = "Node Gamma" })

local sA = NodeAlpha:Section({ Title = "Alpha Settings", Width = "60%" })
sA:Toggle({ Title = "Enable Alpha", Default = true })
sA:Button({
	Title = "Go to Beta",
	Style = "Primary",
	Callback = function()
		RelayRoute:Navigate(NodeBeta)
	end,
})

local sB = NodeBeta:Section({ Title = "Beta Settings", Width = 1 })
sB:Slider({ Title = "Buffer", Min = 0, Max = 100, Default = 50 })
sB:Button({
	Title = "Back to Alpha",
	Callback = function()
		RelayRoute:Navigate("Node Alpha")
	end,
})
```

---

## `Route` 메서드 전체

| Method | Description |
| :--- | :--- |
| `route:Section(secOpts)` | 이 라우트 안에 새 `Section` 카드 생성 |
| `route:Route(subOpts)` | 중첩 하위 `Route` 생성 (상단 알약 서브바 자동 활성화) |
| `route:Navigate(target)` | 하위 `Route` 전환 (`Route` 객체 또는 `Title` 문자열) |
| `route:SetGridLayout(layoutMap, animate?)` | 12-Column Grid 레이아웃을 런타임에 교체 (`animate` 기본 `true`) |
| `route:SetAlignRows(enabled)` | `AlignRows` / 메이슨리 모드 전환 |
| `route:SetAlign(hAlign, vAlign)` | 가로/세로 정렬 실시간 변경 |
| `route:SetNoSlide(enabled)` | 라우트 내 모든 섹션의 `NoSlide` 상태 일괄 변경 |
