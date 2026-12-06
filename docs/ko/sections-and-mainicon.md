# Section, Card & 거대 MainIcon 워터마크

`Section`은 페이지 안의 메인 카드이며, `Card`는 `Section` 안에 소그룹을 한 번 더 묶을 때 사용하는 서브카드입니다. 둘 다 동일한 컨트롤 생성 메서드(`Toggle`, `Slider`, `Stat`, `BarChart` 등)와 **`MainIcon` 워터마크**를 지원합니다.

![70% + 30% 섹션 비율과 중첩 Card + MainIcon 워터마크](./assets/cards-masonry.png)

---

## `Section` 옵션 및 레이아웃 모드 3종

### 1) `Grid` 미사용 시 너비 지정 (`Width`)

`Grid`를 쓰지 않는 일반 라우트/탭에서는 `Section`의 `Width`를 세 가지 방식으로 지정할 수 있습니다.

| `Width` 입력 예시 | 동작 |
| :--- | :--- |
| `Width = "70%"` | 부모 폭의 70% (10% ~ 100% 클램프) |
| `Width = 0.5` | 0 ~ 1 비율 (`0.5` = 50%, `1` = 100%) |
| `Width = 320` 또는 `"320"` | 고정 픽셀 320px |
| 생략 (`nil`) | 100% 전체 너비 |

> **Tip:** `70%` 섹션 + `30%` 섹션을 나란히 두면 정확히 한 줄(100%)에 나란히 배치됩니다.

### 2) `AlignRows` vs `Masonry`

- **`AlignRows = true` *(기본값)***: 같은 가로 행에 배치된 카드들의 높이를 행에서 가장 큰 카드에 맞춰 바닥을 일자로 맞춥니다.
- **`AlignRows = false`**: 높이가 다른 카드들을 빈 공간 위로 밀어 넣는 **스카이라인 메이슨리(Masonry)** 패킹을 사용합니다.

```lua
local MasonryRoute = Tab:Route({
	Title = "Masonry",
	AlignRows = false, -- 빈 공간 자동 패킹 활성화
})
```

### 3) `Section` 전체 옵션 & 메서드

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `nil` | 카드 좌상단 제목 (검색 기능에 인덱싱됨) |
| `Id` / `Name` / `Key` | `string` | `nil` | 12-Column Grid 매핑 ID |
| `Grid` | `table` | `nil` | `{ x, y, w, h }` 인라인 Grid 좌표/크기 |
| `MainIcon` | `string \| table` | `nil` | 배경 대형 워터마크 아이콘 설정 |
| `Width` | `string \| number` | `"100%"` | 비-Grid 모드 섹션 너비 |
| `Height` | `number` | `nil` | 비-Grid 모드 고정 높이(px) |
| `NoSlide` | `boolean` | 상속 | `true` 시 고정 높이 대신 내용만큼 자동 확장 |
| `Align` | `string` | `"Left"` | `"Left" \| "Center" \| "Right"` |
| `VerticalAlign` | `string` | `"Top"` | `"Top" \| "Center" \| "Bottom"` |

| Method | Description |
| :--- | :--- |
| `sec:SetMainIcon(iconOpts)` | 배경 `MainIcon` 실시간 교체 (`nil` 전달 시 제거) |
| `sec:SetGrid(spec, animate?)` | 해당 섹션의 Grid `{ x, y, w, h }` 실시간 변경 |
| `sec:SetAlign(hAlign, vAlign)` | 내부 정렬 실시간 변경 |
| `sec:SetNoSlide(enabled)` | 섹션 스크롤/자동확장 모드 전환 |
| `sec.Frame` | 실제 Roblox `Frame` 인스턴스 참조 |

---

## 거대 `MainIcon` 워터마크

Orbit 스타일 대시보드처럼 카드 배경 우측이나 코너에 **거대한 Lucide 아이콘 워터마크**를 넣을 수 있습니다. 카드의 라운드(`CornerRadius = 10`) 안쪽에 자동 클리핑(`ZIndex = 0`)되므로 글씨나 컨트롤을 절대 가리지 않습니다.

