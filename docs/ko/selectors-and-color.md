# 선택 & 색상 컨트롤 (Dropdown / Picker / ColorPicker)

![Picker 칩, ColorPicker 및 ButtonRow 예시](./assets/settings-theme.png)

---

## `Dropdown` (드롭다운 목록 + 인라인 `ActionIcon`)

팝업으로 열리는 선택 메뉴입니다. **단일 선택**과 **최대 개수 제한 멀티 선택(`Multi = true`, `Multis = N`)** 을 모두 지원하며, 우측에 초기화 등 보조 동작을 위한 **인라인 아이콘 버튼(`ActionIcon` + `ActionCallback`)** 을 붙일 수 있습니다.

### 단일 선택 + 리셋 액션 버튼 예시

```lua
local hitboxDrop
hitboxDrop = sec:Dropdown({
	Title = "Target Hitbox",
	Icon = "target", -- 트리거 왼쪽 아이콘 (선택)
	Options = { "Head", "Neck", "UpperTorso", "HumanoidRootPart" },
	Default = "Neck",
	Flag = "Hitbox",
	ActionIcon = "rotate-ccw", -- 우측 32x32 정사각 액션 버튼
	ActionCallback = function()
		hitboxDrop:Set("Neck")
	end,
	Callback = function(selected)
		print("Selected:", selected) -- string | nil
	end,
})
```

### 멀티 선택 (`Multi = true`)

```lua
local targetTeams = sec:Dropdown({
	Title = "Target Teams (Max 3)",
	Options = { "Inmates", "Guards", "Criminals", "Neutral" },
	Multi = true,
	Multis = 3, -- Max / MaxSelect 별칭도 지원
	Default = { "Inmates", "Criminals" },
	Flag = "TargetTeams",
	Callback = function(selectedList)
		-- Multi = true 일 때는 선택된 문자열 배열 { "Inmates", ... } 반환
		print("Count:", #selectedList)
	end,
})

targetTeams:SetOptions({ "Alpha", "Beta", "Gamma", "Delta" })
targetTeams:Set({ "Alpha" })
local cur = targetTeams:Get()
```

### `Dropdown` 옵션 전체

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Dropdown"` | 상단 라벨 텍스트 |
| `Icon` | `string` | `nil` | 트리거 좌측 Lucide 아이콘 |
| `Options` | `string[]` | `{}` | 선택 항목 목록 |
| `Default` | `string \| string[]` | `nil` | 초기 선택값 (멀티는 배열 전달 가능) |
| `Multi` | `boolean` | `false` | 다중 선택 활성화 |
| `Multis` | `number` | `nil` | 멀티 모드 최대 선택 가능 개수 (`Max`, `MaxSelect` 동일) |
| `ActionIcon` | `string` | `nil` | 트리거 우측 인라인 아이콘 버튼 (`ActionCallback`과 함께 사용) |
| `ActionCallback` | `function` | `nil` | 인라인 액션 버튼 클릭 시 실행 |
| `Flag` | `string` | `nil` | `Win.Flags[Flag]` 저장 키 |
| `Callback` | `function(val)` | `nil` | 단일은 `string\|nil`, 멀티는 `string[]` 전달 |

---

## `Picker` (인라인 칩 선택기)

팝업을 열지 않고 카드 안에 바로 클릭 가능한 칩(Chip) 버튼들을 나열할 때 사용합니다. 멀티 선택 시 우측 상단에 `2/3` 같은 실시간 카운터가 표시됩니다.

```lua
local flagsPicker = sec:Picker({
	Title = "Ignore Checks (Max 2)",
	Options = { "Team", "ForceField", "Dead", "Friend" },
	Multi = true,
	Multis = 2,
	Default = { "Team", "Dead" },
	Flag = "Checks",
	Callback = function(val)
		print("Active checks:", table.concat(val, ", "))
	end,
})

flagsPicker:Set({ "Team" })
flagsPicker:SetOptions({ "Team", "ForceField", "Wall", "Distance" })
local selected = flagsPicker:Get()
```

---

## `ColorPicker` (HSV 스펙트럼 + HEX/RGB 컬러피커)

우측 색상 미리보기 + 코드 박스를 클릭하면 애니메이션 팝업이 열려 **2D 채도/명도 스펙트럼**, **Hue 무지개 바**, **HEX 직접 입력**, **`RGB ↔ HEX` 포맷 토글**을 모두 제공합니다.

```lua
local fovColor = sec:ColorPicker({
	Title = "FOV Circle Color",
	Default = Color3.fromRGB(0, 122, 255),
	Format = "HEX", -- "HEX" | "RGB"
	Flag = "FovColor",
	Callback = function(col)
		circle.Color = col
	end,
})

fovColor:Set(Color3.fromRGB(255, 95, 86))
fovColor:SetFormat("RGB") -- 표기 형식만 실시간 전환 ("255,95,86")
local currentColor = fovColor:Get()
```

| Method | Description |
| :--- | :--- |
| `cp:Set(color3)` | 색상 변경 + UI 스와치/팝업 갱신 + `Callback` 실행 |
| `cp:Get()` | 현재 `Color3` 값 반환 |
| `cp:SetFormat("HEX" \| "RGB")` | 버튼 우측 표기 형식(`#007AFF` vs `0,122,255`) 전환 |
