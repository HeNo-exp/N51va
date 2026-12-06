# 차트 3종 (BarChart / DonutChart / LineChart)

세 차트 모두 **공통 `Data` 형식**을 사용하며, 마우스를 올리면 정확한 값과 백분율(`%`) 툴팁 + 상단 값 배지를 띄우고 `:SetData(newData)` 호출 시 실시간으로 차트를 다시 그립니다.

![BarChart, DonutChart & LineChart 통합 화면](./assets/showcase-bento.png)

---

## 공통 데이터 형식 (`Data`)

### 방식 1: 항목별 테이블 배열 (권장)

```lua
local data = {
	{ Label = "Inmates", Value = 10, Color = Color3.fromRGB(255, 149, 0) },
	{ Label = "Guards",  Value = 6,  Color = Color3.fromRGB(0, 122, 255) },
	{ Label = "Crims",   Value = 3,  Color = Color3.fromRGB(255, 59, 48) },
	{ Label = "Neutral", Value = 1,  Color = Color3.fromRGB(142, 142, 147) },
}
```

### 방식 2: 숫자 배열 + `Labels`

```lua
sec:LineChart({
	Title = "FPS History",
	Labels = { "T-5", "T-4", "T-3", "T-2", "T-1", "Now" },
	Data = { 58, 60, 59, 60, 60, 60 },
})
```

---

## 1) `BarChart` (막대 그래프)

각 막대 위에 수치가 표시되며, 값이 `0`이어도 얇은 바닥선으로 유지되어 시인성이 깨지지 않습니다.

```lua
local bar = sec:BarChart({
	Title = "Live Server Telemetry",
	Subtitle = "Total players by team",
	Height = 130, -- 기본 170
	Data = {
		{ Label = "Inmates", Value = 10, Color = Color3.fromRGB(255, 149, 0) },
		{ Label = "Guards",  Value = 6,  Color = Color3.fromRGB(0, 122, 255) },
		{ Label = "Crims",   Value = 3,  Color = Color3.fromRGB(255, 59, 48) },
		{ Label = "Neutral", Value = 1,  Color = Color3.fromRGB(142, 142, 147) },
	},
})

-- 실시간 갱신
bar:SetData(newData)
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `nil` | 차트 제목 |
| `Subtitle` | `string` | `nil` | 제목 아래 소제목 |
| `Height` | `number` | `170` | 플롯 박스 높이(px) |
| `Labels` | `string[]` | `nil` | `Data`를 숫자 배열로 넘겼을 때 사용할 X축 라벨 |
| `Data` | `table` | `{}` | 항목 배열 |

---

## 2) `DonutChart` (도넛 그래프)

중앙 합계 숫자가 자동 계산되며, 고리(Ring) 조각이나 우측 범례(Legend)에 마우스를 올리면 해당 항목의 정확한 값과 비율(%)을 보여줍니다.

```lua
local donut = sec:DonutChart({
	Title = "Target Breakdown",
	Subtitle = "Hover ring or legend",
	Size = 104,      -- 원형 지름 px (기본 140)
	Thickness = 18,  -- 도넛 링 두께 px (기본 24)
	Data = {
		{ Label = "Targets", Value = 9, Color = Color3.fromRGB(52, 199, 89) },
		{ Label = "Allies",  Value = 5, Color = Color3.fromRGB(0, 122, 255) },
		{ Label = "Shield",  Value = 2, Color = Color3.fromRGB(175, 82, 222) },
	},
})

donut:SetData(newData)
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` / `Subtitle` | `string` | `nil` | 차트 헤더 및 설명 |
| `Size` | `number` | `140` | 도넛 원형 지름(px) |
| `Thickness` | `number` | `24` | 링 두께(px) |
| `Labels` / `Data` | `table` | `{}` | 차트 데이터 |

---

## 3) `LineChart` (선 그래프)

기본 Y축 하한(`Min = 0`) 기준선을 지원해 FPS나 레이턴시 추이를 왜곡 없이 평탄하게 비교할 수 있습니다. 각 데이터 포인트에 마우스를 올리면 툴팁이 표시됩니다.

```lua
local line = sec:LineChart({
	Title = "Client Frame Pacing",
	Subtitle = "0-baseline telemetry",
	Height = 82,                       -- 기본 155
	Min = 0,                           -- Y축 최소값 (기본 0)
	Max = 120,                         -- Y축 최대값 (생략 시 maxValue * 1.25 자동)
	Color = Color3.fromRGB(0, 122, 255), -- 기본 파랑
	Data = {
		{ Label = "T-5", Value = 59 },
		{ Label = "T-4", Value = 60 },
		{ Label = "T-3", Value = 58 },
		{ Label = "T-2", Value = 60 },
		{ Label = "T-1", Value = 60 },
		{ Label = "Now", Value = 60 },
	},
})

line:SetData(newData)
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` / `Subtitle` | `string` | `nil` | 차트 헤더 및 설명 |
| `Height` | `number` | `155` | 플롯 영역 높이(px) |
| `Min` | `number` | `0` | Y축 최소 기준선 |
| `Max` | `number` | `maxV * 1.25` | Y축 최대값 (생략 시 데이터 최대치 + 25% 여유) |
| `Color` | `Color3` | `rgb(0, 122, 255)` | 선과 포인트 기본 색상 |
| `Labels` / `Data` | `table` | `{}` | 시계열 데이터 |
