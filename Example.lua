--[[
	N51va UI Library — All-in-One Example Script

	한눈에 보는 구조:
	  [1] Window 생성 (Title, Subtitle, Version, Logo, Search, ToggleKey, User)
	  [2] Dashboard 탭 (OVERVIEW / NoSlide Bento 레이아웃)
	      ├─ BarChart / DonutChart / LineChart (호버 툴팁 + 실시간 데이터 갱신)
	      ├─ Card 중첩 (Toggle, Keybind, ColorPicker HEX/RGB 실시간 텍스트/강조색 변경)
	      ├─ Controls (Slider, Stepper, Dropdown 싱글/멀티, Picker 싱글/멀티)
	      ├─ Notifications (Stack / Overlap 모드, MaxDuplicates = 3 스팸 잠금)
	      └─ Nested Routing & Spec (Route 안의 Route, 70% × 340px 비율 섹션)
	  [3] Aimbot 탭 (COMBAT / 기본 50:50 2열 레이아웃)
	  [4] Configuration 탭 (SYSTEM / NoSlide 토글, 버전 변경, GUI 숨기기/복구)
]]

-- 이전 창이 열려 있다면 깔끔하게 정리
if getgenv and getgenv().__N51vaWindow then
	pcall(function()
		getgenv().__N51vaWindow:Destroy()
	end)
end

-- 로컬 환경(getgenv / readfile) 우선 로드, 없으면 GitHub Raw에서 자동 로드
local function loadN51va()
	if getgenv and getgenv().N51va then
		return getgenv().N51va
	end
	if readfile then
		local ok, src = pcall(readfile, "N51va.lua")
		if ok and type(src) == "string" and #src > 0 then
			return loadstring(src)()
		end
	end
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()
end

local N51va = assert(loadN51va(), "N51va library failed to load.")

-- =========================================================================
-- 1. WINDOW (제목, 소제목, 버전, 검색, 단축키 토글, 플레이어 푸터)
-- =========================================================================
local Win = N51va:Window({
	Title = "N51va",
	Subtitle = "Asymmetric Layered Dashboard",
	Version = "v1.4.0",
	Logo = "hexagon",
	Search = true,
	Size = UDim2.fromOffset(860, 600),
	ToggleKey = Enum.KeyCode.RightControl,
	User = true,
})

if getgenv then
	getgenv().__N51vaWindow = Win
end

-- =========================================================================
-- 2. DASHBOARD TAB (NoSlide Bento + Charts + Controls + Notify + Routing)
-- =========================================================================
local dashSection = Win:TabSection("OVERVIEW", { NoSlide = true })
local dashTab = dashSection:Tab({
	Title = "Dashboard",
	Subtitle = "Irregular layered workspace with live charts, controls, and nested cards",
	Icon = "layout-dashboard",
})

local bentoRoute = dashTab:Route({ Title = "Bento Overview", Icon = "layout-grid" })
local nestedRoute = dashTab:Route({ Title = "Nested Routing", Icon = "git-branch" })
local specRoute = dashTab:Route({ Title = "70% × 340px Spec", Icon = "sliders-horizontal" })

-- [Row 1] 차트 영역: 62% 막대 그래프 + 38% 도넛 그래프
local secBar = bentoRoute:Section({ Width = "62%", Height = 236 })
secBar:Heading({ Text = "Realtime Telemetry", Size = 16 })
secBar:Subheading({ Text = "Hover any bar, slice, or line node for exact values & percentages.", Size = 11 })
local dashBar = secBar:BarChart({
	Title = "Monthly Throughput",
	Height = 134,
	Data = {
		{ Label = "Jan", Value = 120, Color = Color3.fromRGB(0, 122, 255) },
		{ Label = "Feb", Value = 175, Color = Color3.fromRGB(255, 149, 0) },
		{ Label = "Mar", Value = 240, Color = Color3.fromRGB(52, 199, 89) },
		{ Label = "Apr", Value = 195, Color = Color3.fromRGB(175, 82, 222) },
		{ Label = "May", Value = 285, Color = Color3.fromRGB(90, 200, 250) },
	},
})

local secDonut = bentoRoute:Section({ Width = "38%", Height = 236 })
local dashDonut = secDonut:DonutChart({
	Title = "Resource Share",
	Subtitle = "Hover ring or legend",
	Size = 112,
	Thickness = 20,
	Data = {
		{ Label = "Engine", Value = 42, Color = Color3.fromRGB(255, 59, 48) },
		{ Label = "Render", Value = 28, Color = Color3.fromRGB(255, 149, 0) },
		{ Label = "Net", Value = 18, Color = Color3.fromRGB(0, 122, 255) },
		{ Label = "Idle", Value = 12, Color = Color3.fromRGB(52, 199, 89) },
	},
})