### 간단 지정 (문자열)

```lua
local sec = route:Section({
	Title = "Quick Switches",
	MainIcon = "zap", -- 기본 크기 68px, Opacity 0.16, 오른쪽 중앙 배치
})
```

### 상세 지정 (테이블)

```lua
local kpiSec = route:Section({
	Id = "kpiTargets",
	MainIcon = {
		Icon = "crosshair",                   -- Lucide 아이콘 이름 또는 rbxassetid://
		Size = 84,                            -- px 크기 (48px 초과는 256px 고해상도 아틀라스 사용)
		Opacity = 0.16,                       -- 0 ~ 1 가시 불투명도 (또는 Transparency 직접 지정)
		Color = Color3.fromRGB(0, 122, 255),  -- 미지정 시 현재 테마 TextMuted 색상 자동 추적
		Position = "Right",                   -- "Right" | "BottomRight" | "TopRight" | UDim2
		Offset = Vector2.new(-10, 0),         -- 기준 모서리에서의 여백 (X, Y px)
	},
})

-- 런타임에 아이콘 / 색상 / 투명도 변경
kpiSec:SetMainIcon({
	Icon = "shield-check",
	Size = 86,
	Opacity = 0.20,
	Color = Color3.fromRGB(52, 199, 89),
	Position = "Right",
})

-- 아이콘 제거
kpiSec:SetMainIcon(nil)
```

### `MainIcon` 옵션 상세표

| Field | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Icon` | `string` | `"activity"` | Lucide 아이콘명 또는 `rbxassetid://` 이미지 |
| `Size` | `number` | `68` | 아이콘 가로·세로 크기(px) |
| `Opacity` | `number` | `0.16` | 가시 불투명도 `0 ~ 1` (`ImageTransparency = 1 - Opacity`) |
| `Transparency` | `number` | `0.84` | `Opacity` 대신 Roblox `ImageTransparency`를 직접 지정할 때 사용 |
| `Color` | `Color3` | `Theme.TextMuted` | 아이콘 색상. **미지정 시 `SetTheme`/`SetTextColor` 호출에 자동 연동** |
| `Position` | `string \| UDim2` | `"Right"` | `"Right"`(우중), `"BottomRight"`(우하), `"TopRight"`(우상), 또는 직접 `UDim2` 좌표 |
| `Offset` | `Vector2` | `(-14, 0)` | 프리셋 위치에서 안쪽/바깥쪽으로 이동할 오프셋 (`BottomRight` 기본 Y는 `-8`, `TopRight`는 `8`) |
| `AnchorPoint` | `Vector2` | `(0.5, 0.5)` | `Position`에 직접 `UDim2`를 넘겼을 때 사용할 앵커 포인트 |

> **Tip:** KPI 카드에서는 `Opacity = 0.14 ~ 0.20` + 강조 컬러(`Color3`) 조합이 선명하고 예쁘며, 토글/차트 카드에서는 `Opacity = 0.05 ~ 0.08` + `Color` 생략(테마 회색) 조합이 텍스트 가독성을 해치지 않습니다.

---

## `Card` (섹션 내부 중첩 카드)

`Card`는 `Section` 안에서 관련 컨트롤을 한 번 더 구분할 때 쓰며, `MainIcon`과 `:SetMainIcon()`도 동일하게 지원합니다.

```lua
local card = sec:Card({
	Title = "Silent Aim Checks",
	Description = "Validation filters before locking target",
	MainIcon = {
		Icon = "shield",
		Size = 56,
		Opacity = 0.12,
		Position = "BottomRight",
		Offset = Vector2.new(-8, -6),
	},
})

card:Toggle({ Title = "Wall Check", Icon = "eye", Default = true })
card:Toggle({ Title = "ForceField Check", Icon = "shield-off", Default = true })
card:SetMainIcon({ Icon = "shield-check", Opacity = 0.16, Position = "BottomRight" })
```
