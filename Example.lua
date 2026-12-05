--[[
	N51va UI Library — All-in-One Example Script

	한눈에 보는 구조:
	  [1] Window 생성 (Title, Subtitle, Version, Logo, Search + Ctrl+F, ToggleKey, User)
	  [2] Dashboard 탭 (OVERVIEW / 12-Column Bento Grid + Stat KPI + MainIcon + Live Grid Swap)
	      ├─ 3x KPI Stat Cards (MainIcon 워터마크 + 실시간 SetValue)
	      ├─ BarChart / DonutChart / LineChart (호버 툴팁 + 실시간 데이터 갱신)
	      ├─ Quick Switches & ButtonRow (Primary / Secondary 스타일 + 실시간 Grid 재배열)
	      ├─ Card 중첩 (MainIcon, Toggle, Keybind, Dropdown ActionIcon, Slider 숫자 직접 입력)
	      ├─ Notifications (Stack / Overlap 모드, MaxDuplicates = 3 스팸 병합)
	      └─ Nested Routing & 70% × 340px Spec / Masonry (AlignRows = false)
	  [3] Aimbot 탭 (COMBAT / 50:50 2열 레이아웃)
	  [4] Configuration 탭 (SYSTEM / 테마, 배지, NoSlide, 버전 및 창 제어)
]]

-- 이전 창이 열려 있다면 정리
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
		for _, path in ipairs({ "N51va.lua", "N51va Lib/N51va.lua" }) do
			local ok, src = pcall(readfile, path)
			if ok and type(src) == "string" and #src > 0 then
				return loadstring(src)()
			end
		end
	end
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/HeNo-exp/N51va/main/N51va.lua"))()
end

local N51va = assert(loadN51va(), "N51va library failed to load.")

-- =========================================================================
-- 1. WINDOW (제목, 소제목, 버전, Ctrl+F 검색, 단축키 토글, 플레이어 푸터)
-- =========================================================================
local Win = N51va:Window({
	Title = "N51va",
	Subtitle = "12-Column Orbit Bento Showcase",
	Version = "v2.0.0",
	Logo = "hexagon",
	Search = true,
	Size = UDim2.fromOffset(900, 680),
	ToggleKey = Enum.KeyCode.RightControl,
	User = true,
	Theme = {
		Accent = Color3.fromRGB(0, 122, 255),
	},
})

if getgenv then
	getgenv().__N51vaWindow = Win
end

-- =========================================================================
-- 2. DASHBOARD TAB (12-Column Grid + MainIcon + Stat + Charts + Routing)
-- =========================================================================
local dashSection = Win:TabSection("OVERVIEW", { NoSlide = true })
local dashTab = dashSection:Tab({
	Title = "Dashboard",
	Subtitle = "12-column Bento grid, KPI watermarks, charts & nested routes",
	Icon = "layout-dashboard",
	Badge = "LIVE",
	BadgeColor = Color3.fromRGB(34, 139, 76),
})

-- 12-Column Grid 프리셋 정의 (같은 y값은 선언 순서대로 정렬)
local gridDefault = {
	Columns = 12,
	RowHeight = 29,
	Gap = 10,
	Layout = {
		kpiTargets = { x = 0, y = 0, w = 4, h = 3 },
		kpiLatency = { x = 4, y = 0, w = 4, h = 3 },
		kpiClients = { x = 8, y = 0, w = 4, h = 3 },
		telemetry  = { x = 0, y = 3, w = 7, h = 5 },
		share      = { x = 7, y = 3, w = 5, h = 5 },
		switches   = { x = 0, y = 8, w = 4, h = 5 },
		fps        = { x = 4, y = 8, w = 8, h = 5 },
	},
}

local gridSwapped = {
	Columns = 12,
	RowHeight = 29,
	Gap = 10,
	Layout = {
		kpiClients = { x = 0, y = 0, w = 4, h = 3 },
		kpiTargets = { x = 4, y = 0, w = 4, h = 3 },
		kpiLatency = { x = 8, y = 0, w = 4, h = 3 },
		share      = { x = 0, y = 3, w = 5, h = 5 },
		telemetry  = { x = 5, y = 3, w = 7, h = 5 },
		fps        = { x = 0, y = 8, w = 8, h = 5 },
		switches   = { x = 8, y = 8, w = 4, h = 5 },
	},
}

local bentoRoute  = dashTab:Route({ Title = "Bento Grid", Icon = "layout-grid", Grid = gridDefault })
local nestedRoute = dashTab:Route({ Title = "Nested Routing", Icon = "git-branch" })
local specRoute   = dashTab:Route({ Title = "Masonry & 70% Spec", Icon = "sliders-horizontal", AlignRows = false })

