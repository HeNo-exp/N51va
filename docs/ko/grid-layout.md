# 12-Column Grid 레이아웃 완전 정복

**12-Column Grid**는 대시보드나 복잡한 설정 화면에서 각 카드의 **시작 열(`x`), 시작 행(`y`), 열 너비(`w`), 행 높이(`h`)** 를 12열 그리드 단위로 자유롭게 배치하고, 런타임에 프리셋을 통째로 스왑할 수 있는 레이아웃 시스템입니다.

![기본 12-Column Bento Grid 배치](./assets/showcase-bento.png)

*`route:SetGridLayout(gridSwapped, true)` 호출로 실시간 재배열한 모습:*

![스왑된 12-Column Bento Grid 배치](./assets/grid-bento.png)

---

## 왜 12-Column Grid를 쓰나요?

- `12`는 `2`, `3`, `4`, `6`으로 모두 나누어떨어지기 때문에 **3열 KPI (`w=4`), 2열 (`w=6`), 비대칭 Bento (`w=7` + `w=5`, `w=4` + `w=8`)** 를 한 페이지 안에서 자유롭게 섞을 수 있습니다.
- 모든 카드가 정확한 그리드 좌표와 간격(`Gap`)을 공유하므로 카드 경계선이 어긋나지 않습니다.

---

## 기본 사용법 (맵 방식 vs 인라인 방식)

### 방법 1: `Route.Grid` + `Section.Id` 매핑 (가장 추천)

레이아웃 테이블을 따로 분리해 두면 나중에 `SetGridLayout()`으로 한 줄에 프리셋 전환이 가능합니다.

```lua
local gridDefault = {
	Columns = 12,   -- 전체 열 수 (기본 12)
	RowHeight = 29, -- 1행 단위 높이(px, 기본 34)
	Gap = 10,       -- 카드 사이 간격(px, 기본 10)
	Layout = {
		kpiTargets = { x = 0, y = 0, w = 4, h = 3 },
		kpiPlayers = { x = 4, y = 0, w = 4, h = 3 },
		kpiPerf    = { x = 8, y = 0, w = 4, h = 3 },
		telemetry  = { x = 0, y = 3, w = 7, h = 5 },
		targets    = { x = 7, y = 3, w = 5, h = 5 },
		switches   = { x = 0, y = 8, w = 4, h = 5 },
		fps        = { x = 4, y = 8, w = 8, h = 5 },
	},
}

local DashRoute = DashTab:Route({
	Title = "Telemetry Bento",
	Icon = "layout-grid",
	Grid = gridDefault,
})

-- Section의 Id가 Layout 테이블의 키와 연결됩니다.
local secTelemetry = DashRoute:Section({ Id = "telemetry" })
local secTargets   = DashRoute:Section({ Id = "targets" })
```

> **Note:** `Layout` 서브테이블 대신 `Grid = { telemetry = { x = 0, y = 0, w = 7, h = 4 }, ... }` 처럼 바로 키를 적는 축약형도 지원합니다. 단, `Columns`, `RowHeight`, `Gap`을 함께 커스터마이징하려면 `Layout = { ... }` 안에 넣는 것이 깔끔합니다.

### 방법 2: `Section.Grid` 인라인 직접 지정

```lua
local route = DashTab:Route({ Title = "Inline Grid", Grid = true })

local left  = route:Section({ Title = "Left",  Grid = { x = 0, y = 0, w = 7, h = 5 } })
local right = route:Section({ Title = "Right", Grid = { x = 7, y = 0, w = 5, h = 5 } })
```

---

## 좌표 계산 및 정렬 규칙

### 1) 픽셀 크기 계산식

- `colW = (사용가능폭 - (Columns - 1) * Gap) / Columns`
- 카드 X 위치: `x * (colW + Gap)`
- 카드 너비: `w * colW + (w - 1) * Gap`
- 카드 Y 위치: `y * (RowHeight + Gap)`
- 카드 높이: `h * RowHeight + (h - 1) * Gap`

예시로 `RowHeight = 29`, `Gap = 10`일 때:
- `h = 3`: `3 * 29 + 2 * 10 = 107px` (KPI `Stat` 카드에 딱 맞는 높이)
- `h = 5`: `5 * 29 + 4 * 10 = 185px` (차트 카드 / 3~4개 토글 카드에 적당한 높이)

### 2) 동일 `y` 값일 때의 정렬 규칙

같은 `y` 값을 가진 카드들은 **`y` 오름차순 → 같은 `y`면 코드에 선언된 순서(`_declOrder`)** 대로 정렬됩니다.

- **`x`를 명시하면**: 지정한 열(`0 ~ Columns - w`) 위치에 배치됩니다.
- **`x`를 생략하면**: 해당 `y` 행의 현재 커서(`rowCursorX[y]`, 기본 `0`)에 먼저 선언된 순서대로 왼쪽부터 이어 붙습니다.

```lua
-- x를 생략해도 같은 y=0에 먼저 적힌 순서대로 0~3, 4~7, 8~11 열에 배치됩니다.
local autoX = {
	Columns = 12,
	RowHeight = 29,
	Gap = 10,
	Layout = {
		kpi1 = { y = 0, w = 4, h = 3 },
		kpi2 = { y = 0, w = 4, h = 3 },
		kpi3 = { y = 0, w = 4, h = 3 },
	},
}
```

### 3) 콘텐츠가 `h`보다 넘칠 때

지정된 `h` 픽셀 높이보다 카드 안의 컨트롤 높이가 크면 해당 카드만 내부 세로 스크롤(`ScrollingEnabled = true`, 2px 스크롤바)이 자동으로 활성화되므로 UI가 절대 깨지지 않습니다.

---

## 런타임 Grid 재배열 (`SetGridLayout` & `SetGrid`)

버튼 클릭이나 상태 변화에 따라 화면 전체 카드 배치를 부드럽게 스왑할 수 있습니다.

```lua
local gridSwapped = {
	Columns = 12,
	RowHeight = 29,
	Gap = 10,
	Layout = {
		kpiPerf    = { x = 0, y = 0, w = 4, h = 3 },
		kpiTargets = { x = 4, y = 0, w = 4, h = 3 },
		kpiPlayers = { x = 8, y = 0, w = 4, h = 3 },
		targets    = { x = 0, y = 3, w = 5, h = 5 },
		telemetry  = { x = 5, y = 3, w = 7, h = 5 },
		fps        = { x = 0, y = 8, w = 8, h = 5 },
		switches   = { x = 8, y = 8, w = 4, h = 5 },
	},
}

local isSwapped = false
secFps:Button({
	Title = "Swap 12-Col Grid",
	Callback = function()
		isSwapped = not isSwapped
		-- 두 번째 인자 true: TWEEN_SMOOTH 트윈 애니메이션 적용 (생략 시 기본 true)
		DashRoute:SetGridLayout(isSwapped and gridSwapped or gridDefault, true)
	end,
})

-- 단일 카드만 12열 전체 폭으로 확장하고 싶을 때:
secTelemetry:SetGrid({ x = 0, y = 3, w = 12, h = 6 }, true)
```

> **Tip:** `Route`에 중첩 `route:Route()` 서브바가 없을 때만 12-Column Grid 모드가 적용됩니다. Grid 대시보드는 반드시 말단 `Route` (서브라우트가 없는 라우트) 또는 `Tab`에 적용하세요.