-- [Row 2] 좌측 38% 카드 중첩(토글/키바인드/컬러피커) + 우측 62% 컨트롤 모음
local secLayerLeft = bentoRoute:Section({ Width = "38%", Height = 296 })
local cardQuick = secLayerLeft:Card({
	Title = "Runtime Switches",
	Description = "Nested card layer with toggles & bind",
})
local tDashMain = cardQuick:Toggle({ Title = "Master Pipeline", Icon = "zap", Default = true, Flag = "DashMaster" })
cardQuick:Toggle({ Title = "Auto Telemetry", Icon = "activity", Default = false })
cardQuick:Keybind({ Title = "Panic Key", Default = Enum.KeyCode.F6 })

local cardTheme = secLayerLeft:Card({
	Title = "Live Text & Accent",
	Description = "HEX / RGB real-time tinting",
})
cardTheme:ColorPicker({
	Title = "Text Tint",
	Default = Color3.fromRGB(244, 244, 245),
	Format = "HEX",
	Callback = function(col) Win:SetTextColor(col) end,
})
cardTheme:ColorPicker({
	Title = "Accent",
	Default = Color3.fromRGB(255, 255, 255),
	Format = "RGB",
	Callback = function(col) Win:SetAccent(col) end,
})

local secControlsRight = bentoRoute:Section({ Title = "Precision Controls & Selectors", Width = "62%", Height = 296 })
local sDashFov = secControlsRight:Slider({ Title = "Sampling Rate", Icon = "gauge", Min = 10, Max = 500, Default = 180, Suffix = " Hz" })
secControlsRight:Slider({ Title = "Smoothing Factor", Icon = "sliders-horizontal", Min = 0.1, Max = 5.0, Default = 2.4, Step = 0.1, Decimals = 1 })
local dashStep = secControlsRight:Stepper({ Title = "Batch Step", Min = 0, Max = 50, Default = 10, Step = 5 })
secControlsRight:Dropdown({
	Title = "Routing Region",
	Options = { "Auto (Nearest)", "Tokyo-01", "Seoul-02", "Virginia-01" },
	Default = "Seoul-02",
})
local dashMultiDrop = secControlsRight:Dropdown({
	Title = "Active Channels (Max 3)",
	Options = { "Core", "Physics", "Network", "Audio", "Particles" },
	Multi = true,
	Multis = 3,
	Default = { "Core", "Network" },
})
local dashMultiPick = secControlsRight:Picker({
	Title = "Pipeline Flags (Max 2)",
	Options = { "Async", "Batch", "Cache", "Strict" },
	Multi = true,
	Multis = 2,
	Default = { "Async", "Cache" },
})

-- [Row 3] 58% 선 그래프 + 42% 실시간 액션 & 알림 테스트
local secLine = bentoRoute:Section({ Width = "58%", Height = 204 })
local dashLine = secLine:LineChart({
	Title = "Frame Pacing Trend",
	Subtitle = "Hover points to inspect latency",
	Height = 128,
	Color = Color3.fromRGB(52, 199, 89),
	Data = {
		{ Label = "T-5", Value = 32, Color = Color3.fromRGB(52, 199, 89) },
		{ Label = "T-4", Value = 48, Color = Color3.fromRGB(52, 199, 89) },
		{ Label = "T-3", Value = 41, Color = Color3.fromRGB(52, 199, 89) },
		{ Label = "T-2", Value = 67, Color = Color3.fromRGB(52, 199, 89) },
		{ Label = "T-1", Value = 54, Color = Color3.fromRGB(52, 199, 89) },
		{ Label = "Now", Value = 78, Color = Color3.fromRGB(52, 199, 89) },
	},
})

