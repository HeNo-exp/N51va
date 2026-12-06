# 입력 컨트롤 (Toggle / Slider / Stepper / Keybind)

모든 입력 컨트롤은 `Flag` 지정 시 초기값과 변경값이 `Win.Flags[Flag]`에 자동 저장됩니다.

![Toggle, Slider 및 Keybind 컨트롤 예시](./assets/elements-gunmods.png)

---

## `Toggle` (온/오프 스위치)

좌측 아이콘(선택) + 제목 + 우측 슬라이딩 스위치로 구성됩니다. `Theme.TrackOn` 밝기에 따라 동그란 썸(`Thumb`) 색상의 대비를 자동 보정합니다.

```lua
local t = sec:Toggle({
	Title = "Silent Aim",
	Icon = "crosshair", -- 선택 사항
	Default = false,
	Flag = "SilentAim",
	TextColor = nil,    -- 선택 사항
	Callback = function(enabled)
		print("Silent Aim:", enabled)
	end,
})

t:Set(true)          -- 값 변경 + UI 애니메이션 + Callback 실행
local on = t:Get()   -- 현재 boolean 반환
```

---

## `Slider` (슬라이더 + 숫자 직접 입력)

바를 드래그해 조절할 수 있을 뿐 아니라, **우측 수치 박스(`TextBox`)를 클릭해 원하는 숫자를 직접 타이핑(Enter 또는 포커스 해제 시 적용)** 할 수 있습니다. 입력된 값은 자동으로 `Min ~ Max` 및 `Step` 단위에 맞춰 스냅됩니다.

```lua
local fovSlider = sec:Slider({
	Title = "Aim FOV",
	Icon = "circle-dot", -- 기본 "sliders-horizontal"
	Min = 10,
	Max = 500,
	Default = 150,
	Step = 5,            -- 생략 시 연속 스텝
	Decimals = 0,        -- 생략 시 Step < 1 이면 2, 아니면 0
	Suffix = " px",      -- 숫자 뒤에 붙는 단위
	Flag = "AimFOV",
	Callback = function(value)
		print("FOV:", value)
	end,
})

fovSlider:Set(240)
local v = fovSlider:Get()
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Slider"` | 슬라이더 이름 |
| `Icon` | `string` | `"sliders-horizontal"` | 좌측 13px Lucide 아이콘 |
| `Min` / `Max` | `number` | `0` / `100` | 최소/최대 허용 범위 |
| `Default` | `number` | `Min` | 초기값 |
| `Step` | `number` | `nil` | 스냅 간격 (예: `0.1`, `5`) |
| `Decimals` | `number` | `0` 또는 `2` | 표시 소수점 자릿수 |
| `Suffix` | `string` | `""` | 수치 뒤 단위 표시 (예: `" px"`, `"%"`, `" ms"`) |
| `Flag` | `string` | `nil` | `Win.Flags[Flag]` 저장 키 |
| `Callback` | `function(val)` | `nil` | 값 변경 시 실행되는 콜백 |

---

## `Stepper` (`-` / `+` 증감 조절기)

정확한 `Step` 단위로 수치를 올리거나 내릴 때 사용합니다. 런타임에 `:SetStep()`으로 증감폭 자체를 바꿀 수 있습니다.

```lua
local stepCtrl = sec:Stepper({
	Title = "Bullet Delay",
	Min = 0.00,
	Max = 1.00,
	Default = 0.05,
	Step = 0.05,
	Decimals = 2,
	Flag = "BulletDelay",
	Callback = function(val)
		print("Delay:", val)
	end,
})

stepCtrl:Set(0.15)
stepCtrl:SetStep(0.01) -- - / + 클릭 증감 단위 실시간 변경
local current = stepCtrl:Get()
```

---

## `Keybind` (키보드 & 마우스 단축키 바인더)

버튼을 클릭하면 `...` 대기 상태로 바뀌며, 키보드 키나 마우스 버튼(`MouseButton2` 우클릭, `MouseButton3` 휠클릭)을 누르면 즉시 바인딩됩니다. 대기 중 **`Esc` 또는 `Backspace`** 를 누르면 바인딩이 해제(`nil`)됩니다.

- **`Callback(newKey)`**: 사용자가 바인딩 **키 자체를 변경했을 때** 호출
- **`OnPress(key)`**: 실제 게임 플레이 중 바인딩된 키가 **눌렸을 때(트리거)** 호출 (`gameProcessedEvent == false`일 때)

```lua
local bind = sec:Keybind({
	Title = "Aim Hold Key",
	Default = Enum.UserInputType.MouseButton2, -- 또는 Enum.KeyCode.F
	Flag = "AimKey",
	Callback = function(newKey)
		print("Key rebound to:", newKey)
	end,
	OnPress = function(key)
		print("Key triggered!", key)
	end,
})

bind:Set(Enum.KeyCode.E)
local k = bind:Get() -- Enum.KeyCode | Enum.UserInputType | nil
```
