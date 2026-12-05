# Components & Controls

`Section`과 `Card` 모두 아래의 모든 컴포넌트 메서드를 동일하게 제공합니다. `Flag` 옵션을 주면 값이 바뀔 때마다 `Win.Flags[flag]`가 자동 동기화됩니다.

---

## `Stat` (Orbit KPI 위젯)

대시보드 카드에서 큰 지표 수치와 증감 델타를 표시할 때 사용합니다.

```lua
local stat = sec:Stat({
	Title = "Workspace Activity",
	Value = "128",
	ValueSize = 26,
	ValueColor = Color3.fromRGB(244, 244, 245),
	Delta = "+12% vs last cycle",
	DeltaColor = Color3.fromRGB(52, 199, 89),
})

stat:SetValue("142", "+18% now", Color3.fromRGB(52, 199, 89))
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Metric"` | 상단 지표 제목 |
| `Value` | `string \| number` | `"0"` | 강조 표시할 메인 수치 |
| `ValueSize` | `number` | `26` | 메인 수치 폰트 크기 |
| `ValueColor` | `Color3` | `Theme.TextPrimary` | 메인 수치 색상 |
| `Delta` | `string` | `nil` | 하단 보조 설명 / 증감 텍스트 |
| `DeltaColor` | `Color3` | `rgb(52, 199, 89)` | 하단 델타 텍스트 색상 |

---

## `Heading`, `Subheading` & `Card`

```lua
sec:Heading({ Text = "Telemetry", Size = 18 })
sec:Subheading({ Text = "Updated every frame", Size = 11 })

local card = sec:Card({
	Title = "Grouped Settings",
	Description = "Nested card container",
	MainIcon = { Icon = "layers", Size = 56, Opacity = 0.14, Position = "BottomRight" },
})
card:SetMainIcon({ Icon = "sliders", Opacity = 0.18 })
```

---

## `Button` & `ButtonRow`

`Button`과 `ButtonRow`는 세 가지 스타일(`"Primary"`, `"Secondary"` 기본, `"Danger"` / `"Destructive"`)을 지원합니다.

```lua
sec:Button({
	Title = "Reset Defaults",
	Style = "Danger",
	Callback = function()
		print("Reset!")
	end,
})

sec:ButtonRow({
	{ Title = "Apply", Style = "Primary", Callback = function() end },
	{ Title = "Swap Grid", Style = "Secondary", Callback = function() end },
	{ Title = "Copy", Style = "Secondary", Callback = function() end },
})
```

---

## `Toggle`

```lua
local t = sec:Toggle({
	Title = "Silent Aim",
	Icon = "crosshair",
	Default = false,
	Flag = "SilentAim",
	Callback = function(enabled) end,
})
t:Set(true)
local current = t:Get()
```

---

## `Slider`

슬라이더 바를 드래그할 수 있을 뿐 아니라, **우측 수치 박스를 클릭해 숫자를 직접 타이핑(Enter 확정)** 할 수 있습니다.

```lua
local s = sec:Slider({
	Title = "Aim FOV",
	Icon = "circle-dot",
	Min = 10,
	Max = 500,
	Default = 150,
	Step = 1,
	Decimals = 0,
	Suffix = " px",
	Flag = "FOV",
	Callback = function(val) end,
})
s:Set(220)
```

---

## `Stepper`

`-` / `+` 버튼과 수치 표시 박스로 `Step` 단위 정밀 조절을 제공합니다.

```lua
local st = sec:Stepper({
	Title = "Fire Rate Step",
	Min = 0.05,
	Max = 1.0,
	Default = 0.15,
	Step = 0.05,
	Decimals = 2,
	Flag = "FireStep",
	Callback = function(val) end,
})
st:SetStep(0.1)
```

---

## `Dropdown` & `Picker`

`Dropdown`은 팝업 목록을, `Picker`는 인라인 칩 버튼 목록을 제공합니다. 두 컴포넌트 모두 `Multi = true`와 `Multis` 상한 제한을 지원합니다.

`Dropdown`은 우측에 **인라인 액션 아이콘 버튼(`ActionIcon` + `ActionCallback`)** 을 붙일 수 있습니다.

```lua
local dd = sec:Dropdown({
	Title = "Target Hitbox",
	Options = { "Head", "Neck", "UpperTorso", "HumanoidRootPart" },
	Default = "Neck",
	ActionIcon = "rotate-ccw",
	ActionCallback = function()
		dd:Set("Neck")
	end,
})

local multi = sec:Picker({
	Title = "Target Teams (Max 3)",
	Options = { "Inmates", "Guards", "Criminals", "Neutral" },
	Multi = true,
	Multis = 3,
	Default = { "Inmates", "Criminals" },
})
```

공통 메서드: `:Set(valueOrTable)`, `:Get()`, `:SetOptions(newOptions)`

---

## `ColorPicker`

`"RGB"` 및 `"HEX"` 표기 전환을 지원하며, HSV 스펙트럼/Hue/HEX 직접 입력 팝업을 제공합니다.

```lua
sec:ColorPicker({
	Title = "FOV Color",
	Default = Color3.fromRGB(0, 122, 255),
	Format = "HEX", -- "RGB" | "HEX"
	Callback = function(col) end,
})
```

메서드: `:Set(Color3)`, `:Get()`, `:SetFormat("RGB" | "HEX")`

---

## `Keybind`

키보드 키(`Enum.KeyCode`) 및 마우스 버튼(`Enum.UserInputType`) 바인딩을 지원합니다.

```lua
sec:Keybind({
	Title = "Toggle Bind",
	Default = Enum.KeyCode.F6,
	Callback = function(newKey) end,
	OnTrigger = function(key) end, -- 바인딩된 키가 눌릴 때마다 호출
})
```