local secActions = bentoRoute:Section({ Title = "Simulation Deck", Width = "42%", Height = 204 })
secActions:Subheading({ Text = "Mutate all 3 charts & test notifications live.", Size = 11 })
secActions:Button({
	Title = "Randomize Live Chart Data",
	Callback = function()
		dashBar:SetData({
			{ Label = "Jan", Value = math.random(80, 280), Color = Color3.fromRGB(0, 122, 255) },
			{ Label = "Feb", Value = math.random(80, 280), Color = Color3.fromRGB(255, 149, 0) },
			{ Label = "Mar", Value = math.random(80, 280), Color = Color3.fromRGB(52, 199, 89) },
			{ Label = "Apr", Value = math.random(80, 280), Color = Color3.fromRGB(175, 82, 222) },
			{ Label = "May", Value = math.random(80, 280), Color = Color3.fromRGB(90, 200, 250) },
		})
		dashDonut:SetData({
			{ Label = "Engine", Value = math.random(20, 50), Color = Color3.fromRGB(255, 59, 48) },
			{ Label = "Render", Value = math.random(15, 40), Color = Color3.fromRGB(255, 149, 0) },
			{ Label = "Net", Value = math.random(10, 30), Color = Color3.fromRGB(0, 122, 255) },
			{ Label = "Idle", Value = math.random(5, 25), Color = Color3.fromRGB(52, 199, 89) },
		})
		dashLine:SetData({
			{ Label = "T-5", Value = math.random(20, 90), Color = Color3.fromRGB(52, 199, 89) },
			{ Label = "T-4", Value = math.random(20, 90), Color = Color3.fromRGB(52, 199, 89) },
			{ Label = "T-3", Value = math.random(20, 90), Color = Color3.fromRGB(52, 199, 89) },
			{ Label = "T-2", Value = math.random(20, 90), Color = Color3.fromRGB(52, 199, 89) },
			{ Label = "T-1", Value = math.random(20, 90), Color = Color3.fromRGB(52, 199, 89) },
			{ Label = "Now", Value = math.random(20, 90), Color = Color3.fromRGB(52, 199, 89) },
		})
	end,
})
secActions:Button({
	Title = "Push Stack Notify (Upward)",
	Callback = function()
		Win:Notify({
			Title = "Stack Alert",
			Message = "New alerts push older alerts upward.",
			Icon = "bell",
			Mode = "Stack",
			Color = Color3.fromRGB(0, 122, 255),
		})
	end,
})
secActions:Button({
	Title = "Push Overlap Notify (Deck)",
	Callback = function()
		Win:Notify({
			Title = "Stacked Deck",
			Message = "Overlapping card notification style.",
			Icon = "layers",
			Mode = "Overlap",
			Color = Color3.fromRGB(255, 149, 0),
		})
	end,
})
secActions:Button({
	Title = "Test FPS Spam (120x -> 1 Lock)",
	Callback = function()
		for i = 1, 120 do
			Win:Notify({
				Id = "fps_live",
				Title = "FPS Monitor",
				Message = string.format("Frame #%d — %d FPS", i, math.random(58, 144)),
				Icon = "activity",
				Mode = "Stack",
				MaxDuplicates = 3,
				Color = Color3.fromRGB(52, 199, 89),
			})
		end
	end,
})
secActions:Button({
	Title = "Reset Default Theme",
	Callback = function()
		Win:SetTextColor(
			Color3.fromRGB(244, 244, 245),
			Color3.fromRGB(172, 172, 180),
			Color3.fromRGB(120, 120, 128)
		)
		Win:SetAccent(Color3.fromRGB(255, 255, 255))
	end,
})

-- [서브 라우트 1] Nested Routing (Route 안에 또 Route 생성)
local nodeA = nestedRoute:Route({ Title = "Node Alpha" })
local nodeB = nestedRoute:Route({ Title = "Node Beta" })
local nodeC = nestedRoute:Route({ Title = "Node Gamma" })

local sA = nodeA:Section({ Title = "Node Alpha (Primary)", Width = "60%" })
sA:Subheading({ Text = "Multi-level nested routing inside a tab.", Size = 12 })
sA:Toggle({ Title = "Alpha Sync", Default = true })
sA:Button({ Title = "Navigate -> Node Beta", Callback = function() nestedRoute:Navigate(nodeB) end })

local sA2 = nodeA:Section({ Title = "Quick Route", Width = "40%" })
sA2:Button({ Title = "Jump to Node Gamma", Callback = function() nestedRoute:Navigate("Node Gamma") end })

local sB = nodeB:Section({ Title = "Node Beta (Relay)", Width = 1 })
sB:Slider({ Title = "Relay Gain", Min = 0, Max = 100, Default = 72 })
sB:Button({ Title = "Back to Node Alpha", Callback = function() nestedRoute:Navigate(nodeA) end })

local sC = nodeC:Section({ Title = "Node Gamma (Archive)", Width = 1 })
sC:Picker({ Title = "Archive Mode", Options = { "Cold", "Warm", "Hot" }, Default = "Warm" })
sC:Button({ Title = "Back to Node Alpha", Callback = function() nestedRoute:Navigate(nodeA) end })

-- [서브 라우트 2] 비율 + 고정 높이 섹션 (70% × 340px)
local specLeft = specRoute:Section({ Title = "70% Width / 340px Fixed Height", Width = "70%", Height = 340 })
specLeft:Picker({ Title = "Weapon Profile", Options = { "Rifle", "SMG", "Sniper", "Shotgun" }, Default = "Rifle" })
specLeft:Slider({ Title = "Recoil Control", Min = 0, Max = 100, Default = 65, Suffix = "%" })
specLeft:Slider({ Title = "Spread Compensation", Min = 0, Max = 100, Default = 40, Suffix = "%" })
specLeft:Toggle({ Title = "Auto Reload", Icon = "refresh-cw", Default = true })
specLeft:Stepper({ Title = "Fire Rate Step", Min = 0.05, Max = 1.0, Default = 0.15, Step = 0.05, Decimals = 2 })