-- [Row y=0] 3x KPI Stat Cards + 거대 MainIcon 워터마크
local secKpi1 = bentoRoute:Section({
	Id = "kpiTargets",
	MainIcon = { Icon = "crosshair", Size = 82, Opacity = 0.16, Color = Color3.fromRGB(0, 122, 255), Position = "Right", Offset = Vector2.new(-10, 0) },
})
local kpiTargets = secKpi1:Stat({
	Title = "Workspace Activity",
	Value = "128",
	Delta = "+12% vs last cycle",
	DeltaColor = Color3.fromRGB(52, 199, 89),
})

local secKpi2 = bentoRoute:Section({
	Id = "kpiLatency",
	MainIcon = { Icon = "activity", Size = 82, Opacity = 0.16, Color = Color3.fromRGB(175, 82, 222), Position = "Right", Offset = Vector2.new(-10, 0) },
})
local kpiLatency = secKpi2:Stat({
	Title = "Frame Rate",
	Value = "144 FPS",
	Delta = "6.9 ms pacing",
	DeltaColor = Color3.fromRGB(175, 82, 222),
})

local secKpi3 = bentoRoute:Section({
	Id = "kpiClients",
	MainIcon = { Icon = "users", Size = 82, Opacity = 0.16, Color = Color3.fromRGB(52, 199, 89), Position = "Right", Offset = Vector2.new(-10, 0) },
})
local kpiClients = secKpi3:Stat({
	Title = "Active Nodes",
	Value = "24",
	Delta = "+2 online now",
	DeltaColor = Color3.fromRGB(52, 199, 89),
})

-- [Row y=3] 7열 BarChart + 5열 DonutChart
local secBar = bentoRoute:Section({
	Id = "telemetry",
	MainIcon = { Icon = "bar-chart-2", Size = 92, Opacity = 0.06, Position = "TopRight", Offset = Vector2.new(-10, 8) },
})
local dashBar = secBar:BarChart({
	Title = "Monthly Throughput",
	Subtitle = "Hover bars for values & share",
	Height = 122,
	Data = {
		{ Label = "Jan", Value = 120, Color = Color3.fromRGB(0, 122, 255) },
		{ Label = "Feb", Value = 175, Color = Color3.fromRGB(255, 149, 0) },
		{ Label = "Mar", Value = 240, Color = Color3.fromRGB(52, 199, 89) },
		{ Label = "Apr", Value = 195, Color = Color3.fromRGB(175, 82, 222) },
		{ Label = "May", Value = 285, Color = Color3.fromRGB(90, 200, 250) },
	},
})

local secDonut = bentoRoute:Section({
	Id = "share",
	MainIcon = { Icon = "pie-chart", Size = 88, Opacity = 0.06, Position = "TopRight", Offset = Vector2.new(-10, 8) },
})
local dashDonut = secDonut:DonutChart({
	Title = "Resource Share",
	Subtitle = "Hover ring or legend",
	Size = 104,
	Thickness = 18,
	Data = {
		{ Label = "Engine", Value = 42, Color = Color3.fromRGB(255, 59, 48) },
		{ Label = "Render", Value = 28, Color = Color3.fromRGB(255, 149, 0) },
		{ Label = "Net",    Value = 18, Color = Color3.fromRGB(0, 122, 255) },
		{ Label = "Idle",   Value = 12, Color = Color3.fromRGB(52, 199, 89) },
	},
})

-- [Row y=8] 4열 Quick Switches + 8열 LineChart & ButtonRow
local secSwitches = bentoRoute:Section({
	Id = "switches",
	Title = "Quick Switches",
	MainIcon = { Icon = "zap", Size = 80, Opacity = 0.07, Position = "BottomRight", Offset = Vector2.new(-8, -6) },
})
secSwitches:Subheading({ Text = "Live toggles & notifications", Size = 11 })
local tDashMain = secSwitches:Toggle({ Title = "Master Pipeline", Icon = "zap", Default = true, Flag = "DashMaster" })
secSwitches:Toggle({ Title = "Auto Telemetry", Icon = "activity", Default = false })
secSwitches:Keybind({ Title = "Panic Key", Default = Enum.KeyCode.F6 })

