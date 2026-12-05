# Charts, Notifications & Window API

---

## Charts (`BarChart`, `DonutChart`, `LineChart`)

세 차트 모두 동일한 데이터 배열 형식을 받으며, 마우스 호버 시 정확한 수치와 백분율(%) 툴팁을 띄우고 `:SetData(newData)`로 실시간 애니메이션 갱신을 지원합니다.

```lua
local data = {
	{ Label = "Jan", Value = 120, Color = Color3.fromRGB(0, 122, 255) },
	{ Label = "Feb", Value = 175, Color = Color3.fromRGB(255, 149, 0) },
	{ Label = "Mar", Value = 240, Color = Color3.fromRGB(52, 199, 89) },
}

local bar = sec:BarChart({
	Title = "Monthly Throughput",
	Subtitle = "Hover bars",
	Height = 122,
	Data = data,
})

local donut = sec:DonutChart({
	Title = "Resource Share",
	Subtitle = "Hover ring or legend",
	Size = 104,
	Thickness = 18,
	Data = data,
})

local line = sec:LineChart({
	Title = "Frame Pacing",
	Subtitle = "0-baseline telemetry",
	Height = 96,
	Color = Color3.fromRGB(52, 199, 89),
	Data = data,
})

bar:SetData(newData)
donut:SetData(newData)
line:SetData(newData)
```

---

## Notifications (`Win:Notify`)

두 가지 표시 모드와 동일 ID/제목 기반 스팸 병합을 기본 내장하고 있습니다.

- **`Mode = "Stack"`** *(기본)*: 새 알림이 아래에 쌓이고 기존 알림을 위로 밀어 올립니다.
- **`Mode = "Overlap"`**: 우하단 덱 형태로 겹쳐 표시됩니다.
- **`MaxDuplicates`** *(기본 `3`)*: 동일 `Id`(또는 `Title`) 알림이 지정 횟수 이상 연속 발생하면 카드 1개로 병합해 `×N` 배지 카운터와 내용만 제자리 갱신합니다.

```lua
Win:Notify({
	Id = "fps_live",
	Title = "FPS Monitor",
	Message = "144 FPS",
	Icon = "activity",
	Mode = "Stack",
	Duration = 3.5,
	MaxDuplicates = 3,
	Color = Color3.fromRGB(52, 199, 89),
})

Win:ClearNotifications()
```

---

## Window & Theme API

### `N51va:Window(opts)`

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"N51va"` | 창 상단 메인 제목 |
| `Subtitle` | `string` | `nil` | 제목 아래 소제목 |
| `Version` | `string` | `nil` | 제목 옆 버전 배지 |
| `Logo` | `string` | `"hexagon"` | 좌상단 Lucide 아이콘 이름 |
| `Search` | `boolean` | `true` | 상단 실시간 검색바 및 `Ctrl+F` 포커스 단축키 활성화 |
| `Size` | `UDim2` | `UDim2.fromOffset(760, 520)` | 초기 창 크기 (우하단 드래그 리사이즈 가능) |
| `Position` | `UDim2` | `UDim2.fromScale(0.5, 0.5)` | 초기 창 위치 |
| `ToggleKey` | `Enum.KeyCode` | `Enum.KeyCode.RightControl` | 창 표시/숨김 단축키 |
| `User` | `boolean` | `true` | 좌하단 `LocalPlayer` 아바타/닉네임 푸터 표시 |
| `AlignRows` | `boolean` | `true` | 기본 행 높이 맞춤 여부 (Route/Tab별로 재정의 가능) |
| `Theme` | `table` | `N51va.DefaultTheme` | 테마 색상/폰트/라운드(`CornerRadius = 10`) 오버라이드 |

### Window 제어 메서드

| Method | Description |
| :--- | :--- |
| `Win:Show()` / `Win:Hide()` / `Win:ToggleVisibility()` | 창 표시/숨김 (`Hide()` 시 드래그 가능한 복구 알약 표시) |
| `Win:SetVisible(bool)` / `Win:Close()` / `Win:Destroy()` | 표시 여부 직접 지정 또는 UI 완전 파기 |
| `Win:SetTitle(s)` / `Win:SetSubtitle(s)` / `Win:SetVersion(s)` | 헤더 텍스트 및 버전 배지 실시간 수정 |
| `Win:SetAccent(color)` | 강조 색상(Accent + TrackOn) 실시간 변경 |
| `Win:SetTextColor(primary, secondary?, muted?)` | 전체 텍스트 색상 실시간 변경 |
| `Win:SetTheme(overrides)` | `DefaultTheme` 토큰 일괄 변경 |
| `Win.Flags` | `Flag`가 지정된 모든 컨트롤의 현재 값 맵 |