local specRight = specRoute:Section({ Title = "30% Companion", Width = "30%", Height = 340 })
specRight:Subheading({ Text = "70% + 30% sections aligned side-by-side at 340px height.", Size = 11 })

-- =========================================================================
-- 3. AIMBOT TAB (심플한 50:50 2열 구성 예시)
-- =========================================================================
local combatSection = Win:TabSection("COMBAT")
local aimTab = combatSection:Tab({
	Title = "Aimbot",
	Subtitle = "Aimbot accuracy and behavior settings",
	Icon = "crosshair",
})

local leftCard = aimTab:Section({ Width = 0.5 })
local tEnable = leftCard:Toggle({ Title = "Enable Aimbot", Icon = "target", Default = true, Flag = "AimEnable" })
leftCard:Toggle({ Title = "Controller Support", Icon = "gamepad-2", Default = false })
local dKey = leftCard:Dropdown({
	Title = "Primary Keybind",
	Options = { "Right Mouse", "Left Mouse", "E", "Q", "LeftShift" },
	Default = "Right Mouse",
})
leftCard:Toggle({ Title = "Use Secondary Keybind", Icon = "keyboard", Default = false })
local dHitbox = leftCard:Dropdown({
	Title = "Aimbot Hitbox",
	Options = { "Head", "Neck", "UpperTorso", "HumanoidRootPart" },
	Default = "Neck",
})
leftCard:Dropdown({
	Title = "Target Priority",
	Options = { "Closest Crosshair", "Lowest Health", "Nearest Distance" },
	Default = "Closest Crosshair",
})
leftCard:Toggle({ Title = "Save Target", Icon = "bookmark", Default = true })
leftCard:Toggle({ Title = "Visible Only", Icon = "eye", Default = false })

local rightCard = aimTab:Section({ Width = 0.5 })
local sFov = rightCard:Slider({ Title = "Aim FOV", Icon = "circle-dot", Min = 10, Max = 500, Default = 150 })
rightCard:Slider({ Title = "Max Distance", Icon = "ruler", Min = 50, Max = 500, Default = 288 })
rightCard:Slider({ Title = "Aim Smooth", Icon = "sliders-horizontal", Min = 0.1, Max = 5, Default = 2.8, Step = 0.1, Decimals = 1 })
rightCard:Stepper({ Title = "Tick Step", Min = 0, Max = 20, Default = 4, Step = 2 })
rightCard:Keybind({ Title = "Toggle Bind", Default = Enum.UserInputType.MouseButton2 })
rightCard:Button({
	Title = "Reset Aim Defaults",
	Callback = function()
		tEnable:Set(true)
		sFov:Set(150)
		dKey:Set("Right Mouse")
		dHitbox:Set("Neck")
	end,
})

-- =========================================================================
-- 4. CONFIGURATION TAB (실행 중 레이아웃/버전/표시 제어)
-- =========================================================================
local sysSection = Win:TabSection("SYSTEM")
local cfgTab = sysSection:Tab({
	Title = "Configuration",
	Subtitle = "Window metadata & layout customization",
	Icon = "settings",
})
local cfgSec = cfgTab:Section({ Title = "Metadata & TabSection Controls", Width = 1 })
cfgSec:Toggle({
	Title = "Dashboard NoSlide (Disable Scroll & Auto-Expand)",
	Default = true,
	Callback = function(v)
		dashSection:SetNoSlide(v)
	end,
})
cfgSec:Button({ Title = "Set Version v2.0.0", Callback = function() Win:SetVersion("v2.0.0") end })
cfgSec:Button({ Title = "Restore Version v1.4.0", Callback = function() Win:SetVersion("v1.4.0") end })
cfgSec:Button({ Title = "Hide GUI (Use Pill / RightCtrl to Reopen)", Callback = function() Win:Hide() end })
cfgSec:Button({ Title = "Jump to Dashboard -> 70% × 340px", Callback = function() dashTab:Select(); dashTab:Navigate(specRoute) end })

-- 기본값 검증
assert(tDashMain:Get() == true, "Dashboard toggle default mismatch")
assert(sDashFov:Get() == 180, "Dashboard slider default mismatch")
assert(dashStep:Get() == 10, "Dashboard stepper default mismatch")
assert(#dashMultiDrop:Get() == 2, "Dashboard multi-dropdown default mismatch")
assert(#dashMultiPick:Get() == 2, "Dashboard multi-picker default mismatch")
print("[N51va] Example dashboard loaded successfully.")