local secLine = bentoRoute:Section({
	Id = "fps",
	MainIcon = { Icon = "trending-up", Size = 92, Opacity = 0.06, Position = "TopRight", Offset = Vector2.new(-10, 8) },
})
local dashLine = secLine:LineChart({
	Title = "Frame Pacing Trend",
	Subtitle = "Hover points to inspect latency",
	Height = 80,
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

local usingSwappedGrid = false
secLine:ButtonRow({
	{
		Title = "Randomize Charts",
		Style = "Primary",
		Callback = function()
			local act = math.random(90, 220)
			kpiTargets:SetValue(tostring(act), string.format("+%d%% vs baseline", math.random(4, 24)))
			kpiLatency:SetValue(math.random(110, 165) .. " FPS")
			kpiClients:SetValue(tostring(math.random(18, 42)))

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
				{ Label = "Net",    Value = math.random(10, 30), Color = Color3.fromRGB(0, 122, 255) },
				{ Label = "Idle",   Value = math.random(5, 25),  Color = Color3.fromRGB(52, 199, 89) },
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
	},
	{
		Title = "Swap 12-Col Grid",
		Style = "Secondary",
		Callback = function()
			usingSwappedGrid = not usingSwappedGrid
			bentoRoute:SetGridLayout(usingSwappedGrid and gridSwapped or gridDefault, true)
		end,
	},
	{
		Title = "Test Spam Lock",
		Style = "Secondary",
		Callback = function()
			for i = 1, 60 do
				Win:Notify({
					Id = "fps_live",
					Title = "FPS Monitor",
					Message = string.format("Sample #%d — %d FPS", i, math.random(60, 144)),
					Icon = "activity",
					Mode = "Stack",
					MaxDuplicates = 3,
					Color = Color3.fromRGB(52, 199, 89),
				})
			end
		end,
	},
})

-- [서브 라우트 1] Nested Routing (Route 안에 또 Route 생성)
local nodeA = nestedRoute:Route({ Title = "Node Alpha" })
local nodeB = nestedRoute:Route({ Title = "Node Beta" })
local nodeC = nestedRoute:Route({ Title = "Node Gamma" })

local sA = nodeA:Section({ Title = "Node Alpha (Primary)", Width = "60%" })
sA:Subheading({ Text = "Multi-level nested routing inside a tab.", Size = 12 })
sA:Toggle({ Title = "Alpha Sync", Default = true })
sA:Button({ Title = "Navigate -> Node Beta", Style = "Primary", Callback = function() nestedRoute:Navigate(nodeB) end })

local sA2 = nodeA:Section({ Title = "Quick Route", Width = "40%" })
sA2:Button({ Title = "Jump to Node Gamma", Callback = function() nestedRoute:Navigate("Node Gamma") end })

local sB = nodeB:Section({ Title = "Node Beta (Relay)", Width = 1 })
sB:Slider({ Title = "Relay Gain", Min = 0, Max = 100, Default = 72, Suffix = "%" })
sB:Button({ Title = "Back to Node Alpha", Callback = function() nestedRoute:Navigate(nodeA) end })

local sC = nodeC:Section({ Title = "Node Gamma (Archive)", Width = 1 })
sC:Picker({ Title = "Archive Mode", Options = { "Cold", "Warm", "Hot" }, Default = "Warm" })
sC:Button({ Title = "Back to Node Alpha", Callback = function() nestedRoute:Navigate(nodeA) end })

-- [서브 라우트 2] 70% × 340px + Masonry (AlignRows = false) + Nested Card MainIcon
local specLeft = specRoute:Section({ Title = "70% Width / Controls & Cards", Width = "70%" })
local cardNested = specLeft:Card({
	Title = "Nested Card + MainIcon",
	Description = "Card also supports MainIcon & :SetMainIcon()",
	MainIcon = { Icon = "layers", Size = 56, Opacity = 0.14, Position = "BottomRight", Offset = Vector2.new(-8, -6) },
})
cardNested:Picker({ Title = "Weapon Profile", Options = { "Rifle", "SMG", "Sniper", "Shotgun" }, Default = "Rifle" })
cardNested:Slider({ Title = "Recoil Control (Click # to type)", Min = 0, Max = 100, Default = 65, Suffix = "%" })
cardNested:Stepper({ Title = "Fire Rate Step", Min = 0.05, Max = 1.0, Default = 0.15, Step = 0.05, Decimals = 2 })

local specRight = specRoute:Section({ Title = "30% Companion", Width = "30%", Height = 340 })
specRight:Subheading({ Text = "AlignRows = false lets cards pack via skyline masonry.", Size = 11 })
specRight:Button({
	Title = "Push Overlap Notify",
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

-- =========================================================================
-- 3. AIMBOT TAB (심플한 50:50 2열 + Dropdown ActionIcon)
-- =========================================================================
local combatSection = Win:TabSection("COMBAT")
local aimTab = combatSection:Tab({
	Title = "Aimbot",
	Subtitle = "Aimbot accuracy and behavior settings",
	Icon = "crosshair",
})

local leftCard = aimTab:Section({
	Title = "Targeting",
	Width = 0.5,
	MainIcon = { Icon = "crosshair", Size = 86, Opacity = 0.06, Position = "BottomRight", Offset = Vector2.new(-8, -6) },
})
local tEnable = leftCard:Toggle({ Title = "Enable Aimbot", Icon = "target", Default = true, Flag = "AimEnable" })
leftCard:Toggle({ Title = "Controller Support", Icon = "gamepad-2", Default = false })
local dKey = leftCard:Dropdown({
	Title = "Primary Keybind",
	Options = { "Right Mouse", "Left Mouse", "E", "Q", "LeftShift" },
	Default = "Right Mouse",
})
local dHitbox
dHitbox = leftCard:Dropdown({
	Title = "Aimbot Hitbox",
	Options = { "Head", "Neck", "UpperTorso", "HumanoidRootPart" },
	Default = "Neck",
	ActionIcon = "rotate-ccw",
	ActionCallback = function()
		dHitbox:Set("Neck")
	end,
})
leftCard:Dropdown({
	Title = "Active Channels (Max 3)",
	Options = { "Inmates", "Guards", "Criminals", "Neutral" },
	Multi = true,
	Multis = 3,
	Default = { "Inmates", "Criminals" },
})

local rightCard = aimTab:Section({ Title = "Tuning", Width = 0.5 })
local sFov = rightCard:Slider({ Title = "Aim FOV", Icon = "circle-dot", Min = 10, Max = 500, Default = 150, Suffix = " px" })
rightCard:Slider({ Title = "Aim Smooth", Icon = "sliders-horizontal", Min = 0.1, Max = 5, Default = 2.8, Step = 0.1, Decimals = 1 })
rightCard:Stepper({ Title = "Tick Step", Min = 0, Max = 20, Default = 4, Step = 2 })
rightCard:Keybind({ Title = "Toggle Bind", Default = Enum.UserInputType.MouseButton2 })
rightCard:Button({
	Title = "Reset Aim Defaults",
	Style = "Danger",
	Callback = function()
		tEnable:Set(true)
		sFov:Set(150)
		dKey:Set("Right Mouse")
		dHitbox:Set("Neck")
	end,
})

-- =========================================================================
-- 4. CONFIGURATION TAB (테마, 배지, NoSlide, 버전 및 창 제어)
-- =========================================================================
local sysSection = Win:TabSection("SYSTEM")
local cfgTab = sysSection:Tab({
	Title = "Configuration",
	Subtitle = "Live theme colors, sidebar badges & layout options",
	Icon = "settings",
})
local cfgSec = cfgTab:Section({
	Title = "Live Theme & Badges",
	Width = 1,
	MainIcon = { Icon = "palette", Size = 90, Opacity = 0.06, Position = "BottomRight", Offset = Vector2.new(-10, -8) },
})
cfgSec:ColorPicker({
	Title = "Accent Color",
	Default = Color3.fromRGB(0, 122, 255),
	Format = "HEX",
	Callback = function(col) Win:SetAccent(col) end,
})
cfgSec:ColorPicker({
	Title = "Primary Text Color",
	Default = Color3.fromRGB(244, 244, 245),
	Format = "RGB",
	Callback = function(col) Win:SetTextColor(col) end,
})
cfgSec:Toggle({
	Title = "Dashboard NoSlide (Auto-Expand Sections)",
	Default = true,
	Callback = function(v)
		dashSection:SetNoSlide(v)
	end,
})
cfgSec:ButtonRow({
	{ Title = "Badge: HOT", Style = "Primary", Callback = function() dashTab:SetBadge("HOT", Color3.fromRGB(255, 95, 86)) end },
	{ Title = "Badge: LIVE", Style = "Secondary", Callback = function() dashTab:SetBadge("LIVE", Color3.fromRGB(34, 139, 76)) end },
	{ Title = "Hide Badge", Style = "Secondary", Callback = function() dashTab:SetBadge("") end },
})
cfgSec:ButtonRow({
	{ Title = "Hide GUI (RightCtrl)", Style = "Secondary", Callback = function() Win:Hide() end },
	{ Title = "Reset Theme", Style = "Secondary", Callback = function()
		Win:SetAccent(Color3.fromRGB(0, 122, 255))
		Win:SetTextColor(Color3.fromRGB(244, 244, 245), Color3.fromRGB(198, 198, 206), Color3.fromRGB(154, 154, 166))
	end },
})
