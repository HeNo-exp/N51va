# N51va UI Library (한국어)

**N51va**는 단일 Luau 파일([N51va.lua](https://github.com/HeNo-exp/N51va/blob/main/N51va.lua))만으로 **12-Column Bento Grid**, **거대 `MainIcon` 카드 워터마크**, **실시간 인터랙티브 차트 3종**, **중복 병합 알림(Notify)**, **`Ctrl+F` 실시간 검색**, **실시간 테마 커스터마이징**을 모두 제공하는 Roblox UI 라이브러리입니다.

> **언어 전환:** 현재 **한국어** 문서를 보고 계십니다. 상단 언어 선택기에서 **English**로 전환할 수 있습니다.

![N51va 12-Column Orbit Bento 대시보드 예시](./assets/showcase-bento.png)

---

## 설치 및 로드 방법

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()
```

> **Tip (CDN 캐시 우회):** 방금 업데이트된 최신 커밋을 즉시 로드하려면 `main` 대신 커밋 해시(예: `.../N51va/00000ce/N51va.lua`)를 사용하면 GitHub Raw 5분 캐시 없이 바로 최신본을 받습니다.

### 실전 로더 보일러플레이트 (중복 창 정리 + 로컬 우선 로드)

```lua
if getgenv and getgenv().__N51vaWindow then
	pcall(function()
		getgenv().__N51vaWindow:Destroy()
	end)
end

local function loadN51va()
	if getgenv and getgenv().N51va then
		return getgenv().N51va
	end
	if readfile then
		for _, path in ipairs({ "N51va.lua", "N51va Lib/N51va.lua" }) do
			local ok, src = pcall(readfile, path)
			if ok and type(src) == "string" and #src > 0 then
				return loadstring(src)()
			end
		end
	end
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()
end

local N51va = assert(loadN51va(), "Failed to load N51va library")
```

---

## 5분 Quick Start

```lua
local N51va = loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()

local Win = N51va:Window({
	Title = "Precision Hub",
	Subtitle = "Control Center",
	Version = "v2.0.0",
	Logo = "crosshair",
	Size = UDim2.fromOffset(900, 680),
	ToggleKey = Enum.KeyCode.RightControl,
	Search = true,
	User = true,
	Theme = { Accent = Color3.fromRGB(0, 122, 255) },
})

local Overview = Win:TabSection("OVERVIEW", { NoSlide = true })
local Dash = Overview:Tab({
	Title = "Dashboard",
	Subtitle = "12-column Bento workspace",
	Icon = "layout-dashboard",
	Badge = "LIVE",
	BadgeColor = Color3.fromRGB(34, 139, 76),
})

local Home = Dash:Route({
	Title = "Telemetry",
	Icon = "layout-grid",
	Grid = {
		Columns = 12,
		RowHeight = 29,
		Gap = 10,
		Layout = {
			kpi  = { x = 0, y = 0, w = 4, h = 3 },
			main = { x = 4, y = 0, w = 8, h = 5 },
		},
	},
})

local Kpi = Home:Section({
	Id = "kpi",
	MainIcon = { Icon = "activity", Size = 82, Opacity = 0.16, Color = Color3.fromRGB(0, 122, 255), Position = "Right" },
})
Kpi:Stat({ Title = "Workspace Activity", Value = "128", Delta = "+12% vs baseline" })

local Main = Home:Section({ Id = "main", Title = "Quick Switches" })
Main:Toggle({ Title = "Master Pipeline", Icon = "zap", Default = true, Flag = "MasterEnabled" })
Main:Slider({ Title = "Aim FOV", Icon = "circle-dot", Min = 10, Max = 500, Default = 150, Suffix = " px", Flag = "AimFOV" })
```
