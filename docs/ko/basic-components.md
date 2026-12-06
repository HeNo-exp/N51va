# 텍스트, KPI Stat, Card & 버튼

`Section`과 `Card` 모두 아래의 컴포넌트를 동일하게 호출할 수 있으며, 생성된 모든 항목은 상단 검색(`Search`) 인덱스에 자동 등록됩니다.

![KPI Stat 카드 + MainIcon 워터마크 및 ButtonRow](./assets/showcase-bento.png)

---

## `Heading` & `Subheading`

섹션이나 카드 내부에 크고 작은 제목 문구를 넣을 때 사용합니다.

```lua
local h = sec:Heading({
	Text = "Realtime Telemetry",
	Size = 18,
	Color = Color3.fromRGB(244, 244, 245), -- 생략 시 테마 TextPrimary 자동 연동
	Align = "Left", -- "Left" | "Center" | "Right"
})

local sub = sec:Subheading({
	Text = "Updated every frame",
	Size = 11,
	Color = Color3.fromRGB(154, 154, 166), -- 생략 시 테마 TextMuted 자동 연동
	Align = "Left",
})

-- 런타임 변경
h:SetText("Live Metrics")
h:SetSize(20)
h:SetColor(Color3.fromRGB(0, 122, 255))
sub:SetText("Connected to server")
```

| Option | Type | Default (`Heading` / `Subheading`) | Description |
| :--- | :--- | :--- | :--- |
| `Text` | `string` | `"Heading"` / `"Subheading"` | 표시할 텍스트 |
| `Size` | `number` | `18` / `12` | 폰트 크기(px) |
| `Color` | `Color3` | `Theme.TextPrimary` / `Theme.TextMuted` | 커스텀 색상 (미지정 시 테마 자동 추적) |
| `Align` | `string` | `"Left"` | `"Left" \| "Center" \| "Right"` |

반환 메서드: `:SetText(text)`, `:SetSize(size)`, `:SetColor(color)`

---

## `Stat` (Orbit 스타일 KPI 위젯)

대시보드 카드 상단에 대형 수치와 증감(델타) 라벨을 표시하는 KPI 위젯입니다. 우측 배경에 `MainIcon`을 함께 넣으면 Orbit 스타일 대시보드 카드가 완성됩니다.

```lua
local kpiSec = route:Section({
	Id = "kpiTargets",
	MainIcon = { Icon = "crosshair", Size = 84, Opacity = 0.16, Color = Color3.fromRGB(0, 122, 255), Position = "Right" },
})

local stat = kpiSec:Stat({
	Title = "Eligible Targets",
	Value = "9",
	ValueSize = 26,
	ValueColor = Color3.fromRGB(244, 244, 245),
	Delta = "64% of opponents lockable",
	DeltaColor = Color3.fromRGB(52, 199, 89),
})

-- 실시간 값, 델타 문구, 델타 색상 갱신 (2~3번째 인자는 생략 가능)
stat:SetValue("12", "75% lockable", Color3.fromRGB(0, 122, 255))
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Metric"` | 상단 소제목 (우측 `MainIcon` 영역 `-60px` 확보) |
| `Value` | `string \| number` | `"0"` | 굵은 메인 수치 |
| `ValueSize` | `number` | `26` | 메인 수치 폰트 크기 |
| `ValueColor` | `Color3` | `Theme.TextPrimary` | 수치 색상 (미지정 시 테마 자동 연동) |
| `Delta` | `string` | `nil` | 하단 보조 설명 / 증감 텍스트 (없으면 자동 숨김) |
| `DeltaColor` | `Color3` | `rgb(52, 199, 89)` | 하단 델타 텍스트 색상 |

---

## `Card` (중첩 그룹 카드)

`Section` 안에서 관련 설정들을 깔끔한 서브카드로 묶습니다. `Card` 자체도 `MainIcon`과 모든 컨트롤 생성 메서드를 지원합니다.

```lua
local card = sec:Card({
	Title = "Visual Checks",
	Description = "Target visibility & protection filters",
	MainIcon = { Icon = "shield", Size = 56, Opacity = 0.12, Position = "BottomRight" },
})

card:Toggle({ Title = "Wall Check", Icon = "eye", Default = true })
card:SetMainIcon({ Icon = "shield-check", Opacity = 0.16, Position = "BottomRight" })
```

---

## `Button` & `ButtonRow`

클릭 시 살짝 눌리는 스프링 스케일 애니메이션과 스타일 프리셋 3종(`"Primary"`, `"Secondary"`, `"Danger"`/`"Destructive"`)을 지원합니다.

### 단일 버튼 (`Button`)

```lua
local btn = sec:Button({
	Title = "Apply Config", -- Text 별칭도 지원
	Style = "Primary",      -- "Primary" | "Secondary" (기본) | "Danger"
	TextColor = nil,        -- 선택적 커스텀 텍스트 색상
	Callback = function()
		Win:Notify({ Title = "Applied", Message = "Settings saved." })
	end,
})

btn:SetText("Applied!")
-- btn.Instance 로 TextButton 접근 가능
```

### 가로 다열 버튼 (`ButtonRow`)

여러 버튼을 한 줄에 균등 분할 배치할 때 사용합니다. 대시보드 하단 액션바나 확인/취소/리셋 조합에 적합합니다.

```lua
sec:ButtonRow({
	{ Title = "Refresh Telemetry", Style = "Primary",   Callback = function() refresh() end },
	{ Title = "Swap 12-Col Grid",  Style = "Secondary", Callback = function() swapGrid() end },
	{ Title = "Reset All",         Style = "Danger",    Callback = function() resetAll() end },
})
```
