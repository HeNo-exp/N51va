--!optimize 2
--[[
    N51va UI Library
    Customizable, animated, event-driven Roblox UI library with Lucide Icons.
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local N51va = {}
N51va.__index = N51va

--// Lucide Icons Loader (cached globally after first load)
local LUCIDE_URL = "https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau"

local function loadLucide()
	if getgenv and getgenv().__N51vaLucide then
		return getgenv().__N51vaLucide
	end
	local ok, mod = pcall(function()
		local src = game:HttpGet(LUCIDE_URL)
		return loadstring(src)()
	end)
	if ok and mod and mod.GetAsset then
		if getgenv then
			getgenv().__N51vaLucide = mod
		end
		return mod
	end
	return nil
end

local Lucide = loadLucide()

N51va.DefaultTheme = {
	WindowBg = Color3.fromRGB(17, 17, 20),      -- #111114
	ContentBg = Color3.fromRGB(12, 12, 14),     -- #0C0C0E
	CardBg = Color3.fromRGB(22, 22, 26),        -- #16161A
	SubCardBg = Color3.fromRGB(26, 26, 31),     -- #1A1A1F
	ControlBg = Color3.fromRGB(30, 30, 36),     -- #1E1E24
	ControlHover = Color3.fromRGB(40, 40, 48),  -- #282830
	PopupBg = Color3.fromRGB(20, 20, 24),       -- #141418
	Border = Color3.fromRGB(44, 44, 52),        -- #2C2C34
	BorderHover = Color3.fromRGB(74, 74, 86),   -- #4A4A56
	Divider = Color3.fromRGB(36, 36, 42),       -- #24242A
	TrackOff = Color3.fromRGB(46, 46, 52),      -- #2E2E34
	TrackOn = Color3.fromRGB(228, 228, 231),    -- #E4E4E7
	Accent = Color3.fromRGB(255, 255, 255),     -- #FFFFFF
	Thumb = Color3.fromRGB(255, 255, 255),      -- #FFFFFF
	TextPrimary = Color3.fromRGB(244, 244, 245),
	TextSecondary = Color3.fromRGB(198, 198, 206),
	TextMuted = Color3.fromRGB(154, 154, 166),
	Danger = Color3.fromRGB(235, 87, 87),
	CornerRadius = 10,
	Font = Enum.Font.GothamMedium,
	FontBold = Enum.Font.GothamBold,
	MonoFont = Enum.Font.Code,
}

local INTER_REGULAR = Font.new("rbxassetid://12187365364", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
local INTER_BOLD = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)

--// Tween Presets
local TWEEN_FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_SMOOTH = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TWEEN_SPRING = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_CLOSE = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

--// Helpers

local function contrastOn(bg)
	local lum = 0.299 * bg.R + 0.587 * bg.G + 0.114 * bg.B
	return lum > 0.58 and Color3.fromRGB(16, 16, 18) or Color3.fromRGB(255, 255, 255)
end

local function mergeTable(base, override)
	local out = {}
	for k, v in pairs(base) do out[k] = v end
	if override then
		for k, v in pairs(override) do out[k] = v end
	end
	return out
end

local function create(className, props, children)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then inst[k] = v end
		end
		-- Upgrade legacy Gotham fonts to crisp Inter FontFace automatically
		if (className == "TextLabel" or className == "TextButton" or className == "TextBox") and not props.FontFace then
			if props.Font == Enum.Font.GothamBold then
				pcall(function() inst.FontFace = INTER_BOLD end)
			elseif props.Font == Enum.Font.GothamMedium then
				pcall(function() inst.FontFace = INTER_REGULAR end)
			end
		end
	end
	if children then
		for _, child in ipairs(children) do child.Parent = inst end
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function tween(inst, info, props)
	local t = TweenService:Create(inst, info or TWEEN_FAST, props)
	t:Play()
	return t
end

local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local okCore, core = pcall(function() return game:GetService("CoreGui") end)
	if okCore and core then return core end
	local lp = Players.LocalPlayer
	return lp and lp:WaitForChild("PlayerGui")
end

local function colorToHex(c)
	return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local function hexToColor(str)
	local hex = str:gsub("#", ""):gsub("%s+", "")
	if #hex == 6 and hex:match("^[0-9A-Fa-f]+$") then
		return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
	end
	return nil
end

local function formatNumber(n, decimals)
	if decimals and decimals > 0 then
		local s = string.format("%." .. decimals .. "f", n)
		s = s:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
		return s
	end
	return tostring(math.round(n))
end

local function snapStep(val, minV, maxV, step, decimals)
	val = math.clamp(val, minV, maxV)
	if step and step > 0 then
		val = minV + math.round((val - minV) / step) * step
		val = math.clamp(val, minV, maxV)
	end
	if decimals then
		local mult = 10 ^ decimals
		val = math.round(val * mult) / mult
	end
	return val
end

local function formatKeyName(input)
	if input == nil then return "None" end
	if typeof(input) == "EnumItem" then
		local name = input.Name
		if name == "MouseButton1" then return "Left Mouse"
		elseif name == "MouseButton2" then return "Right Mouse"
		elseif name == "MouseButton3" then return "Middle Mouse"
		end
		return name
	end
	return tostring(input)
end

local function parseWidthSpec(width)
	if width == nil then
		return 1, -2
	elseif type(width) == "number" then
		if width <= 1 then
			return math.clamp(width, 0.1, 1), width < 1 and -8 or -2
		end
		return 0, width
	elseif type(width) == "string" then
		local pct = width:match("^(%d+%.?%d*)%%$")
		if pct then
			local ratio = math.clamp(tonumber(pct) / 100, 0.1, 1)
			return ratio, ratio < 1 and -8 or -2
		end
		local px = tonumber(width:match("^(%d+)"))
		if px then return 0, px end
	elseif typeof(width) == "UDim" then
		return width.Scale, width.Offset
	end
	return 1, -2
end

--// Lucide Icon Builder (uses lucide.dev asset atlas via lucide-roblox)
local ICON_ALIASES = {
	aimbot = "crosshair",
	visuals = "eye",
	misc = "layout-grid",
	grid = "layout-grid",
	config = "settings",
	dots = "more-vertical",
	chart = "bar-chart-2",
	bar = "bar-chart-2",
	dot = "circle-dot",
	n51 = "shield",
}

local function buildIcon(parent, iconName, color, sizePx, transparency)
	sizePx = sizePx or 16
	transparency = transparency or 0

	if type(iconName) == "string" and (iconName:find("rbxassetid://") or iconName:find("http")) then
		return create("ImageLabel", {
			Size = UDim2.fromOffset(sizePx, sizePx),
			BackgroundTransparency = 1,
			Image = iconName,
			ImageColor3 = color,
			ImageTransparency = transparency,
			ScaleType = Enum.ScaleType.Fit,
			Parent = parent,
		})
	end

	local key = type(iconName) == "string" and iconName:lower():gsub("^lucide/", "") or "circle-dot"
	key = ICON_ALIASES[key] or key

	if Lucide then
		local ok, asset = pcall(Lucide.GetAsset, key, sizePx <= 48 and 48 or 256)
		if not ok then
			ok, asset = pcall(Lucide.GetAsset, "circle-dot", 48)
		end
		if ok and asset then
			return create("ImageLabel", {
				Name = key,
				Size = UDim2.fromOffset(sizePx, sizePx),
				BackgroundTransparency = 1,
				Image = asset.Url,
				ImageRectSize = asset.ImageRectSize,
				ImageRectOffset = asset.ImageRectOffset,
				ImageColor3 = color,
				ImageTransparency = transparency,
				ScaleType = Enum.ScaleType.Fit,
				Parent = parent,
			})
		end
	end

	-- Minimal fallback only when HttpGet is unavailable
	return create("Frame", {
		Size = UDim2.fromOffset(sizePx, sizePx),
		BackgroundTransparency = 1,
		Parent = parent,
	}, {
		create("Frame", {
			Size = UDim2.fromOffset(math.max(6, sizePx - 4), math.max(6, sizePx - 4)),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
		}, {
			create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			create("UIStroke", { Color = color, Transparency = transparency, Thickness = 1.4 }),
		}),
	})
end

local function attachMainIcon(hostFrame, win, initialOpts)
	local layer
	local currentIconInst
	local currentSpec
	local function ensureLayer()
		if layer then return layer end
		layer = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 0,
			Parent = hostFrame,
		}, { create("UICorner", { CornerRadius = UDim.new(0, 10) }) })
		return layer
	end
	local function apply(spec)
		if currentIconInst then currentIconInst:Destroy(); currentIconInst = nil end
		if not spec then
			currentSpec = nil
			if layer then layer:Destroy(); layer = nil end
			return
		end
		local hostLayer = ensureLayer()
		local cfg = type(spec) == "table" and spec or { Icon = spec }
		currentSpec = cfg
		local sz = cfg.Size or 68
		local transp = cfg.Transparency
		if transp == nil and cfg.Opacity ~= nil then
			transp = 1 - math.clamp(cfg.Opacity, 0, 1)
		end
		if transp == nil then transp = 0.84 end
		local col = cfg.Color or win.Theme.TextMuted
		local ic = buildIcon(hostLayer, cfg.Icon or "activity", col, sz, transp)
		local posMode = cfg.Position or "Right"
		local off = cfg.Offset or Vector2.new(-14, 0)
		if typeof(posMode) == "UDim2" then
			ic.AnchorPoint = cfg.AnchorPoint or Vector2.new(0.5, 0.5)
			ic.Position = posMode
		elseif posMode == "BottomRight" then
			ic.AnchorPoint = Vector2.new(1, 1)
			ic.Position = UDim2.new(1, off.X, 1, off.Y ~= 0 and off.Y or -8)
		elseif posMode == "TopRight" then
			ic.AnchorPoint = Vector2.new(1, 0)
			ic.Position = UDim2.new(1, off.X, 0, off.Y ~= 0 and off.Y or 8)
		else
			ic.AnchorPoint = Vector2.new(1, 0.5)
			ic.Position = UDim2.new(1, off.X, 0.5, off.Y)
		end
		currentIconInst = ic
	end
	win:_onThemeUpdate(function()
		if currentSpec and not currentSpec.Color then apply(currentSpec) end
	end)
	if initialOpts then apply(initialOpts) end
	return apply
end

local function setIconColor(icon, color)
	if not icon then return end
	if icon:IsA("ImageLabel") then
		tween(icon, TWEEN_FAST, { ImageColor3 = color })
	else
		local st = icon:FindFirstChildOfClass("UIStroke", true)
		if st then tween(st, TWEEN_FAST, { Color = color }) end
	end
end

--// Shared Selectable State Helper (used by both Dropdown and Picker)
local function createSelectionState(options, default, multi, maxSelect)
	local state = {
		Options = options or {},
		Multi = multi == true,
		MaxSelect = maxSelect or (multi and math.huge or 1),
		Selected = multi and {} or nil,
	}

	if state.Multi then
		local count = 0
		if type(default) == "table" then
			for k, v in pairs(default) do
				if count >= state.MaxSelect then break end
				if type(k) == "number" and type(v) == "string" then
					state.Selected[v] = true
					count += 1
				elseif type(k) == "string" and v == true then
					state.Selected[k] = true
					count += 1
				end
			end
		elseif type(default) == "string" then
			state.Selected[default] = true
		end
	else
		state.Selected = default or state.Options[1]
	end

	function state:Count()
		if not self.Multi then return self.Selected ~= nil and 1 or 0 end
		local c = 0
		for _, v in pairs(self.Selected) do if v then c += 1 end end
		return c
	end

	function state:IsSelected(opt)
		if self.Multi then return self.Selected[opt] == true end
		return self.Selected == opt
	end

	function state:Toggle(opt, allowEmpty)
		if self.Multi then
			if self.Selected[opt] then
				if not allowEmpty and self:Count() <= 1 then return false end
				self.Selected[opt] = nil
				return true
			else
				if self:Count() >= self.MaxSelect then return false, "max" end
				self.Selected[opt] = true
				return true
			end
		else
			self.Selected = opt
			return true
		end
	end

	function state:GetValue()
		if not self.Multi then return self.Selected end
		local list = {}
		for _, opt in ipairs(self.Options) do
			if self.Selected[opt] then table.insert(list, opt) end
		end
		return list
	end

	function state:Summary()
		if not self.Multi then return tostring(self.Selected or "Select...") end
		local list = self:GetValue()
		if #list == 0 then return "None"
		elseif #list <= 2 then return table.concat(list, ", ")
		end
		return string.format("%s, %s +%d", list[1], list[2], #list - 2)
	end

	return state
end

local function normalizeChartData(data, labels, defaultColor)
	local items = {}
	local maxVal, total = 0, 0
	for i, entry in ipairs(data or {}) do
		local label, val, col
		if type(entry) == "table" then
			label = tostring(entry.Label or entry.Name or entry[1] or i)
			val = tonumber(entry.Value or entry[2]) or 0
			col = entry.Color or defaultColor
		else
			label = (labels and labels[i]) or tostring(i)
			val = tonumber(entry) or 0
			col = defaultColor
		end
		maxVal = math.max(maxVal, val)
		total += math.max(0, val)
		table.insert(items, { Label = label, Value = val, Color = col })
	end
	return items, maxVal > 0 and maxVal or 1, total > 0 and total or 1
end

--// Container Mixin (shared by Section and Card)
local ContainerMixin = {}
ContainerMixin.__index = ContainerMixin

function ContainerMixin:_registerControl(row, title)
	table.insert(self._controls, {
		Row = row,
		SearchText = (title or ""):lower(),
	})
	return row
end

function ContainerMixin:Heading(opts)
	opts = opts or {}
	local win = self._window
	local customColor = opts.Color or opts.TextColor
	local size = opts.Size or opts.TextSize or 18
	local label = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, math.max(22, size + 4)),
		BackgroundTransparency = 1,
		Font = win.Theme.FontBold,
		Text = opts.Text or opts.Title or "Heading",
		TextSize = size,
		TextColor3 = customColor or win.Theme.TextPrimary,
		TextXAlignment = opts.Align or Enum.TextXAlignment.Left,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = self._container,
	})
	if not customColor then win:_bindTheme(label, "TextColor3", "TextPrimary") end
	self:_registerControl(label, label.Text)

	local api = {}
	function api:SetText(t) label.Text = t end
	function api:SetSize(s) label.TextSize = s end
	function api:SetColor(c) customColor = c; label.TextColor3 = c end
	return api
end

function ContainerMixin:Subheading(opts)
	opts = opts or {}
	local win = self._window
	local customColor = opts.Color or opts.TextColor
	local size = opts.Size or opts.TextSize or 12
	local label = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, math.max(16, size + 4)),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = opts.Text or opts.Title or "Subheading",
		TextSize = size,
		TextColor3 = customColor or win.Theme.TextMuted,
		TextXAlignment = opts.Align or Enum.TextXAlignment.Left,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = self._container,
	})
	if not customColor then win:_bindTheme(label, "TextColor3", "TextMuted") end
	self:_registerControl(label, label.Text)

	local api = {}
	function api:SetText(t) label.Text = t end
	function api:SetSize(s) label.TextSize = s end
	function api:SetColor(c) customColor = c; label.TextColor3 = c end
	return api
end

function ContainerMixin:Stat(opts)
	opts = opts or {}
	local win = self._window
	local wrap = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = self._container,
	}, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	local titleLbl = create("TextLabel", {
		Size = UDim2.new(1, -60, 0, 15),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = opts.Title or "Metric",
		TextSize = 12,
		TextColor3 = win.Theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = wrap,
	})
	win:_bindTheme(titleLbl, "TextColor3", "TextMuted")

	local valLbl = create("TextLabel", {
		Size = UDim2.new(1, -60, 0, 30),
		BackgroundTransparency = 1,
		Font = win.Theme.FontBold,
		Text = tostring(opts.Value or "0"),
		TextSize = opts.ValueSize or 26,
		TextColor3 = opts.ValueColor or win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = wrap,
	})
	if not opts.ValueColor then win:_bindTheme(valLbl, "TextColor3", "TextPrimary") end

	local deltaLbl = create("TextLabel", {
		Size = UDim2.new(1, -50, 0, 14),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = tostring(opts.Delta or ""),
		TextSize = 11,
		TextColor3 = opts.DeltaColor or Color3.fromRGB(52, 199, 89),
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = opts.Delta ~= nil and opts.Delta ~= "",
		Parent = wrap,
	})

	self:_registerControl(wrap, (opts.Title or "") .. " " .. tostring(opts.Value or ""))
	local api = {}
	function api:SetValue(v, delta, deltaCol)
		valLbl.Text = tostring(v)
		if delta ~= nil then
			deltaLbl.Text = tostring(delta)
			deltaLbl.Visible = delta ~= ""
		end
		if deltaCol then deltaLbl.TextColor3 = deltaCol end
	end
	return api
end

function ContainerMixin:Card(opts)
	opts = opts or {}
	local win = self._window
	local useBorder = opts.Border == true
	local divider = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = win.Theme.Divider,
		BorderSizePixel = 0,
		Visible = not useBorder and #self._controls > 0,
		Parent = self._container,
	})
	win:_bindTheme(divider, "BackgroundColor3", "Divider")

	local cardFrame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = win.Theme.SubCardBg,
		BackgroundTransparency = useBorder and 0 or 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = self._container,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 6) }),
		create("UIStroke", { Color = win.Theme.Border, Thickness = 1, Transparency = useBorder and 0 or 1 }),
	})
	win:_bindTheme(cardFrame, "BackgroundColor3", "SubCardBg")
	if useBorder then
		win:_bindTheme(cardFrame:FindFirstChildOfClass("UIStroke"), "Color", "Border")
	end

	-- Keep UIListLayout on an inner container so MainIcon's background layer never perturbs Card flow
	local cardInner = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = cardFrame,
	}, {
		create("UIPadding", {
			PaddingTop = UDim.new(0, useBorder and 8 or 2),
			PaddingBottom = UDim.new(0, useBorder and 8 or 2),
			PaddingLeft = UDim.new(0, useBorder and 12 or 0),
			PaddingRight = UDim.new(0, useBorder and 12 or 0),
		}),
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }),
	})

	if opts.Title then
		local t = create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			Font = win.Theme.FontBold,
			Text = opts.Title,
			TextSize = 13,
			TextColor3 = opts.TextColor or win.Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = cardInner,
		})
		if not opts.TextColor then win:_bindTheme(t, "TextColor3", "TextPrimary") end
	end
	if opts.Description then
		local d = create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Font = win.Theme.Font,
			Text = opts.Description,
			TextSize = 11,
			TextColor3 = win.Theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = cardInner,
		})
		win:_bindTheme(d, "TextColor3", "TextMuted")
	end

	self:_registerControl(cardFrame, (opts.Title or "") .. " " .. (opts.Description or ""))
	local setMainIconFn = attachMainIcon(cardFrame, win, opts.MainIcon)

	local cardApi = setmetatable({
		_window = win,
		_container = cardInner,
		_controls = {},
		Frame = cardFrame,
	}, ContainerMixin)
	function cardApi:SetMainIcon(iconOpts) setMainIconFn(iconOpts) end
	return cardApi
end

local function buildStyledButton(parent, win, bOpts, sizeUdim, posUdim)
	local title = bOpts.Title or bOpts.Text or "Button"
	local style = bOpts.Style
	local isPrimary = (style == "Primary")
	local isDanger = (style == "Danger" or style == "Destructive")
	local baseBg = isPrimary and win.Theme.Accent or win.Theme.ControlBg
	local baseStroke = isPrimary and win.Theme.Accent or (isDanger and win.Theme.Danger or win.Theme.Border)
	local baseText = bOpts.TextColor or (isPrimary and contrastOn(win.Theme.Accent) or (isDanger and win.Theme.Danger or win.Theme.TextPrimary))

	local btn = create("TextButton", {
		Size = sizeUdim,
		Position = posUdim or UDim2.fromOffset(0, 0),
		BackgroundColor3 = baseBg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = isPrimary and win.Theme.FontBold or win.Theme.Font,
		Text = title,
		TextSize = 12,
		TextColor3 = baseText,
		Parent = parent,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = baseStroke, Transparency = isDanger and 0.45 or 0, Thickness = 1 }),
	})
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	local scale = create("UIScale", { Scale = 1, Parent = btn })
	if isPrimary then
		win:_onThemeUpdate(function()
			btn.BackgroundColor3 = win.Theme.Accent
			btn.TextColor3 = contrastOn(win.Theme.Accent)
			stroke.Color = win.Theme.Accent
		end)
	else
		win:_bindTheme(btn, "BackgroundColor3", "ControlBg")
		if not isDanger then win:_bindTheme(stroke, "Color", "Border") end
		if not bOpts.TextColor and not isDanger then win:_bindTheme(btn, "TextColor3", "TextPrimary") end
	end

	btn.MouseEnter:Connect(function()
		if isPrimary then
			tween(btn, TWEEN_FAST, { BackgroundTransparency = 0.14 })
		else
			tween(btn, TWEEN_FAST, { BackgroundColor3 = win.Theme.ControlHover })
			tween(stroke, TWEEN_FAST, { Color = isDanger and win.Theme.Danger or win.Theme.BorderHover, Transparency = 0 })
		end
	end)
	btn.MouseLeave:Connect(function()
		if isPrimary then
			tween(btn, TWEEN_FAST, { BackgroundTransparency = 0 })
		else
			tween(btn, TWEEN_FAST, { BackgroundColor3 = win.Theme.ControlBg })
			tween(stroke, TWEEN_FAST, { Color = isDanger and win.Theme.Danger or win.Theme.Border, Transparency = isDanger and 0.45 or 0 })
		end
		tween(scale, TWEEN_FAST, { Scale = 1 })
	end)
	btn.MouseButton1Down:Connect(function()
		tween(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Scale = 0.98 })
	end)
	btn.MouseButton1Up:Connect(function()
		tween(scale, TWEEN_SPRING, { Scale = 1 })
	end)
	btn.MouseButton1Click:Connect(function()
		if bOpts.Callback then task.spawn(bOpts.Callback) end
	end)
	return btn
end

function ContainerMixin:Button(opts)
	opts = opts or {}
	local title = opts.Title or opts.Text or "Button"
	local btn = buildStyledButton(self._container, self._window, opts, UDim2.new(1, 0, 0, 32))
	self:_registerControl(btn, title)
	local api = { Instance = btn }
	function api:SetText(t) btn.Text = t end
	return api
end

function ContainerMixin:ButtonRow(buttons)
	buttons = buttons or {}
	local n = math.max(1, #buttons)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Parent = self._container,
	})
	local gap = 6
	local searchTerms = {}
	for i, bOpts in ipairs(buttons) do
		local wOff = -math.floor(gap * (n - 1) / n)
		local xOff = math.floor((i - 1) * gap / n) + (i - 1) * 2
		-- Even split across horizontal slots with clean 6px gaps
		local scaleW = 1 / n
		local btn = buildStyledButton(
			row,
			self._window,
			bOpts,
			UDim2.new(scaleW, -math.floor(gap * (n - 1) / n), 1, 0),
			UDim2.new((i - 1) * scaleW, (i > 1) and math.floor(gap / n) or 0, 0, 0)
		)
		table.insert(searchTerms, bOpts.Title or bOpts.Text or "")
	end
	self:_registerControl(row, table.concat(searchTerms, " "))
	return row
end

function ContainerMixin:Toggle(opts)
	opts = opts or {}
	local win = self._window
	local title = opts.Title or "Toggle"
	local state = opts.Default == true

	local row = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = self._container,
	})

	local leftOffset = 0
	if opts.Icon then
		local ic = buildIcon(row, opts.Icon, win.Theme.TextSecondary, 14)
		ic.Position = UDim2.new(0, 0, 0.5, -7)
		win:_bindTheme(ic, "ImageColor3", "TextSecondary")
		leftOffset = 20
	end

	local label = create("TextLabel", {
		Size = UDim2.new(1, -(42 + leftOffset), 1, 0),
		Position = UDim2.fromOffset(leftOffset, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = title,
		TextSize = 12,
		TextColor3 = opts.TextColor or win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if not opts.TextColor then win:_bindTheme(label, "TextColor3", "TextPrimary") end

	local track = create("Frame", {
		Size = UDim2.fromOffset(32, 16),
		Position = UDim2.new(1, -32, 0.5, -8),
		BackgroundColor3 = state and win.Theme.TrackOn or win.Theme.TrackOff,
		BorderSizePixel = 0,
		Parent = row,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local function getThumbColor(isOn)
		if not isOn then return win.Theme.Thumb end
		local tc = win.Theme.TrackOn
		local lum = 0.299 * tc.R + 0.587 * tc.G + 0.114 * tc.B
		return lum > 0.65 and win.Theme.WindowBg or win.Theme.Thumb
	end

	local thumb = create("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.fromOffset(state and 18 or 2, 2),
		BackgroundColor3 = getThumbColor(state),
		BorderSizePixel = 0,
		Parent = track,
	}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

	local function refresh(animate)
		local targetTrack = state and win.Theme.TrackOn or win.Theme.TrackOff
		local targetThumb = getThumbColor(state)
		local targetPos = UDim2.fromOffset(state and 18 or 2, 2)
		if animate then
			-- Separate color (Quad) and position (Quint, no Back overshoot) to avoid flicker
			tween(track, TWEEN_FAST, { BackgroundColor3 = targetTrack })
			tween(thumb, TWEEN_FAST, { BackgroundColor3 = targetThumb })
			tween(thumb, TWEEN_SMOOTH, { Position = targetPos })
		else
			track.BackgroundColor3 = targetTrack
			thumb.BackgroundColor3 = targetThumb
			thumb.Position = targetPos
		end
	end

	win:_onThemeUpdate(function() refresh(false) end)

	row.MouseEnter:Connect(function()
		if not opts.TextColor then tween(label, TWEEN_FAST, { TextColor3 = win.Theme.Accent }) end
	end)
	row.MouseLeave:Connect(function()
		if not opts.TextColor then tween(label, TWEEN_FAST, { TextColor3 = win.Theme.TextPrimary }) end
	end)
	row.MouseButton1Click:Connect(function()
		state = not state
		if opts.Flag then win.Flags[opts.Flag] = state end
		refresh(true)
		if opts.Callback then task.spawn(opts.Callback, state) end
	end)

	self:_registerControl(row, title)
	if opts.Flag then win.Flags[opts.Flag] = state end

	local api = {}
	function api:Set(val)
		state = val == true
		if opts.Flag then win.Flags[opts.Flag] = state end
		refresh(true)
		if opts.Callback then task.spawn(opts.Callback, state) end
	end
	function api:Get() return state end
	return api
end

function ContainerMixin:Slider(opts)
	opts = opts or {}
	local win = self._window
	local title = opts.Title or "Slider"
	local minV = opts.Min or 0
	local maxV = opts.Max or 100
	local step = opts.Step
	local decimals = opts.Decimals or (step and step < 1 and 2 or 0)
	local suffix = opts.Suffix or ""
	local val = snapStep(opts.Default or minV, minV, maxV, step, decimals)

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		Parent = self._container,
	})

	local icon = buildIcon(row, opts.Icon or "sliders-horizontal", win.Theme.TextMuted, 13)
	icon.Position = UDim2.fromOffset(0, 2)
	if icon:IsA("ImageLabel") then win:_bindTheme(icon, "ImageColor3", "TextMuted") end

	local label = create("TextLabel", {
		Size = UDim2.new(1, -80, 0, 16),
		Position = UDim2.fromOffset(18, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = title,
		TextSize = 12,
		TextColor3 = opts.TextColor or win.Theme.TextSecondary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if not opts.TextColor then win:_bindTheme(label, "TextColor3", "TextSecondary") end

	local valLabel = create("TextBox", {
		Size = UDim2.fromOffset(72, 18),
		Position = UDim2.new(1, -72, 0, -1),
		BackgroundColor3 = win.Theme.ControlBg,
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = win.Theme.MonoFont,
		Text = formatNumber(val, decimals) .. suffix,
		TextSize = 11,
		TextColor3 = win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 4) }),
		create("UIPadding", { PaddingRight = UDim.new(0, 5), PaddingLeft = UDim.new(0, 4) }),
	})
	win:_bindTheme(valLabel, "BackgroundColor3", "ControlBg")
	win:_bindTheme(valLabel, "TextColor3", "TextPrimary")

	local hitArea = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.fromOffset(0, 19),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = row,
	})

	local track = create("Frame", {
		Size = UDim2.new(1, 0, 0, 4),
		Position = UDim2.new(0, 0, 0.5, -2),
		BackgroundColor3 = win.Theme.TrackOff,
		BorderSizePixel = 0,
		Parent = hitArea,
	}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	win:_bindTheme(track, "BackgroundColor3", "TrackOff")

	local ratio = maxV > minV and ((val - minV) / (maxV - minV)) or 0
	local fill = create("Frame", {
		Size = UDim2.new(ratio, 0, 1, 0),
		BackgroundColor3 = win.Theme.Accent,
		BorderSizePixel = 0,
		Parent = track,
	}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	win:_bindTheme(fill, "BackgroundColor3", "Accent")

	local thumb = create("Frame", {
		Size = UDim2.fromOffset(10, 10),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(ratio, 0, 0.5, 0),
		BackgroundColor3 = win.Theme.Thumb,
		BorderSizePixel = 0,
		Parent = track,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		create("UIStroke", { Color = win.Theme.WindowBg, Thickness = 1.5 }),
	})
	win:_bindTheme(thumb, "BackgroundColor3", "Thumb")

	local function applyValue(newVal, fireCb, animate)
		val = snapStep(newVal, minV, maxV, step, decimals)
		local r = maxV > minV and ((val - minV) / (maxV - minV)) or 0
		if animate then
			tween(fill, TWEEN_FAST, { Size = UDim2.new(r, 0, 1, 0) })
			tween(thumb, TWEEN_FAST, { Position = UDim2.new(r, 0, 0.5, 0) })
		else
			fill.Size = UDim2.new(r, 0, 1, 0)
			thumb.Position = UDim2.new(r, 0, 0.5, 0)
		end
		valLabel.Text = formatNumber(val, decimals) .. suffix
		if opts.Flag then win.Flags[opts.Flag] = val end
		if fireCb and opts.Callback then task.spawn(opts.Callback, val) end
	end

	local dragging = false
	local function updateFromMouse(x, animate)
		local absX = track.AbsolutePosition.X
		local absW = math.max(1, track.AbsoluteSize.X)
		local pct = math.clamp((x - absX) / absW, 0, 1)
		applyValue(minV + (maxV - minV) * pct, true, animate)
	end

	hitArea.MouseEnter:Connect(function()
		tween(thumb, TWEEN_SPRING, { Size = UDim2.fromOffset(13, 13) })
	end)
	hitArea.MouseLeave:Connect(function()
		if not dragging then tween(thumb, TWEEN_FAST, { Size = UDim2.fromOffset(10, 10) }) end
	end)
	hitArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			tween(thumb, TWEEN_SPRING, { Size = UDim2.fromOffset(14, 14) })
			updateFromMouse(input.Position.X, true)
		end
	end)
	win:_trackConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromMouse(input.Position.X, false)
		end
	end))
	win:_trackConn(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			tween(thumb, TWEEN_FAST, { Size = UDim2.fromOffset(10, 10) })
		end
	end))

	valLabel.Focused:Connect(function()
		valLabel.Text = formatNumber(val, decimals)
		tween(valLabel, TWEEN_FAST, { BackgroundTransparency = 0 })
	end)
	valLabel.FocusLost:Connect(function()
		tween(valLabel, TWEEN_FAST, { BackgroundTransparency = 0.65 })
		local parsed = tonumber((valLabel.Text:gsub("[^%d%.%-]", "")))
		if parsed then
			applyValue(parsed, true, true)
		else
			valLabel.Text = formatNumber(val, decimals) .. suffix
		end
	end)

	self:_registerControl(row, title)
	if opts.Flag then win.Flags[opts.Flag] = val end

	local api = {}
	function api:Set(v) applyValue(v, true, true) end
	function api:Get() return val end
	return api
end

function ContainerMixin:Stepper(opts)
	opts = opts or {}
	local win = self._window
	local title = opts.Title or "Stepper"
	local minV = opts.Min or 0
	local maxV = opts.Max or 100
	local step = opts.Step or 1
	local decimals = opts.Decimals or (step < 1 and 2 or 0)
	local val = snapStep(opts.Default ~= nil and opts.Default or minV, minV, maxV, step, decimals)

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Parent = self._container,
	})

	local label = create("TextLabel", {
		Size = UDim2.new(1, -124, 1, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = title,
		TextSize = 12,
		TextColor3 = opts.TextColor or win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if not opts.TextColor then win:_bindTheme(label, "TextColor3", "TextPrimary") end

	local box = create("Frame", {
		Size = UDim2.fromOffset(116, 26),
		Position = UDim2.new(1, -116, 0.5, -13),
		BackgroundColor3 = win.Theme.ControlBg,
		BorderSizePixel = 0,
		Parent = row,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
	})
	win:_bindTheme(box, "BackgroundColor3", "ControlBg")
	win:_bindTheme(box:FindFirstChildOfClass("UIStroke"), "Color", "Border")

	local minusBtn = create("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = box,
	})
	local minusIc = buildIcon(minusBtn, "minus", win.Theme.TextSecondary, 12)
	minusIc.AnchorPoint = Vector2.new(0.5, 0.5)
	minusIc.Position = UDim2.fromScale(0.5, 0.5)

	local valueInput = create("TextBox", {
		Size = UDim2.new(1, -52, 1, 0),
		Position = UDim2.fromOffset(26, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.MonoFont,
		Text = formatNumber(val, decimals),
		TextSize = 12,
		TextColor3 = win.Theme.TextPrimary,
		ClearTextOnFocus = false,
		Parent = box,
	})
	win:_bindTheme(valueInput, "TextColor3", "TextPrimary")

	local plusBtn = create("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -26, 0, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = box,
	})
	local plusIc = buildIcon(plusBtn, "plus", win.Theme.TextSecondary, 12)
	plusIc.AnchorPoint = Vector2.new(0.5, 0.5)
	plusIc.Position = UDim2.fromScale(0.5, 0.5)

	for _, pair in ipairs({ { minusBtn, minusIc }, { plusBtn, plusIc } }) do
		pair[1].MouseEnter:Connect(function() setIconColor(pair[2], win.Theme.Accent) end)
		pair[1].MouseLeave:Connect(function() setIconColor(pair[2], win.Theme.TextSecondary) end)
	end

	local function applyValue(newVal, fireCb)
		val = snapStep(newVal, minV, maxV, step, decimals)
		valueInput.Text = formatNumber(val, decimals)
		if opts.Flag then win.Flags[opts.Flag] = val end
		if fireCb and opts.Callback then task.spawn(opts.Callback, val) end
	end

	minusBtn.MouseButton1Click:Connect(function() applyValue(val - step, true) end)
	plusBtn.MouseButton1Click:Connect(function() applyValue(val + step, true) end)
	valueInput.FocusLost:Connect(function()
		local n = tonumber(valueInput.Text)
		if n then applyValue(n, true) else valueInput.Text = formatNumber(val, decimals) end
	end)

	self:_registerControl(row, title)
	if opts.Flag then win.Flags[opts.Flag] = val end

	local api = {}
	function api:Set(v) applyValue(v, true) end
	function api:Get() return val end
	function api:SetStep(newStep)
		step = newStep
		decimals = step < 1 and 2 or 0
		applyValue(val, false)
	end
	return api
end

function ContainerMixin:Dropdown(opts)
	opts = opts or {}
	local win = self._window
	local title = opts.Title or "Dropdown"
	local multi = opts.Multi == true
	local maxSel = opts.Multis or opts.Max or opts.MaxSelect
	local sel = createSelectionState(opts.Options or {}, opts.Default, multi, maxSel)

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		Parent = self._container,
	})

	local label = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = title,
		TextSize = 11,
		TextColor3 = opts.TextColor or win.Theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	if not opts.TextColor then win:_bindTheme(label, "TextColor3", "TextMuted") end

	local hasAction = opts.ActionIcon ~= nil and opts.ActionCallback ~= nil
	local trigger = create("TextButton", {
		Size = UDim2.new(1, hasAction and -36 or 0, 0, 32),
		Position = UDim2.fromOffset(0, 19),
		BackgroundColor3 = win.Theme.ControlBg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = row,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
	})
	local trigStroke = trigger:FindFirstChildOfClass("UIStroke")
	win:_bindTheme(trigger, "BackgroundColor3", "ControlBg")
	win:_bindTheme(trigStroke, "Color", "Border")

	if hasAction then
		local actBtn = create("TextButton", {
			Size = UDim2.fromOffset(32, 32),
			Position = UDim2.new(1, -32, 0, 19),
			BackgroundColor3 = win.Theme.ControlBg,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Parent = row,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 5) }),
			create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
		})
		local actStroke = actBtn:FindFirstChildOfClass("UIStroke")
		win:_bindTheme(actBtn, "BackgroundColor3", "ControlBg")
		win:_bindTheme(actStroke, "Color", "Border")
		local actIcon = buildIcon(actBtn, opts.ActionIcon, win.Theme.TextSecondary, 14)
		actIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		actIcon.Position = UDim2.fromScale(0.5, 0.5)
		if actIcon:IsA("ImageLabel") then win:_bindTheme(actIcon, "ImageColor3", "TextSecondary") end
		actBtn.MouseEnter:Connect(function()
			tween(actBtn, TWEEN_FAST, { BackgroundColor3 = win.Theme.ControlHover })
			tween(actStroke, TWEEN_FAST, { Color = win.Theme.BorderHover })
		end)
		actBtn.MouseLeave:Connect(function()
			tween(actBtn, TWEEN_FAST, { BackgroundColor3 = win.Theme.ControlBg })
			tween(actStroke, TWEEN_FAST, { Color = win.Theme.Border })
		end)
		actBtn.MouseButton1Click:Connect(function()
			task.spawn(opts.ActionCallback)
		end)
	end

	local hasLeadIcon = opts.Icon ~= nil
	local textLeft = 10
	if hasLeadIcon then
		local leadIcon = buildIcon(trigger, opts.Icon, win.Theme.TextMuted, 14)
		leadIcon.Position = UDim2.new(0, 10, 0.5, -7)
		if leadIcon:IsA("ImageLabel") then win:_bindTheme(leadIcon, "ImageColor3", "TextMuted") end
		textLeft = 30
	end

	local function summaryOrPlaceholder()
		if (multi and #sel:GetValue() == 0) or (not multi and sel:GetValue() == nil) then
			return opts.Placeholder or sel:Summary(), true
		end
		return sel:Summary(), false
	end

	local initTxt, isEmpty = summaryOrPlaceholder()
	local valText = create("TextLabel", {
		Size = UDim2.new(1, -(textLeft + 30), 1, 0),
		Position = UDim2.fromOffset(textLeft, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = initTxt,
		TextSize = 12,
		TextColor3 = isEmpty and win.Theme.TextMuted or win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = trigger,
	})
	win:_bindTheme(valText, "TextColor3", isEmpty and "TextMuted" or "TextPrimary")

	local chevron = buildIcon(trigger, "chevron-down", win.Theme.TextMuted, 14)
	chevron.AnchorPoint = Vector2.new(0.5, 0.5)
	chevron.Position = UDim2.new(1, -14, 0.5, 0)
	if chevron:IsA("ImageLabel") then win:_bindTheme(chevron, "ImageColor3", "TextMuted") end

	trigger.MouseEnter:Connect(function()
		tween(trigger, TWEEN_FAST, { BackgroundColor3 = win.Theme.ControlHover })
		tween(trigStroke, TWEEN_FAST, { Color = win.Theme.BorderHover })
	end)
	trigger.MouseLeave:Connect(function()
		tween(trigger, TWEEN_FAST, { BackgroundColor3 = win.Theme.ControlBg })
		if win._popupOwner ~= trigger then
			tween(trigStroke, TWEEN_FAST, { Color = win.Theme.Border })
		end
	end)

	local function refreshLabel()
		local txt, empty = summaryOrPlaceholder()
		valText.Text = txt
		valText.TextColor3 = empty and win.Theme.TextMuted or win.Theme.TextPrimary
		if opts.Flag then win.Flags[opts.Flag] = sel:GetValue() end
	end

	trigger.MouseButton1Click:Connect(function()
		if win._popupOwner == trigger then
			win:_closePopup()
			return
		end

		local menuWidth = math.max(180, trigger.AbsoluteSize.X)
		local itemCount = #sel.Options
		local headerH = (multi and maxSel and maxSel < math.huge) and 24 or 0
		local listH = math.min(180, itemCount * 28 + math.max(0, itemCount - 1) * 2)
		local targetH = headerH + listH + 10

		tween(chevron, TWEEN_FAST, { Rotation = 180 })
		tween(trigStroke, TWEEN_FAST, { Color = win.Theme.BorderHover })

		win:_openAnimatedMenu(trigger, menuWidth, targetH, function(menu)
			local limitLbl
			if headerH > 0 then
				local hdrRow = create("Frame", {
					Size = UDim2.new(1, 0, 0, 20),
					BackgroundTransparency = 1,
					Parent = menu,
				})
				limitLbl = create("TextLabel", {
					Name = "LimitHeader",
					Size = UDim2.new(1, -8, 0, 16),
					Position = UDim2.fromOffset(6, 0),
					BackgroundTransparency = 1,
					Font = win.Theme.Font,
					Text = string.format("Max %d  (%d/%d)", maxSel, sel:Count(), maxSel),
					TextSize = 10,
					TextColor3 = win.Theme.TextMuted,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = hdrRow,
				})
				create("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.new(0, 0, 1, -1),
					BackgroundColor3 = win.Theme.Divider,
					BorderSizePixel = 0,
					Parent = hdrRow,
				})
			end

			local scroll = create("ScrollingFrame", {
				Size = UDim2.new(1, 0, 0, listH),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 2,
				ScrollBarImageColor3 = win.Theme.BorderHover,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				Parent = menu,
			}, {
				create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
			})

			local optRows = {}
			local function syncOptionVisuals()
				for _, entry in ipairs(optRows) do
					local active = sel:IsSelected(entry.Opt)
					tween(entry.Btn, TWEEN_FAST, {
						BackgroundColor3 = active and Color3.fromRGB(38, 38, 44) or win.Theme.PopupBg,
					})
					entry.Txt.Font = active and win.Theme.FontBold or win.Theme.Font
					pcall(function() entry.Txt.FontFace = active and INTER_BOLD or INTER_REGULAR end)
					tween(entry.Txt, TWEEN_FAST, {
						TextColor3 = active and win.Theme.TextPrimary or win.Theme.TextSecondary,
					})
					if entry.CheckIcon:IsA("ImageLabel") then
						tween(entry.CheckIcon, TWEEN_FAST, { ImageTransparency = active and 0 or 1 })
					else
						entry.CheckIcon.Visible = active
					end
				end
				if limitLbl and maxSel then
					limitLbl.Text = string.format("Max %d  (%d/%d)", maxSel, sel:Count(), maxSel)
				end
			end

			for _, opt in ipairs(sel.Options) do
				local active = sel:IsSelected(opt)
				local optBtn = create("TextButton", {
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundColor3 = active and Color3.fromRGB(38, 38, 44) or win.Theme.PopupBg,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Text = "",
					Parent = scroll,
				}, { create("UICorner", { CornerRadius = UDim.new(0, 5) }) })

				local optTxt = create("TextLabel", {
					Size = UDim2.new(1, -34, 1, 0),
					Position = UDim2.fromOffset(10, 0),
					BackgroundTransparency = 1,
					Font = active and win.Theme.FontBold or win.Theme.Font,
					Text = tostring(opt),
					TextSize = 12,
					TextColor3 = active and win.Theme.TextPrimary or win.Theme.TextSecondary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Parent = optBtn,
				})

				local chk = buildIcon(optBtn, "check", win.Theme.Accent, 13, active and 0 or 1)
				chk.Position = UDim2.new(1, -21, 0.5, -6)
				if not chk:IsA("ImageLabel") then chk.Visible = active end

				table.insert(optRows, { Opt = opt, Btn = optBtn, Txt = optTxt, CheckIcon = chk })

				optBtn.MouseEnter:Connect(function()
					if not sel:IsSelected(opt) then
						tween(optBtn, TWEEN_FAST, { BackgroundColor3 = Color3.fromRGB(30, 30, 35) })
						tween(optTxt, TWEEN_FAST, { TextColor3 = win.Theme.TextPrimary })
					end
				end)
				optBtn.MouseLeave:Connect(function()
					if not sel:IsSelected(opt) then
						tween(optBtn, TWEEN_FAST, { BackgroundColor3 = win.Theme.PopupBg })
						tween(optTxt, TWEEN_FAST, { TextColor3 = win.Theme.TextSecondary })
					end
				end)
				optBtn.MouseButton1Click:Connect(function()
					local ok = sel:Toggle(opt, opts.AllowEmpty)
					if ok then
						refreshLabel()
						syncOptionVisuals()
						if opts.Callback then task.spawn(opts.Callback, sel:GetValue()) end
						if not multi then win:_closePopup() end
					end
				end)
			end
		end, function()
			if chevron.Parent then tween(chevron, TWEEN_FAST, { Rotation = 0 }) end
			if trigStroke.Parent then tween(trigStroke, TWEEN_FAST, { Color = win.Theme.Border }) end
		end)
	end)

	self:_registerControl(row, title)
	if opts.Flag then win.Flags[opts.Flag] = sel:GetValue() end

	local api = {}
	function api:Set(val)
		if multi and type(val) == "table" then
			sel.Selected = {}
			local c = 0
			for _, v in ipairs(val) do
				if maxSel and c >= maxSel then break end
				sel.Selected[v] = true
				c += 1
			end
		else
			sel.Selected = val
		end
		refreshLabel()
		if opts.Callback then task.spawn(opts.Callback, sel:GetValue()) end
	end
	function api:Get() return sel:GetValue() end
	function api:SetOptions(newOpts)
		sel.Options = newOpts or {}
		refreshLabel()
	end
	return api
end

function ContainerMixin:Picker(opts)
	opts = opts or {}
	local win = self._window
	local title = opts.Title or "Picker"
	local multi = opts.Multi == true
	local maxSel = opts.Multis or opts.Max or opts.MaxSelect
	local sel = createSelectionState(opts.Options or {}, opts.Default, multi, maxSel)

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = self._container,
	}, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
	})

	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Parent = row,
	})
	local titleLbl = create("TextLabel", {
		Size = UDim2.new(0.7, 0, 1, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = title,
		TextSize = 12,
		TextColor3 = opts.TextColor or win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})
	if not opts.TextColor then win:_bindTheme(titleLbl, "TextColor3", "TextPrimary") end

	local countLbl = create("TextLabel", {
		Size = UDim2.new(0.3, 0, 1, 0),
		Position = UDim2.new(0.7, 0, 0, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.MonoFont,
		Text = multi and (maxSel and string.format("%d/%d", sel:Count(), maxSel) or tostring(sel:Count())) or "",
		TextSize = 11,
		TextColor3 = win.Theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = header,
	})
	win:_bindTheme(countLbl, "TextColor3", "TextMuted")

	local grid = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local buttons = {}
	local function chipStyle(active)
		if active then
			return win.Theme.Accent, contrastOn(win.Theme.Accent), win.Theme.Accent, 0
		end
		return win.Theme.ControlBg, win.Theme.TextSecondary, win.Theme.BorderHover, 0.25
	end

	local function refreshChips(animate)
		if multi then
			countLbl.Text = maxSel and string.format("%d/%d", sel:Count(), maxSel) or tostring(sel:Count())
		end
		for opt, info in pairs(buttons) do
			local active = sel:IsSelected(opt)
			local bg, tc, sc, st = chipStyle(active)
			if animate then
				tween(info.Btn, TWEEN_FAST, { BackgroundColor3 = bg, TextColor3 = tc })
				tween(info.Stroke, TWEEN_FAST, { Color = sc, Transparency = st })
			else
				info.Btn.BackgroundColor3 = bg
				info.Btn.TextColor3 = tc
				info.Stroke.Color = sc
				info.Stroke.Transparency = st
			end
		end
		if opts.Flag then win.Flags[opts.Flag] = sel:GetValue() end
	end

	local function rebuildOptions()
		for _, child in ipairs(grid:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		buttons = {}
		for _, opt in ipairs(sel.Options) do
			local active = sel:IsSelected(opt)
			local bg, tc, sc, st = chipStyle(active)
			local labelStr = tostring(opt)
			local textW = TextService:GetTextSize(labelStr, 11, win.Theme.FontBold, Vector2.new(1000, 26)).X
			local chip = create("TextButton", {
				Size = UDim2.fromOffset(math.ceil(textW) + 24, 26),
				BackgroundColor3 = bg,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = win.Theme.FontBold,
				Text = labelStr,
				TextSize = 11,
				TextColor3 = tc,
				Parent = grid,
			}, {
				create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				create("UIStroke", { Color = sc, Transparency = st, Thickness = 1 }),
			})
			local stroke = chip:FindFirstChildOfClass("UIStroke")
			buttons[opt] = { Btn = chip, Stroke = stroke }

			chip.MouseEnter:Connect(function()
				if not sel:IsSelected(opt) then
					tween(chip, TWEEN_FAST, { BackgroundColor3 = win.Theme.ControlHover, TextColor3 = win.Theme.TextPrimary })
					tween(stroke, TWEEN_FAST, { Transparency = 0 })
				end
			end)
			chip.MouseLeave:Connect(function()
				if not sel:IsSelected(opt) then
					local ubg, utc, usc, ust = chipStyle(false)
					tween(chip, TWEEN_FAST, { BackgroundColor3 = ubg, TextColor3 = utc })
					tween(stroke, TWEEN_FAST, { Color = usc, Transparency = ust })
				end
			end)
			chip.MouseButton1Click:Connect(function()
				if sel:Toggle(opt, opts.AllowEmpty) then
					refreshChips(true)
					if opts.Callback then task.spawn(opts.Callback, sel:GetValue()) end
				end
			end)
		end
	end

	win:_onThemeUpdate(function() refreshChips(false) end)
	rebuildOptions()

	self:_registerControl(row, title)
	if opts.Flag then win.Flags[opts.Flag] = sel:GetValue() end

	local api = {}
	function api:Set(val)
		if multi and type(val) == "table" then
			sel.Selected = {}
			local c = 0
			for _, v in ipairs(val) do
				if maxSel and c >= maxSel then break end
				sel.Selected[v] = true
				c += 1
			end
		else
			sel.Selected = val
		end
		refreshChips(true)
		if opts.Callback then task.spawn(opts.Callback, sel:GetValue()) end
	end
	function api:Get() return sel:GetValue() end
	function api:SetOptions(newOpts)
		sel.Options = newOpts or {}
		rebuildOptions()
	end
	return api
end

function ContainerMixin:ColorPicker(opts)
	opts = opts or {}
	local win = self._window
	local title = opts.Title or "Color"
	local color = opts.Default or Color3.fromRGB(255, 255, 255)
	local displayFormat = (opts.Format == "RGB" or opts.Format == "HEX") and opts.Format or "HEX"
	local h, s, v = Color3.toHSV(color)

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Parent = self._container,
	})

	local label = create("TextLabel", {
		Size = UDim2.new(1, -104, 1, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = title,
		TextSize = 12,
		TextColor3 = opts.TextColor or win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if not opts.TextColor then win:_bindTheme(label, "TextColor3", "TextPrimary") end

	local previewBtn = create("TextButton", {
		Size = UDim2.fromOffset(98, 24),
		Position = UDim2.new(1, -98, 0.5, -12),
		BackgroundColor3 = win.Theme.ControlBg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = row,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
	})
	local pStroke = previewBtn:FindFirstChildOfClass("UIStroke")
	win:_bindTheme(previewBtn, "BackgroundColor3", "ControlBg")
	win:_bindTheme(pStroke, "Color", "Border")

	local swatch = create("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromOffset(5, 5),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Parent = previewBtn,
	}, { create("UICorner", { CornerRadius = UDim.new(0, 3) }) })

	local function formatColorText(c)
		if displayFormat == "RGB" then
			return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
		end
		return colorToHex(c)
	end

	local codeLabel = create("TextLabel", {
		Size = UDim2.new(1, -28, 1, 0),
		Position = UDim2.fromOffset(24, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.MonoFont,
		Text = formatColorText(color),
		TextSize = 10,
		TextColor3 = win.Theme.TextSecondary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = previewBtn,
	})
	win:_bindTheme(codeLabel, "TextColor3", "TextSecondary")

	previewBtn.MouseEnter:Connect(function() tween(pStroke, TWEEN_FAST, { Color = win.Theme.BorderHover }) end)
	previewBtn.MouseLeave:Connect(function() tween(pStroke, TWEEN_FAST, { Color = win.Theme.Border }) end)

	local function setColor(newColor, fireCb)
		color = newColor
		h, s, v = Color3.toHSV(color)
		swatch.BackgroundColor3 = color
		codeLabel.Text = formatColorText(color)
		if opts.Flag then win.Flags[opts.Flag] = color end
		if fireCb and opts.Callback then task.spawn(opts.Callback, color) end
	end

	previewBtn.MouseButton1Click:Connect(function()
		if win._popupOwner == previewBtn then
			win:_closePopup()
			return
		end
		win:_openPopup(previewBtn, 232, function(popup)
			local modeRow = create("Frame", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				Parent = popup,
			})
			local rgbTab = create("TextButton", {
				Size = UDim2.new(0.5, -2, 1, 0),
				BackgroundColor3 = displayFormat == "RGB" and win.Theme.TrackOff or win.Theme.ControlBg,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = win.Theme.FontBold,
				Text = "RGB",
				TextSize = 11,
				TextColor3 = displayFormat == "RGB" and win.Theme.Accent or win.Theme.TextMuted,
				Parent = modeRow,
			}, { create("UICorner", { CornerRadius = UDim.new(0, 4) }) })

			local hexTab = create("TextButton", {
				Size = UDim2.new(0.5, -2, 1, 0),
				Position = UDim2.new(0.5, 2, 0, 0),
				BackgroundColor3 = displayFormat == "HEX" and win.Theme.TrackOff or win.Theme.ControlBg,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = win.Theme.FontBold,
				Text = "HEX",
				TextSize = 11,
				TextColor3 = displayFormat == "HEX" and win.Theme.Accent or win.Theme.TextMuted,
				Parent = modeRow,
			}, { create("UICorner", { CornerRadius = UDim.new(0, 4) }) })

			local svArea = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 128),
				BackgroundColor3 = Color3.fromHSV(h, 1, 1),
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				ClipsDescendants = true,
				Parent = popup,
			}, {
				create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, {
					create("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
				}),
				create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, {
					create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
				}),
			})

			local svCursor = create("Frame", {
				Size = UDim2.fromOffset(10, 10),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(s, 1 - v),
				BackgroundTransparency = 1,
				ZIndex = 3,
				Parent = svArea,
			}, {
				create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.6 }),
			})

			local hueBar = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				Parent = popup,
			}, {
				create("UICorner", { CornerRadius = UDim.new(0, 4) }),
				create("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
						ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
						ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
						ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
						ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
					}),
				}),
			})

			local hueCursor = create("Frame", {
				Size = UDim2.fromOffset(5, 16),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(h, 0, 0.5, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Parent = hueBar,
			}, { create("UICorner", { CornerRadius = UDim.new(0, 2) }) })

			local inputContainer = create("Frame", {
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundTransparency = 1,
				Parent = popup,
			})

			local hexBox = create("TextBox", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = win.Theme.ControlBg,
				BorderSizePixel = 0,
				Font = win.Theme.MonoFont,
				Text = colorToHex(color),
				TextSize = 12,
				TextColor3 = win.Theme.TextPrimary,
				Visible = displayFormat == "HEX",
				Parent = inputContainer,
			}, {
				create("UICorner", { CornerRadius = UDim.new(0, 4) }),
				create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
			})

			local rgbRow = create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Visible = displayFormat == "RGB",
				Parent = inputContainer,
			}, {
				create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }),
			})

			local rgbBoxes = {}
			for i, comp in ipairs({ "R", "G", "B" }) do
				rgbBoxes[i] = create("TextBox", {
					Size = UDim2.new(0.333, -3, 1, 0),
					BackgroundColor3 = win.Theme.ControlBg,
					BorderSizePixel = 0,
					Font = win.Theme.MonoFont,
					Text = tostring(math.round(color[comp] * 255)),
					PlaceholderText = comp,
					TextSize = 11,
					TextColor3 = win.Theme.TextPrimary,
					Parent = rgbRow,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 4) }),
					create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
				})
			end

			local function syncPopupUI()
				svArea.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svCursor.Position = UDim2.fromScale(s, 1 - v)
				hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
				hexBox.Text = colorToHex(color)
				rgbBoxes[1].Text = tostring(math.round(color.R * 255))
				rgbBoxes[2].Text = tostring(math.round(color.G * 255))
				rgbBoxes[3].Text = tostring(math.round(color.B * 255))
			end

			local function setMode(mode)
				displayFormat = mode
				hexBox.Visible = mode == "HEX"
				rgbRow.Visible = mode == "RGB"
				tween(rgbTab, TWEEN_FAST, {
					BackgroundColor3 = mode == "RGB" and win.Theme.TrackOff or win.Theme.ControlBg,
					TextColor3 = mode == "RGB" and win.Theme.Accent or win.Theme.TextMuted,
				})
				tween(hexTab, TWEEN_FAST, {
					BackgroundColor3 = mode == "HEX" and win.Theme.TrackOff or win.Theme.ControlBg,
					TextColor3 = mode == "HEX" and win.Theme.Accent or win.Theme.TextMuted,
				})
				codeLabel.Text = formatColorText(color)
			end

			rgbTab.MouseButton1Click:Connect(function() setMode("RGB") end)
			hexTab.MouseButton1Click:Connect(function() setMode("HEX") end)

			hexBox.FocusLost:Connect(function()
				local parsed = hexToColor(hexBox.Text)
				if parsed then setColor(parsed, true) end
				syncPopupUI()
			end)
			for _, box in ipairs(rgbBoxes) do
				box.FocusLost:Connect(function()
					local r = math.clamp(tonumber(rgbBoxes[1].Text) or 0, 0, 255)
					local g = math.clamp(tonumber(rgbBoxes[2].Text) or 0, 0, 255)
					local b = math.clamp(tonumber(rgbBoxes[3].Text) or 0, 0, 255)
					setColor(Color3.fromRGB(r, g, b), true)
					syncPopupUI()
				end)
			end

			local dragMode = nil
			local function handleMove(pos)
				if dragMode == "sv" then
					s = math.clamp((pos.X - svArea.AbsolutePosition.X) / math.max(1, svArea.AbsoluteSize.X), 0, 1)
					v = 1 - math.clamp((pos.Y - svArea.AbsolutePosition.Y) / math.max(1, svArea.AbsoluteSize.Y), 0, 1)
					setColor(Color3.fromHSV(h, s, v), true)
					syncPopupUI()
				elseif dragMode == "hue" then
					h = math.clamp((pos.X - hueBar.AbsolutePosition.X) / math.max(1, hueBar.AbsoluteSize.X), 0, 0.999)
					setColor(Color3.fromHSV(h, s, v), true)
					syncPopupUI()
				end
			end

			svArea.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragMode = "sv"; handleMove(inp.Position) end
			end)
			hueBar.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragMode = "hue"; handleMove(inp.Position) end
			end)
			local moveConn = UserInputService.InputChanged:Connect(function(inp)
				if dragMode and inp.UserInputType == Enum.UserInputType.MouseMovement then handleMove(inp.Position) end
			end)
			local endConn = UserInputService.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragMode = nil end
			end)
			popup.Destroying:Connect(function() moveConn:Disconnect(); endConn:Disconnect() end)
		end)
	end)

	self:_registerControl(row, title)
	if opts.Flag then win.Flags[opts.Flag] = color end

	local api = {}
	function api:Set(c) setColor(c, true) end
	function api:Get() return color end
	function api:SetFormat(fmt)
		if fmt == "RGB" or fmt == "HEX" then
			displayFormat = fmt
			codeLabel.Text = formatColorText(color)
		end
	end
	return api
end

function ContainerMixin:Keybind(opts)
	opts = opts or {}
	local win = self._window
	local title = opts.Title or "Keybind"
	local currentKey = opts.Default
	local listening = false

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Parent = self._container,
	})

	local label = create("TextLabel", {
		Size = UDim2.new(1, -104, 1, 0),
		BackgroundTransparency = 1,
		Font = win.Theme.Font,
		Text = title,
		TextSize = 12,
		TextColor3 = opts.TextColor or win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if not opts.TextColor then win:_bindTheme(label, "TextColor3", "TextPrimary") end

	local keyBtn = create("TextButton", {
		Size = UDim2.fromOffset(96, 24),
		Position = UDim2.new(1, -96, 0.5, -12),
		BackgroundColor3 = win.Theme.ControlBg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = win.Theme.Font,
		Text = formatKeyName(currentKey),
		TextSize = 11,
		TextColor3 = win.Theme.TextSecondary,
		Parent = row,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
	})
	local kStroke = keyBtn:FindFirstChildOfClass("UIStroke")
	win:_bindTheme(keyBtn, "BackgroundColor3", "ControlBg")
	win:_bindTheme(kStroke, "Color", "Border")
	win:_bindTheme(keyBtn, "TextColor3", "TextSecondary")

	keyBtn.MouseEnter:Connect(function() tween(kStroke, TWEEN_FAST, { Color = win.Theme.BorderHover }) end)
	keyBtn.MouseLeave:Connect(function() if not listening then tween(kStroke, TWEEN_FAST, { Color = win.Theme.Border }) end end)
	keyBtn.MouseButton1Click:Connect(function()
		listening = true
		keyBtn.Text = "..."
		tween(kStroke, TWEEN_FAST, { Color = win.Theme.Accent })
	end)

	win:_trackConn(UserInputService.InputBegan:Connect(function(input, gpe)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				currentKey = (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace) and nil or input.KeyCode
				listening = false
				keyBtn.Text = formatKeyName(currentKey)
				tween(kStroke, TWEEN_FAST, { Color = win.Theme.Border })
				if opts.Flag then win.Flags[opts.Flag] = currentKey end
				if opts.Callback then task.spawn(opts.Callback, currentKey) end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
				currentKey = input.UserInputType
				listening = false
				keyBtn.Text = formatKeyName(currentKey)
				tween(kStroke, TWEEN_FAST, { Color = win.Theme.Border })
				if opts.Flag then win.Flags[opts.Flag] = currentKey end
				if opts.Callback then task.spawn(opts.Callback, currentKey) end
			end
			return
		end
		if not gpe and currentKey ~= nil and (input.KeyCode == currentKey or input.UserInputType == currentKey) then
			if opts.OnPress then task.spawn(opts.OnPress, currentKey) end
		end
	end))

	self:_registerControl(row, title)
	if opts.Flag then win.Flags[opts.Flag] = currentKey end

	local api = {}
	function api:Set(k)
		currentKey = k
		keyBtn.Text = formatKeyName(k)
		if opts.Flag then win.Flags[opts.Flag] = k end
		if opts.Callback then task.spawn(opts.Callback, k) end
	end
	function api:Get() return currentKey end
	return api
end

--// Charts (BarChart, DonutChart, LineChart) with shared hover tooltip

local function createChartHeader(parent, win, title, subtitle)
	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, subtitle and 32 or 18),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	local t = create("TextLabel", {
		Size = UDim2.new(0.7, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = win.Theme.FontBold,
		Text = title or "Chart",
		TextSize = 13,
		TextColor3 = win.Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})
	win:_bindTheme(t, "TextColor3", "TextPrimary")
	local badge = create("TextLabel", {
		Size = UDim2.new(0.3, 0, 0, 18),
		Position = UDim2.new(0.7, 0, 0, -1),
		BackgroundTransparency = 1,
		Font = win.Theme.FontBold,
		Text = "",
		TextSize = 14,
		TextColor3 = win.Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Visible = false,
		Parent = header,
	})
	win:_bindTheme(badge, "TextColor3", "Accent")
	if subtitle then
		local s = create("TextLabel", {
			Size = UDim2.new(0.75, 0, 0, 14),
			Position = UDim2.fromOffset(0, 17),
			BackgroundTransparency = 1,
			Font = win.Theme.Font,
			Text = subtitle,
			TextSize = 11,
			TextColor3 = win.Theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = header,
		})
		win:_bindTheme(s, "TextColor3", "TextMuted")
	end
	return badge
end

function ContainerMixin:BarChart(opts)
	opts = opts or {}
	local win = self._window
	local height = opts.Height or 170
	local wrapper = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = self._container,
	}, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }),
	})

	local valueBadge = createChartHeader(wrapper, win, opts.Title, opts.Subtitle)

	local plot = create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = win.Theme.ContentBg,
		BorderSizePixel = 0,
		Parent = wrapper,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
		create("UIPadding", { PaddingTop = UDim.new(0, 18), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
	})
	win:_bindTheme(plot, "BackgroundColor3", "ContentBg")
	win:_bindTheme(plot:FindFirstChildOfClass("UIStroke"), "Color", "Border")

	local barsHolder = create("Frame", { Size = UDim2.new(1, 0, 1, -20), BackgroundTransparency = 1, Parent = plot })
	local labelsHolder = create("Frame", { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -16), BackgroundTransparency = 1, Parent = plot })

	local function render(data)
		for _, c in ipairs(barsHolder:GetChildren()) do c:Destroy() end
		for _, c in ipairs(labelsHolder:GetChildren()) do c:Destroy() end

		for g = 0, 2 do
			local gl = create("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, g * 0.42 + 0.16, 0),
				BackgroundColor3 = win.Theme.Divider,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				Parent = barsHolder,
			})
			win:_bindTheme(gl, "BackgroundColor3", "Divider")
		end

		local items, maxV, total = normalizeChartData(data, opts.Labels, Color3.fromRGB(0, 122, 255))
		local n = math.max(1, #items)
		for i, item in ipairs(items) do
			local colW = 1 / n
			local colFrame = create("Frame", {
				Size = UDim2.new(colW, 0, 1, 0),
				Position = UDim2.new((i - 1) * colW, 0, 0, 0),
				BackgroundTransparency = 1,
				ZIndex = 2,
				Parent = barsHolder,
			})
			local barPct = item.Value > 0 and math.clamp(item.Value / maxV, 0.06, 0.84) or 0.03
			local bar = create("Frame", {
				Size = UDim2.new(0.38, 0, 0, 0),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, 0),
				BackgroundColor3 = item.Color,
				BorderSizePixel = 0,
				Parent = colFrame,
			}, {
				create("UICorner", { CornerRadius = UDim.new(0, 4) }),
				create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.25) }),
			})
			tween(bar, TWEEN_SMOOTH, { Size = UDim2.new(0.38, 0, barPct, 0) })

			local valTag = create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 13),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1 - barPct, -2),
				BackgroundTransparency = 1,
				Font = win.Theme.MonoFont,
				Text = formatNumber(item.Value, 0),
				TextSize = 10,
				TextColor3 = item.Value > 0 and win.Theme.TextSecondary or win.Theme.TextMuted,
				Parent = colFrame,
			})
			win:_bindTheme(valTag, "TextColor3", item.Value > 0 and "TextSecondary" or "TextMuted")

			local pct = (item.Value / total) * 100
			colFrame.MouseEnter:Connect(function()
				tween(bar, TWEEN_FAST, { BackgroundTransparency = 0.18 })
				win:_showTooltip(string.format("%s: %s (%.1f%%)", item.Label, formatNumber(item.Value, 1), pct))
			end)
			colFrame.MouseLeave:Connect(function()
				tween(bar, TWEEN_FAST, { BackgroundTransparency = 0 })
				win:_hideTooltip()
			end)

			local lbl = create("TextLabel", {
				Size = UDim2.new(colW, 0, 1, 0),
				Position = UDim2.new((i - 1) * colW, 0, 0, 0),
				BackgroundTransparency = 1,
				Font = win.Theme.Font,
				Text = item.Label,
				TextSize = 11,
				TextColor3 = win.Theme.TextMuted,
				Parent = labelsHolder,
			})
			win:_bindTheme(lbl, "TextColor3", "TextMuted")
		end
	end

	render(opts.Data)
	self:_registerControl(wrapper, opts.Title or "BarChart")
	return { SetData = function(_, d) render(d) end }
end

function ContainerMixin:DonutChart(opts)
	opts = opts or {}
	local win = self._window
	local diameter = opts.Size or 140
	local thickness = opts.Thickness or 24
	local wrapper = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = self._container,
	}, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }),
	})

	local valueBadge = createChartHeader(wrapper, win, opts.Title, opts.Subtitle)

	local body = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = win.Theme.ContentBg,
		BorderSizePixel = 0,
		Parent = wrapper,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
		create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
	})
	win:_bindTheme(body, "BackgroundColor3", "ContentBg")
	win:_bindTheme(body:FindFirstChildOfClass("UIStroke"), "Color", "Border")

	local ringHost = create("Frame", {
		Size = UDim2.fromOffset(diameter, diameter),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = body,
	})

	local holeSize = math.max(30, diameter - thickness * 2)
	local centerHole = create("Frame", {
		Size = UDim2.fromOffset(holeSize, holeSize),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = win.Theme.ContentBg,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = ringHost,
	}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	win:_bindTheme(centerHole, "BackgroundColor3", "ContentBg")

	local centerText = create("TextLabel", {
		Size = UDim2.fromScale(0.9, 0.9),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Font = win.Theme.FontBold,
		Text = "",
		TextSize = 14,
		TextColor3 = win.Theme.TextPrimary,
		ZIndex = 4,
		Parent = centerHole,
	})
	win:_bindTheme(centerText, "TextColor3", "TextPrimary")

	local legend = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromOffset(0, diameter + 12),
		BackgroundTransparency = 1,
		Parent = body,
	})
	local legendLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Wraps = true,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = legend,
	})

	local function syncDonutLayout()
		local availW = body.AbsoluteSize.X - 24
		local sideBySide = availW >= (diameter + 96)
		if sideBySide then
			ringHost.AnchorPoint = Vector2.new(0, 0)
			ringHost.Position = UDim2.fromOffset(0, 0)
			legend.Position = UDim2.fromOffset(diameter + 16, 4)
			legend.Size = UDim2.new(1, -(diameter + 16), 0, diameter)
			legendLayout.FillDirection = Enum.FillDirection.Vertical
			legendLayout.Wraps = false
			for _, lr in ipairs(legend:GetChildren()) do
				if lr:IsA("Frame") then lr.Size = UDim2.new(1, 0, 0, 16) end
			end
		else
			ringHost.AnchorPoint = Vector2.new(0.5, 0)
			ringHost.Position = UDim2.new(0.5, 0, 0, 0)
			legend.Position = UDim2.fromOffset(0, diameter + 12)
			legend.Size = UDim2.new(1, 0, 0, 0)
			legendLayout.FillDirection = Enum.FillDirection.Horizontal
			legendLayout.Wraps = true
			for _, lr in ipairs(legend:GetChildren()) do
				if lr:IsA("Frame") then lr.Size = UDim2.new(0.47, 0, 0, 16) end
			end
		end
	end
	body:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncDonutLayout)
	task.defer(syncDonutLayout)

	local slices = {}
	local segEntries = {}
	local totalVal = 1
	local SEGMENTS = 120
	local segAngle = 360 / SEGMENTS
	local radius = diameter / 2
	local segWidth = math.ceil((2 * math.pi * radius) / SEGMENTS) + 2
	local ringScale = create("UIScale", { Scale = 1, Parent = ringHost })
	local renderSeq = 0
	local activeSliceIdx = nil

	local function highlightSlice(targetIdx)
		if activeSliceIdx == targetIdx then return end
		activeSliceIdx = targetIdx
		for _, seg in ipairs(segEntries) do
			if not seg.Frame.Parent then continue end
			if targetIdx == nil then
				tween(seg.Frame, TWEEN_FAST, {
					Size = seg.BaseSize,
					Position = seg.BasePos,
					BackgroundTransparency = 0,
				})
			elseif seg.SliceIdx == targetIdx then
				tween(seg.Frame, TWEEN_SPRING, {
					Size = seg.HoverSize,
					Position = seg.HoverPos,
					BackgroundTransparency = 0,
				})
			else
				tween(seg.Frame, TWEEN_FAST, {
					Size = seg.BaseSize,
					Position = seg.BasePos,
					BackgroundTransparency = 0.58,
				})
			end
		end
	end

	local function render(data)
		renderSeq += 1
		local mySeq = renderSeq
		activeSliceIdx = nil
		segEntries = {}
		for _, c in ipairs(ringHost:GetChildren()) do if c.Name == "RingSeg" then c:Destroy() end end
		for _, c in ipairs(legend:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end

		local items, _, total = normalizeChartData(data, opts.Labels, Color3.fromRGB(0, 122, 255))
		totalVal = total
		centerText.Text = formatNumber(total, 0)
		slices = {}

		local cursorDeg = 0
		for idx, item in ipairs(items) do
			local sweep = (item.Value / total) * 360
			local pct = (item.Value / total) * 100
			table.insert(slices, { Index = idx, Start = cursorDeg, End = cursorDeg + sweep, Item = item, Pct = pct })
			cursorDeg += sweep

			local legRow = create("Frame", { Size = UDim2.new(0.47, 0, 0, 16), BackgroundTransparency = 1, Parent = legend })
			create("Frame", {
				Size = UDim2.fromOffset(9, 9),
				Position = UDim2.new(0, 0, 0.5, -4),
				BackgroundColor3 = item.Color,
				BorderSizePixel = 0,
				Parent = legRow,
			}, { create("UICorner", { CornerRadius = UDim.new(0, 2) }) })
			local lTxt = create("TextLabel", {
				Size = UDim2.new(1, -15, 1, 0),
				Position = UDim2.fromOffset(14, 0),
				BackgroundTransparency = 1,
				Font = win.Theme.Font,
				Text = string.format("%s (%s)", item.Label, formatNumber(item.Value, 0)),
				TextSize = 11,
				TextColor3 = win.Theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = legRow,
			})
			win:_bindTheme(lTxt, "TextColor3", "TextSecondary")

			legRow.MouseEnter:Connect(function()
				centerText.Text = string.format("%.0f%%", pct)
				tween(lTxt, TWEEN_FAST, { TextColor3 = win.Theme.TextPrimary })
				highlightSlice(idx)
				win:_showTooltip(string.format("%s: %s (%.1f%%)", item.Label, formatNumber(item.Value, 1), pct))
			end)
			legRow.MouseLeave:Connect(function()
				centerText.Text = formatNumber(totalVal, 0)
				tween(lTxt, TWEEN_FAST, { TextColor3 = win.Theme.TextSecondary })
				highlightSlice(nil)
				win:_hideTooltip()
			end)
		end

		for i = 0, SEGMENTS - 1 do
			local deg = i * segAngle
			local segColor = win.Theme.TrackOff
			local sliceIdx = 0
			for _, sl in ipairs(slices) do
				if deg >= sl.Start and deg < sl.End then
					segColor = sl.Item.Color
					sliceIdx = sl.Index
					break
				end
			end
			local rad = math.rad(deg - 90)
			local cosA, sinA = math.cos(rad), math.sin(rad)
			local midR = radius - thickness * 0.5
			local hoverR = midR + 2.5
			local basePos = UDim2.fromOffset(radius + cosA * midR, radius + sinA * midR)
			local hoverPos = UDim2.fromOffset(radius + cosA * hoverR, radius + sinA * hoverR)
			local baseSize = UDim2.fromOffset(segWidth, thickness)
			local hoverSize = UDim2.fromOffset(segWidth + 1, thickness + 5)

			local segFrame = create("Frame", {
				Name = "RingSeg",
				Size = UDim2.fromOffset(segWidth, math.max(4, thickness * 0.35)),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = basePos,
				Rotation = deg,
				BackgroundColor3 = segColor,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = ringHost,
			})
			table.insert(segEntries, {
				Frame = segFrame,
				SliceIdx = sliceIdx,
				BasePos = basePos,
				HoverPos = hoverPos,
				BaseSize = baseSize,
				HoverSize = hoverSize,
			})
		end
		syncDonutLayout()

		-- Clockwise sweep reveal + spring pop-in
		ringScale.Scale = 0.88
		tween(ringScale, TWEEN_SPRING, { Scale = 1 })
		task.spawn(function()
			local batch = 6
			for i = 1, #segEntries, batch do
				if renderSeq ~= mySeq or not ringHost.Parent then return end
				for j = i, math.min(i + batch - 1, #segEntries) do
					local seg = segEntries[j]
					tween(seg.Frame, TWEEN_FAST, {
						Size = seg.BaseSize,
						BackgroundTransparency = 0,
					})
				end
				task.wait(0.012)
			end
		end)
	end

	local ringHit = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = ringHost,
	})

	local function updateRingHover(mPos)
		local inset = GuiService:GetGuiInset()
		local cPos = ringHost.AbsolutePosition + ringHost.AbsoluteSize * 0.5
		local dx, dy = (mPos.X - inset.X) - cPos.X, (mPos.Y - inset.Y) - cPos.Y
		local dist = math.sqrt(dx * dx + dy * dy)
		if dist < (holeSize * 0.5) or dist > (radius + 6) then
			win:_hideTooltip()
			highlightSlice(nil)
			centerText.Text = formatNumber(totalVal, 0)
			return
		end
		local deg = (math.deg(math.atan2(dy, dx)) + 90) % 360
		for _, sl in ipairs(slices) do
			if deg >= sl.Start and deg <= sl.End then
				centerText.Text = string.format("%.0f%%", sl.Pct)
				highlightSlice(sl.Index)
				win:_showTooltip(string.format("%s: %s (%.1f%%)", sl.Item.Label, formatNumber(sl.Item.Value, 1), sl.Pct))
				return
			end
		end
	end

	local hoveringRing = false
	ringHit.MouseEnter:Connect(function()
		hoveringRing = true
		updateRingHover(UserInputService:GetMouseLocation())
	end)
	ringHit.MouseMoved:Connect(function()
		hoveringRing = true
		updateRingHover(UserInputService:GetMouseLocation())
	end)
	ringHit.MouseLeave:Connect(function()
		hoveringRing = false
		highlightSlice(nil)
		centerText.Text = formatNumber(totalVal, 0)
		win:_hideTooltip()
	end)
	win:_trackConn(UserInputService.InputChanged:Connect(function(inp)
		if hoveringRing and inp.UserInputType == Enum.UserInputType.MouseMovement then
			updateRingHover(UserInputService:GetMouseLocation())
		end
	end))

	render(opts.Data)
	self:_registerControl(wrapper, opts.Title or "DonutChart")
	return { SetData = function(_, d) render(d) end }
end

function ContainerMixin:LineChart(opts)
	opts = opts or {}
	local win = self._window
	local height = opts.Height or 155
	local lineColor = opts.Color or Color3.fromRGB(0, 122, 255)
	local wrapper = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = self._container,
	}, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }),
	})

	local valueBadge = createChartHeader(wrapper, win, opts.Title, opts.Subtitle)

	local plot = create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = win.Theme.ContentBg,
		BorderSizePixel = 0,
		Parent = wrapper,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
		create("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
	})
	win:_bindTheme(plot, "BackgroundColor3", "ContentBg")
	win:_bindTheme(plot:FindFirstChildOfClass("UIStroke"), "Color", "Border")

	local canvas = create("Frame", { Size = UDim2.new(1, 0, 1, -20), BackgroundTransparency = 1, Parent = plot })
	local labelsHolder = create("Frame", { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -16), BackgroundTransparency = 1, Parent = plot })

	local lastData = opts.Data
	local function render(data)
		lastData = data
		for _, c in ipairs(canvas:GetChildren()) do c:Destroy() end
		for _, c in ipairs(labelsHolder:GetChildren()) do c:Destroy() end

		for g = 0, 2 do
			local gl = create("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, g * 0.5, 0),
				BackgroundColor3 = win.Theme.Divider,
				BorderSizePixel = 0,
				Parent = canvas,
			})
			win:_bindTheme(gl, "BackgroundColor3", "Divider")
		end

		local items, maxV, total = normalizeChartData(data, opts.Labels, lineColor)
		local n = #items
		if n == 0 then return end

		local minY = opts.Min or 0
		local maxY = opts.Max or math.max(minY + 1, maxV * 1.25)
		local spanY = math.max(1, maxY - minY)
		if opts.ShowCurrent ~= false then
			local latest = items[n].Value
			valueBadge.Text = formatNumber(latest, opts.Decimals or 0) .. (opts.Suffix or "")
			valueBadge.Visible = true
		end

		local w = math.max(10, canvas.AbsoluteSize.X)
		local h = math.max(10, canvas.AbsoluteSize.Y)
		local pts = {}
		for i, item in ipairs(items) do
			local rx = n > 1 and ((i - 1) / (n - 1)) or 0.5
			local ry = 1 - math.clamp((item.Value - minY) / spanY, 0, 1)
			pts[i] = { x = rx * w, y = ry * h, rx = rx, ry = ry, item = item }
		end

		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			local dx, dy = b.x - a.x, b.y - a.y
			local segColor = a.item.Color or lineColor
			local topY = math.min(a.y, b.y)
			create("Frame", {
				Size = UDim2.fromOffset(math.max(1, math.ceil(dx)), math.max(2, h - topY)),
				Position = UDim2.fromOffset(a.x, topY),
				BackgroundColor3 = segColor,
				BorderSizePixel = 0,
				ZIndex = 1,
				Parent = canvas,
			}, {
				create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.84, 1) }),
			})
			create("Frame", {
				Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset((a.x + b.x) * 0.5, (a.y + b.y) * 0.5),
				Rotation = math.deg(math.atan2(dy, dx)),
				BackgroundColor3 = segColor,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = canvas,
			})
		end

		for _, p in ipairs(pts) do
			local dot = create("Frame", {
				Size = UDim2.fromOffset(8, 8),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(p.rx, p.ry),
				BackgroundColor3 = p.item.Color or lineColor,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = canvas,
			}, {
				create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				create("UIStroke", { Color = win.Theme.ContentBg, Thickness = 2 }),
			})

			local hit = create("Frame", {
				Size = UDim2.new(1 / math.max(1, n), 0, 1, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(p.rx, 0, 0, 0),
				BackgroundTransparency = 1,
				ZIndex = 4,
				Parent = canvas,
			})
			local pct = (p.item.Value / total) * 100
			hit.MouseEnter:Connect(function()
				tween(dot, TWEEN_SPRING, { Size = UDim2.fromOffset(12, 12) })
				win:_showTooltip(string.format("%s: %s (%.1f%%)", p.item.Label, formatNumber(p.item.Value, 1), pct))
			end)
			hit.MouseLeave:Connect(function()
				tween(dot, TWEEN_FAST, { Size = UDim2.fromOffset(8, 8) })
				win:_hideTooltip()
			end)

			local lbl = create("TextLabel", {
				Size = UDim2.fromOffset(42, 16),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(p.rx, 0, 0, 0),
				BackgroundTransparency = 1,
				Font = win.Theme.Font,
				Text = p.item.Label,
				TextSize = 11,
				TextColor3 = win.Theme.TextMuted,
				Parent = labelsHolder,
			})
			win:_bindTheme(lbl, "TextColor3", "TextMuted")
		end
	end

	local resized = false
	canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if canvas.AbsoluteSize.X > 10 then resized = true; render(lastData) end
	end)
	task.defer(function() if not resized and canvas.Parent then render(lastData) end end)

	self:_registerControl(wrapper, opts.Title or "LineChart")
	return { SetData = function(_, d) render(d) end }
end

--// Window Creation

function N51va:Window(opts)
	opts = opts or {}
	local theme = mergeTable(N51va.DefaultTheme, opts.Theme)
	if opts.Theme and opts.Theme.Accent and not opts.Theme.TrackOn then
		theme.TrackOn = opts.Theme.Accent
	end

	local win = {
		Theme = theme,
		Flags = {},
		_bindings = {},
		_themeCallbacks = {},
		_conns = {},
		_tabs = {},
		_activeTab = nil,
		_searchQuery = "",
		_activePopup = nil,
		_popupOwner = nil,
		_popupOnClose = nil,
		_visible = true,
		_alignRows = (opts.AlignRows ~= false),
	}

	function win:_trackConn(conn)
		table.insert(self._conns, conn)
		return conn
	end

	function win:_bindTheme(inst, prop, token)
		table.insert(self._bindings, { Inst = inst, Prop = prop, Token = token })
	end

	function win:_onThemeUpdate(fn)
		table.insert(self._themeCallbacks, fn)
	end

	local screenGui = create("ScreenGui", {
		Name = opts.Name or "N51vaUI",
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		AutoLocalize = false,
		Parent = getGuiParent(),
	})
	win.ScreenGui = screenGui

	local winSize = opts.Size or UDim2.fromOffset(760, 520)
	local main = create("Frame", {
		Name = "MainWindow",
		Size = winSize,
		Position = opts.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = theme.WindowBg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = screenGui,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, theme.CornerRadius) }),
		create("UIStroke", { Color = theme.Border, Thickness = 1 }),
	})
	local winScale = create("UIScale", { Scale = 0.92, Parent = main })
	tween(winScale, TWEEN_SPRING, { Scale = 1 })

	win.MainFrame = main
	win:_bindTheme(main, "BackgroundColor3", "WindowBg")
	win:_bindTheme(main:FindFirstChildOfClass("UIStroke"), "Color", "Border")

	-- Overlay layer for animated Dropdown / ColorPicker popups & Chart Tooltip
	local overlay = create("Frame", {
		Name = "OverlayLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Parent = screenGui,
	})

	local tooltipFrame = create("Frame", {
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = theme.PopupBg,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 60,
		Parent = overlay,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		create("UIStroke", { Color = theme.BorderHover, Thickness = 1 }),
		create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
	})
	win:_bindTheme(tooltipFrame, "BackgroundColor3", "PopupBg")

	local tooltipLabel = create("TextLabel", {
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = theme.Font,
		Text = "",
		TextSize = 11,
		TextColor3 = theme.TextPrimary,
		ZIndex = 61,
		Parent = tooltipFrame,
	})
	win:_bindTheme(tooltipLabel, "TextColor3", "TextPrimary")

	local function toOverlayOffset(absX, absY)
		local ov = overlay.AbsolutePosition
		return absX - ov.X, absY - ov.Y
	end

	function win:_showTooltip(text)
		tooltipLabel.Text = text
		local m = UserInputService:GetMouseLocation()
		local inset = GuiService:GetGuiInset()
		local lx, ly = toOverlayOffset(m.X - inset.X, m.Y - inset.Y)
		tooltipFrame.Position = UDim2.fromOffset(lx + 14, ly - 30)
		tooltipFrame.Visible = true
	end

	function win:_hideTooltip()
		tooltipFrame.Visible = false
	end

	win:_trackConn(UserInputService.InputChanged:Connect(function(inp)
		if tooltipFrame.Visible and inp.UserInputType == Enum.UserInputType.MouseMovement then
			local m = UserInputService:GetMouseLocation()
			local inset = GuiService:GetGuiInset()
			local lx, ly = toOverlayOffset(m.X - inset.X, m.Y - inset.Y)
			tooltipFrame.Position = UDim2.fromOffset(lx + 14, ly - 30)
		end
	end))

	local function isPointInGui(gui, pt)
		if not gui or not gui.Parent then return false end
		local p, s = gui.AbsolutePosition, gui.AbsoluteSize
		return pt.X >= p.X and pt.X <= (p.X + s.X) and pt.Y >= p.Y and pt.Y <= (p.Y + s.Y)
	end

	function win:_closePopup()
		local old = self._activePopup
		local onClose = self._popupOnClose
		if self._popupAnchorConn then
			self._popupAnchorConn:Disconnect()
			self._popupAnchorConn = nil
		end
		self._activePopup = nil
		self._popupOwner = nil
		self._popupOnClose = nil
		if onClose then pcall(onClose) end
		if old and old.Parent then
			local oldScale = old:FindFirstChildOfClass("UIScale")
			if oldScale then
				tween(oldScale, TWEEN_CLOSE, { Scale = 0.94 })
			end
			if old:GetAttribute("AnimatedHeight") then
				local tw = tween(old, TWEEN_CLOSE, { Size = UDim2.fromOffset(old.AbsoluteSize.X, 0) })
				tw.Completed:Connect(function() if old.Parent then old:Destroy() end end)
			else
				old:Destroy()
			end
		end
	end

	-- Close popup on click outside without blocking mouse wheel scrolling
	-- Note: InputBegan inp.Position is already GuiInset-relative (same space as AbsolutePosition)
	win:_trackConn(UserInputService.InputBegan:Connect(function(inp)
		if not win._activePopup then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			if not isPointInGui(win._activePopup, inp.Position) and not isPointInGui(win._popupOwner, inp.Position) then
				win:_closePopup()
			end
		end
	end))

	local function bindPopupTracking(popupFrame, anchorObj, getHeightFn)
		local function updatePos()
			if not popupFrame.Parent or not anchorObj.Parent or not anchorObj.Visible then
				win:_closePopup()
				return
			end
			local ovPos = overlay.AbsolutePosition
			local ovSize = overlay.AbsoluteSize
			local pos = anchorObj.AbsolutePosition
			local sz = anchorObj.AbsoluteSize
			-- Auto-close if scrolled outside main window content area
			local mPos, mSize = main.AbsolutePosition, main.AbsoluteSize
			if (pos.Y + sz.Y) < (mPos.Y + 52) or pos.Y > (mPos.Y + mSize.Y) then
				win:_closePopup()
				return
			end
			local h = getHeightFn()
			local w = popupFrame.AbsoluteSize.X > 0 and popupFrame.AbsoluteSize.X or popupFrame.Size.X.Offset
			local relX = pos.X - ovPos.X
			local relY = pos.Y - ovPos.Y
			local px = math.clamp(relX, 8, math.max(8, ovSize.X - w - 8))
			local openUp = (relY + sz.Y + 4 + h) > (ovSize.Y - 8)
			local py = openUp and math.max(8, relY - 4) or (relY + sz.Y + 4)
			popupFrame.AnchorPoint = Vector2.new(0, openUp and 1 or 0)
			popupFrame.Position = UDim2.fromOffset(px, py)
		end

		updatePos()
		win._popupAnchorConn = anchorObj:GetPropertyChangedSignal("AbsolutePosition"):Connect(updatePos)
	end

	function win:_openAnimatedMenu(anchorObj, width, targetHeight, buildFn, onClose)
		self:_closePopup()
		self._popupOwner = anchorObj
		self._popupOnClose = onClose

		local menu = create("Frame", {
			Size = UDim2.fromOffset(width, 0),
			BackgroundColor3 = self.Theme.PopupBg,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 55,
			Parent = overlay,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 6) }),
			create("UIStroke", { Color = self.Theme.BorderHover, Thickness = 1 }),
			create("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }),
			create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
		})
		menu:SetAttribute("AnimatedHeight", true)
		self._activePopup = menu
		buildFn(menu)
		bindPopupTracking(menu, anchorObj, function() return targetHeight end)
		tween(menu, TWEEN_SMOOTH, { Size = UDim2.fromOffset(width, targetHeight) })
	end

	function win:_openPopup(anchorObj, width, buildFn, onClose)
		self:_closePopup()
		self._popupOwner = anchorObj
		self._popupOnClose = onClose

		local popup = create("Frame", {
			Size = UDim2.fromOffset(width, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = self.Theme.PopupBg,
			BorderSizePixel = 0,
			ZIndex = 55,
			Parent = overlay,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 6) }),
			create("UIStroke", { Color = self.Theme.BorderHover, Thickness = 1 }),
			create("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
			create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
		})
		local pScale = create("UIScale", { Scale = 0.92, Parent = popup })
		self._activePopup = popup
		buildFn(popup)
		bindPopupTracking(popup, anchorObj, function() return popup.AbsoluteSize.Y end)
		tween(pScale, TWEEN_SPRING, { Scale = 1 })

		task.defer(function()
			if popup.Parent and win._activePopup == popup then
				local ovPos = overlay.AbsolutePosition
				local ovSize = overlay.AbsoluteSize
				local pos = anchorObj.AbsolutePosition
				local sz = anchorObj.AbsoluteSize
				local relX = pos.X - ovPos.X
				local relY = pos.Y - ovPos.Y
				local px = math.clamp(relX, 8, math.max(8, ovSize.X - popup.AbsoluteSize.X - 8))
				local openUp = (relY + sz.Y + 6 + popup.AbsoluteSize.Y) > (ovSize.Y - 8)
				local py = openUp and math.max(8, relY - 6) or (relY + sz.Y + 6)
				popup.AnchorPoint = Vector2.new(0, openUp and 1 or 0)
				popup.Position = UDim2.fromOffset(px, py)
			end
		end)
	end

	--// Top Header (52px)
	local header = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundColor3 = theme.WindowBg,
		BorderSizePixel = 0,
		Parent = main,
	})
	win:_bindTheme(header, "BackgroundColor3", "WindowBg")

	local headerDivider = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = theme.Divider,
		BorderSizePixel = 0,
		Parent = header,
	})
	win:_bindTheme(headerDivider, "BackgroundColor3", "Divider")

	local leftX = 16
	if opts.Logo ~= false then
		local logo = buildIcon(header, opts.Logo or "n51", theme.Accent, 22)
		logo.Position = UDim2.new(0, leftX, 0.5, -11)
		leftX += 32
	end

	local titleGroup = create("Frame", {
		Size = UDim2.new(0, 320, 1, 0),
		Position = UDim2.fromOffset(leftX, 0),
		BackgroundTransparency = 1,
		Parent = header,
	})

	local titleTopRow = create("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		Position = UDim2.fromOffset(0, opts.Subtitle and 6 or 15),
		BackgroundTransparency = 1,
		Parent = titleGroup,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local titleLbl = create("TextLabel", {
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = theme.MonoFont,
		Text = opts.Title or "N51va",
		TextSize = 16,
		TextColor3 = theme.TextPrimary,
		Parent = titleTopRow,
	})
	win:_bindTheme(titleLbl, "TextColor3", "TextPrimary")

	local versionPill = create("TextLabel", {
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = theme.ControlBg,
		BorderSizePixel = 0,
		Font = theme.MonoFont,
		Text = opts.Version or "",
		TextSize = 10,
		TextColor3 = theme.TextMuted,
		Visible = opts.Version ~= nil and opts.Version ~= "",
		Parent = titleTopRow,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 4) }),
		create("UIStroke", { Color = theme.Border, Thickness = 1 }),
		create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
	})
	win:_bindTheme(versionPill, "BackgroundColor3", "ControlBg")
	win:_bindTheme(versionPill, "TextColor3", "TextMuted")
	win:_bindTheme(versionPill:FindFirstChildOfClass("UIStroke"), "Color", "Border")

	local subtitleLbl = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.fromOffset(0, 30),
		BackgroundTransparency = 1,
		Font = theme.Font,
		Text = opts.Subtitle or "",
		TextSize = 11,
		TextColor3 = theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = opts.Subtitle ~= nil and opts.Subtitle ~= "",
		Parent = titleGroup,
	})
	win:_bindTheme(subtitleLbl, "TextColor3", "TextMuted")

	if opts.Search ~= false then
		local searchWrap = create("Frame", {
			Size = UDim2.fromOffset(224, 30),
			Position = UDim2.new(1, -318, 0.5, -15),
			BackgroundColor3 = theme.ControlBg,
			BorderSizePixel = 0,
			Parent = header,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 7) }),
			create("UIStroke", { Color = theme.Border, Thickness = 1 }),
		})
		local sStroke = searchWrap:FindFirstChildOfClass("UIStroke")
		win:_bindTheme(searchWrap, "BackgroundColor3", "ControlBg")
		win:_bindTheme(sStroke, "Color", "Border")

		local searchIc = buildIcon(searchWrap, "search", theme.TextMuted, 14)
		searchIc.Position = UDim2.new(0, 10, 0.5, -7)
		if searchIc:IsA("ImageLabel") then win:_bindTheme(searchIc, "ImageColor3", "TextMuted") end

		local kbdHint = create("TextLabel", {
			Size = UDim2.fromOffset(42, 18),
			Position = UDim2.new(1, -48, 0.5, -9),
			BackgroundColor3 = theme.TrackOff,
			BorderSizePixel = 0,
			Font = theme.MonoFont,
			Text = "Ctrl+F",
			TextSize = 9,
			TextColor3 = theme.TextMuted,
			Parent = searchWrap,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 4) }),
			create("UIStroke", { Color = theme.Border, Thickness = 1 }),
		})
		win:_bindTheme(kbdHint, "BackgroundColor3", "TrackOff")
		win:_bindTheme(kbdHint, "TextColor3", "TextMuted")

		local searchInput = create("TextBox", {
			Size = UDim2.new(1, -82, 1, 0),
			Position = UDim2.fromOffset(30, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			Text = "",
			PlaceholderText = "Search features...",
			PlaceholderColor3 = theme.TextMuted,
			TextSize = 12,
			TextColor3 = theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Parent = searchWrap,
		})
		win:_bindTheme(searchInput, "TextColor3", "TextPrimary")
		win:_bindTheme(searchInput, "PlaceholderColor3", "TextMuted")

		searchInput.Focused:Connect(function() tween(sStroke, TWEEN_FAST, { Color = win.Theme.BorderHover }); kbdHint.Visible = false end)
		searchInput.FocusLost:Connect(function() tween(sStroke, TWEEN_FAST, { Color = win.Theme.Border }); kbdHint.Visible = (searchInput.Text == "") end)
		searchInput:GetPropertyChangedSignal("Text"):Connect(function()
			win._searchQuery = searchInput.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
			kbdHint.Visible = (searchInput.Text == "")
			win:_applySearchFilter()
		end)
		win:_trackConn(UserInputService.InputBegan:Connect(function(inp, gpe)
			if not gpe and inp.KeyCode == Enum.KeyCode.F and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
				if win._visible then searchInput:CaptureFocus() end
			end
		end))
	end

	-- Header Window Controls (Minimize/Hide & Close)
	local controlsWrap = create("Frame", {
		Size = UDim2.fromOffset(62, 30),
		Position = UDim2.new(1, -76, 0.5, -15),
		BackgroundTransparency = 1,
		Parent = header,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		}),
	})

	local function makeHeaderCtrlBtn(iconName, isDanger, onClick)
		local cBtn = create("TextButton", {
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = theme.ControlBg,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Parent = controlsWrap,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 5) }),
			create("UIStroke", { Color = theme.Border, Thickness = 1 }),
		})
		local cStroke = cBtn:FindFirstChildOfClass("UIStroke")
		local cIcon = buildIcon(cBtn, iconName, theme.TextSecondary, 14)
		cIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		cIcon.Position = UDim2.fromScale(0.5, 0.5)
		win:_bindTheme(cBtn, "BackgroundColor3", "ControlBg")
		win:_bindTheme(cStroke, "Color", "Border")

		cBtn.MouseEnter:Connect(function()
			tween(cBtn, TWEEN_FAST, { BackgroundColor3 = isDanger and Color3.fromRGB(58, 28, 32) or win.Theme.ControlHover })
			setIconColor(cIcon, isDanger and win.Theme.Danger or win.Theme.TextPrimary)
		end)
		cBtn.MouseLeave:Connect(function()
			tween(cBtn, TWEEN_FAST, { BackgroundColor3 = win.Theme.ControlBg })
			setIconColor(cIcon, win.Theme.TextSecondary)
		end)
		cBtn.MouseButton1Click:Connect(onClick)
		return cBtn
	end

	if opts.CanMinimize ~= false then
		makeHeaderCtrlBtn("minus", false, function()
			win:SetVisible(false)
		end)
	end
	if opts.CanClose ~= false then
		makeHeaderCtrlBtn("x", true, function()
			if opts.HideOnClose then
				win:SetVisible(false)
			else
				win:Destroy()
			end
		end)
	end

	-- Floating Restore Pill (shown when window is hidden)
	local pillBtn = create("TextButton", {
		Name = "RestorePill",
		Size = UDim2.fromOffset(0, 34),
		AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 18),
		BackgroundColor3 = theme.WindowBg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 65,
		Parent = overlay,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		create("UIStroke", { Color = theme.BorderHover, Thickness = 1 }),
		create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14) }),
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
		}),
	})
	local pillScale = create("UIScale", { Scale = 0.9, Parent = pillBtn })
	local pillIcon = buildIcon(pillBtn, opts.Logo or "hexagon", theme.Accent, 16)
	local pillText = create("TextLabel", {
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = theme.FontBold,
		Text = opts.Title or "N51va",
		TextSize = 12,
		TextColor3 = theme.TextPrimary,
		Parent = pillBtn,
	})
	win:_bindTheme(pillBtn, "BackgroundColor3", "WindowBg")
	win:_bindTheme(pillText, "TextColor3", "TextPrimary")
	if pillIcon:IsA("ImageLabel") then win:_bindTheme(pillIcon, "ImageColor3", "Accent") end

	do
		local pDrag, pStart, pStartPos, pMoved = false, nil, nil, false
		pillBtn.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				pDrag = true
				pMoved = false
				pStart = inp.Position
				pStartPos = pillBtn.Position
			end
		end)
		win:_trackConn(UserInputService.InputChanged:Connect(function(inp)
			if pDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = inp.Position - pStart
				if d.Magnitude > 5 then pMoved = true end
				if pMoved then
					pillBtn.Position = UDim2.new(pStartPos.X.Scale, pStartPos.X.Offset + d.X, pStartPos.Y.Scale, pStartPos.Y.Offset + d.Y)
				end
			end
		end))
		win:_trackConn(UserInputService.InputEnded:Connect(function(inp)
			if pDrag and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
				pDrag = false
				if not pMoved then
					win:SetVisible(true)
				end
			end
		end))
	end

	-- Window dragging on Header
	if opts.Draggable ~= false then
		local dragging, dragStart, startPos = false, nil, nil
		header.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = inp.Position
				startPos = main.Position
			end
		end)
		win:_trackConn(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local delta = inp.Position - dragStart
				main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end))
		win:_trackConn(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))
	end

	--// Body Area (Sidebar + Content)
	local bodyFrame = create("Frame", {
		Size = UDim2.new(1, 0, 1, -52),
		Position = UDim2.fromOffset(0, 52),
		BackgroundTransparency = 1,
		Parent = main,
	})

	local sidebarWidth = opts.SidebarWidth or 190
	local hasUser = opts.User ~= nil and opts.User ~= false
	local sidebar = create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		BackgroundColor3 = theme.WindowBg,
		BorderSizePixel = 0,
		Parent = bodyFrame,
	})
	win:_bindTheme(sidebar, "BackgroundColor3", "WindowBg")

	local sideDivider = create("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(1, -1, 0, 0),
		BackgroundColor3 = theme.Divider,
		BorderSizePixel = 0,
		Parent = sidebar,
	})
	win:_bindTheme(sideDivider, "BackgroundColor3", "Divider")

	local sideScroll = create("ScrollingFrame", {
		Size = UDim2.new(1, -1, 1, hasUser and -52 or 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme.TrackOff,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = sidebar,
	}, {
		create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }),
	})

	if hasUser then
		local lp = Players.LocalPlayer
		local userCfg = type(opts.User) == "table" and opts.User or {}
		local realName = (userCfg.Name and userCfg.Name ~= "auto") and userCfg.Name or (lp and lp.DisplayName) or "Player"
		local realRole = userCfg.Role or (lp and ("@" .. lp.Name)) or "Member"

		local userFooter = create("Frame", {
			Size = UDim2.new(1, -1, 0, 50),
			Position = UDim2.new(0, 0, 1, -50),
			BackgroundTransparency = 1,
			Parent = sidebar,
		})
		local avatar = create("Frame", {
			Size = UDim2.fromOffset(30, 30),
			Position = UDim2.fromOffset(14, 10),
			BackgroundColor3 = theme.Divider,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = userFooter,
		}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		win:_bindTheme(avatar, "BackgroundColor3", "Divider")

		if lp and lp.UserId > 0 then
			create("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=100&h=100", lp.UserId),
				Parent = avatar,
			}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		else
			local userIc = buildIcon(avatar, "user", theme.TextMuted, 16)
			userIc.AnchorPoint = Vector2.new(0.5, 0.5)
			userIc.Position = UDim2.fromScale(0.5, 0.5)
		end

		local uName = create("TextLabel", {
			Size = UDim2.new(1, -54, 0, 14),
			Position = UDim2.fromOffset(52, 10),
			BackgroundTransparency = 1,
			Font = theme.FontBold,
			Text = realName,
			TextSize = 12,
			TextColor3 = theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = userFooter,
		})
		win:_bindTheme(uName, "TextColor3", "TextPrimary")

		local uRole = create("TextLabel", {
			Size = UDim2.new(1, -54, 0, 13),
			Position = UDim2.fromOffset(52, 25),
			BackgroundTransparency = 1,
			Font = theme.Font,
			Text = realRole,
			TextSize = 10,
			TextColor3 = theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = userFooter,
		})
		win:_bindTheme(uRole, "TextColor3", "TextMuted")
	end

	--// Right Content + Footer
	local hasFooter = (opts.FooterLeft ~= nil) or (opts.FooterRight ~= nil)
	local footerH = hasFooter and 32 or 0

	local rightWrap = create("Frame", {
		Size = UDim2.new(1, -sidebarWidth, 1, 0),
		Position = UDim2.fromOffset(sidebarWidth, 0),
		BackgroundColor3 = theme.ContentBg,
		BorderSizePixel = 0,
		Parent = bodyFrame,
	})
	win:_bindTheme(rightWrap, "BackgroundColor3", "ContentBg")

	local pageHost = create("Frame", {
		Size = UDim2.new(1, 0, 1, -footerH),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = rightWrap,
	})

	if hasFooter then
		local footer = create("Frame", {
			Size = UDim2.new(1, 0, 0, footerH),
			Position = UDim2.new(0, 0, 1, -footerH),
			BackgroundColor3 = theme.WindowBg,
			BorderSizePixel = 0,
			Parent = rightWrap,
		})
		win:_bindTheme(footer, "BackgroundColor3", "WindowBg")
		local fDiv = create("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = theme.Divider,
			BorderSizePixel = 0,
			Parent = footer,
		})
		win:_bindTheme(fDiv, "BackgroundColor3", "Divider")

		local fLeft = create("TextLabel", {
			Size = UDim2.new(0.5, -14, 1, 0),
			Position = UDim2.fromOffset(16, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			Text = opts.FooterLeft or "",
			TextSize = 11,
			TextColor3 = theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = footer,
		})
		win:_bindTheme(fLeft, "TextColor3", "TextSecondary")

		local fRight = create("TextLabel", {
			Size = UDim2.new(0.5, -14, 1, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			Text = opts.FooterRight or "",
			TextSize = 11,
			TextColor3 = theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = footer,
		})
		win:_bindTheme(fRight, "TextColor3", "TextSecondary")
	end

	-- Animated Show / Hide / Toggle Visibility
	function win:SetVisible(visible)
		visible = visible == true
		if self._visible == visible then return end
		self._visible = visible
		if visible then
			if pillBtn.Visible then
				local ptw = tween(pillScale, TWEEN_CLOSE, { Scale = 0.85 })
				ptw.Completed:Connect(function()
					if self._visible and pillBtn.Parent then pillBtn.Visible = false end
				end)
			end
			main.Visible = true
			winScale.Scale = 0.93
			tween(winScale, TWEEN_SPRING, { Scale = 1 })
		else
			self:_closePopup()
			self:_hideTooltip()
			local tw = tween(winScale, TWEEN_CLOSE, { Scale = 0.94 })
			tw.Completed:Connect(function()
				if not self._visible and main.Parent then
					main.Visible = false
					if opts.Pill ~= false then
						pillBtn.Visible = true
						pillScale.Scale = 0.88
						tween(pillScale, TWEEN_SPRING, { Scale = 1 })
					end
				end
			end)
		end
	end

	function win:Show() self:SetVisible(true) end
	function win:Hide() self:SetVisible(false) end
	function win:ToggleVisibility() self:SetVisible(not self._visible) end
	function win:Close() self:Destroy() end

	--// Notification System (Stack / Overlap + Max 3 Duplicate Coalescing)
	local notifyStackHost = create("Frame", {
		Name = "NotifyStackHost",
		Size = UDim2.fromOffset(310, 480),
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		BackgroundTransparency = 1,
		ZIndex = 70,
		Parent = overlay,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
		}),
	})

	local notifyOverlapHost = create("Frame", {
		Name = "NotifyOverlapHost",
		Size = UDim2.fromOffset(310, 140),
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		BackgroundTransparency = 1,
		ZIndex = 75,
		Parent = overlay,
	})

	local activeNotifs = {}
	local overlapList = {}
	local notifOrder = 0
	local coalescedByKey = {}
	local keyBurstCounts = {}

	local function layoutOverlapDeck()
		local n = #overlapList
		for i, card in ipairs(overlapList) do
			if card.Frame.Parent then
				local depth = n - i
				card.Frame.ZIndex = 75 + i
				local yOff = -math.min(depth, 3) * 8
				local sc = math.max(0.91, 1 - math.min(depth, 3) * 0.03)
				tween(card.Frame, TWEEN_SMOOTH, { Position = UDim2.new(1, 0, 1, yOff) })
				if card.Scale then tween(card.Scale, TWEEN_SMOOTH, { Scale = sc }) end
			end
		end
	end

	local function removeNotif(card)
		if card._removed then return end
		card._removed = true
		if card._key and coalescedByKey[card._key] == card then
			coalescedByKey[card._key] = nil
			keyBurstCounts[card._key] = nil
		end
		for i, c in ipairs(activeNotifs) do
			if c == card then table.remove(activeNotifs, i); break end
		end
		if card.Mode == "Overlap" then
			for i, c in ipairs(overlapList) do
				if c == card then table.remove(overlapList, i); break end
			end
			layoutOverlapDeck()
		end
		if card.Frame.Parent then
			if card.Scale then tween(card.Scale, TWEEN_CLOSE, { Scale = 0.9 }) end
			local tw = tween(card.Frame, TWEEN_CLOSE, { Position = UDim2.new(1, 40, card.Frame.Position.Y.Scale, card.Frame.Position.Y.Offset) })
			tw.Completed:Connect(function()
				if card.Frame.Parent then card.Frame:Destroy() end
			end)
		end
	end

	function win:ClearNotifications()
		for i = #activeNotifs, 1, -1 do
			removeNotif(activeNotifs[i])
		end
		table.clear(coalescedByKey)
		table.clear(keyBurstCounts)
	end

	function win:Notify(nOpts)
		nOpts = nOpts or {}
		local mode = (nOpts.Mode == "Overlap" or nOpts.Style == "Overlap") and "Overlap" or "Stack"
		local duration = nOpts.Duration or 3.5
		local maxDup = nOpts.MaxDuplicates or 3
		local key = tostring(nOpts.Id or nOpts.Title or "Notification")
		local titleText = tostring(nOpts.Title or "Notification")
		local msgText = tostring(nOpts.Message or nOpts.Content or nOpts.Text or "")
		local accentCol = nOpts.Color or nOpts.Accent or self.Theme.Accent

		-- If this key is already coalesced into 1 card, update in-place with zero instance churn
		local keeper = coalescedByKey[key]
		if keeper and not keeper._removed and keeper.Frame.Parent then
			keeper._count += 1
			keeper._expiresAt = os.clock() + duration
			keeper.TitleLbl.Text = titleText
			keeper.MsgLbl.Text = msgText
			keeper.BadgeLbl.Text = "×" .. tostring(keeper._count)
			keeper.BadgeLbl.Visible = true
			return keeper
		end

		-- Track active same-key cards; once > maxDup (default 3), merge down to 1 persistent card
		local sameCards = {}
		for _, c in ipairs(activeNotifs) do
			if not c._removed and c._key == key then
				table.insert(sameCards, c)
			end
		end
		local burstCount = (keyBurstCounts[key] or 0) + 1
		keyBurstCounts[key] = burstCount

		if #sameCards >= maxDup or burstCount > maxDup then
			local target = sameCards[#sameCards]
			if target and not target._removed and target.Frame.Parent then
				for i = 1, #sameCards - 1 do
					removeNotif(sameCards[i])
				end
				coalescedByKey[key] = target
				target._count = math.max(burstCount, (target._count or 1) + 1)
				target._expiresAt = os.clock() + duration
				target.TitleLbl.Text = titleText
				target.MsgLbl.Text = msgText
				target.BadgeLbl.Text = "×" .. tostring(target._count)
				target.BadgeLbl.Visible = true
				return target
			end
		end

		notifOrder += 1
		local isOverlap = (mode == "Overlap")
		local host = isOverlap and notifyOverlapHost or notifyStackHost
		local frame = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = isOverlap and Vector2.new(1, 1) or Vector2.new(0, 0),
			Position = isOverlap and UDim2.new(1, 0, 1, 0) or UDim2.new(0, 0, 0, 0),
			BackgroundColor3 = self.Theme.PopupBg,
			BorderSizePixel = 0,
			LayoutOrder = notifOrder,
			ZIndex = isOverlap and 76 or 71,
			Parent = host,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 7) }),
			create("UIStroke", { Color = self.Theme.BorderHover, Thickness = 1 }),
			create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
		})
		local cardScale = create("UIScale", { Scale = 0.92, Parent = frame })
		tween(cardScale, TWEEN_SPRING, { Scale = 1 })

		-- Left accent bar
		create("Frame", {
			Size = UDim2.new(0, 3, 1, -4),
			Position = UDim2.fromOffset(-4, 2),
			BackgroundColor3 = accentCol,
			BorderSizePixel = 0,
			ZIndex = frame.ZIndex + 1,
			Parent = frame,
		}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

		local topRow = create("Frame", {
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			ZIndex = frame.ZIndex + 1,
			Parent = frame,
		})

		local ic = buildIcon(topRow, nOpts.Icon or "bell", accentCol, 14)
		ic.Position = UDim2.fromOffset(6, 2)
		ic.ZIndex = frame.ZIndex + 1

		local titleLblN = create("TextLabel", {
			Size = UDim2.new(1, -74, 1, 0),
			Position = UDim2.fromOffset(26, 0),
			BackgroundTransparency = 1,
			Font = self.Theme.FontBold,
			Text = titleText,
			TextSize = 12,
			TextColor3 = self.Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = frame.ZIndex + 1,
			Parent = topRow,
		})

		local badgeLbl = create("TextLabel", {
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -20, 0.5, 0),
			BackgroundColor3 = self.Theme.TrackOff,
			BorderSizePixel = 0,
			Font = self.Theme.MonoFont,
			Text = "×1",
			TextSize = 10,
			TextColor3 = self.Theme.TextPrimary,
			Visible = false,
			ZIndex = frame.ZIndex + 2,
			Parent = topRow,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 4) }),
			create("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }),
		})

		local closeBtnN = create("TextButton", {
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.new(1, -16, 0, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = frame.ZIndex + 2,
			Parent = topRow,
		})
		local xIc = buildIcon(closeBtnN, "x", self.Theme.TextMuted, 12)
		xIc.AnchorPoint = Vector2.new(0.5, 0.5)
		xIc.Position = UDim2.fromScale(0.5, 0.5)
		xIc.ZIndex = frame.ZIndex + 2

		local msgLblN = create("TextLabel", {
			Size = UDim2.new(1, -6, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.fromOffset(6, 22),
			BackgroundTransparency = 1,
			Font = self.Theme.Font,
			Text = msgText,
			TextSize = 11,
			TextColor3 = self.Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			ZIndex = frame.ZIndex + 1,
			Parent = frame,
		})

		local card = {
			Frame = frame,
			Scale = cardScale,
			TitleLbl = titleLblN,
			MsgLbl = msgLblN,
			BadgeLbl = badgeLbl,
			Mode = mode,
			_key = key,
			_count = 1,
			_expiresAt = os.clock() + duration,
			_removed = false,
		}
		function card:Dismiss() removeNotif(self) end

		closeBtnN.MouseButton1Click:Connect(function() removeNotif(card) end)
		table.insert(activeNotifs, card)
		if isOverlap then
			table.insert(overlapList, card)
			layoutOverlapDeck()
		end

		-- Lightweight expiry loop (supports dynamic _expiresAt extension during coalescing)
		task.spawn(function()
			while not card._removed and frame.Parent do
				if os.clock() >= card._expiresAt then
					removeNotif(card)
					break
				end
				task.wait(0.1)
			end
		end)

		return card
	end

	if opts.ToggleKey then
		win:_trackConn(UserInputService.InputBegan:Connect(function(inp, gpe)
			if not gpe and inp.KeyCode == opts.ToggleKey then
				win:ToggleVisibility()
			end
		end))
	end

	-- Bottom-Right Resize Handle
	if opts.Resizable ~= false then
		local minW = opts.MinWidth or 580
		local minH = opts.MinHeight or 380
		local grip = create("TextButton", {
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.new(1, -16, 1, -16),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 10,
			Parent = main,
		})
		local resizing, rStart, startSz = false, nil, nil
		grip.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then
				resizing = true
				rStart = inp.Position
				startSz = main.AbsoluteSize
			end
		end)
		win:_trackConn(UserInputService.InputChanged:Connect(function(inp)
			if resizing and inp.UserInputType == Enum.UserInputType.MouseMovement then
				local d = inp.Position - rStart
				main.Size = UDim2.fromOffset(math.max(minW, startSz.X + d.X), math.max(minH, startSz.Y + d.Y))
			end
		end))
		win:_trackConn(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
		end))
	end

	function win:_applySearchFilter()
		local q = self._searchQuery
		local activeHasMatch = false
		local firstMatchingTab = nil
		for _, tab in ipairs(self._tabs) do
			local tabMatches = 0
			for _, sec in ipairs(tab._allSections) do
				local visibleCount = 0
				for _, ctrl in ipairs(sec._controls) do
					local show = (q == "") or (ctrl.SearchText:find(q, 1, true) ~= nil)
					ctrl.Row.Visible = show
					if show then visibleCount += 1 end
				end
				if q ~= "" and sec._titleText:find(q, 1, true) then
					for _, ctrl in ipairs(sec._controls) do ctrl.Row.Visible = true end
					visibleCount = math.max(1, #sec._controls)
				end
				sec.Frame.Visible = (q == "") or (visibleCount > 0)
				tabMatches += visibleCount
			end
			for _, sec in ipairs(tab._allSections) do
				if sec._syncLayout then sec._syncLayout(); break end
			end
			if tabMatches > 0 then
				if tab == self._activeTab then activeHasMatch = true end
				if not firstMatchingTab then firstMatchingTab = tab end
			end
		end
		if q ~= "" and not activeHasMatch and firstMatchingTab then
			firstMatchingTab:Select()
		end
	end

	function win:SetTitle(t) titleLbl.Text = t or "" end
	function win:SetSubtitle(s)
		subtitleLbl.Text = s or ""
		subtitleLbl.Visible = s ~= nil and s ~= ""
		titleTopRow.Position = UDim2.fromOffset(0, subtitleLbl.Visible and 6 or 15)
	end
	function win:SetVersion(v)
		versionPill.Text = v or ""
		versionPill.Visible = v ~= nil and v ~= ""
	end
	function win:SetTheme(overrides)
		for k, v in pairs(overrides or {}) do self.Theme[k] = v end
		for _, b in ipairs(self._bindings) do
			if b.Inst and b.Inst.Parent and self.Theme[b.Token] ~= nil then
				b.Inst[b.Prop] = self.Theme[b.Token]
			end
		end
		for _, cb in ipairs(self._themeCallbacks) do cb() end
	end
	function win:SetTextColor(primary, secondary, muted)
		local bg = self.Theme.WindowBg
		local patch = {
			TextPrimary = primary,
			TextSecondary = secondary or primary:Lerp(bg, 0.22),
			TextMuted = muted or primary:Lerp(bg, 0.42),
		}
		self:SetTheme(patch)
	end
	function win:SetAccent(accentColor)
		self:SetTheme({ Accent = accentColor, TrackOn = accentColor })
	end
	function win:Destroy()
		self:_closePopup()
		for _, c in ipairs(self._conns) do c:Disconnect() end
		table.clear(self._conns)
		screenGui:Destroy()
	end

	--// TabSection & Tab Builders
	local defaultSection = nil

	local H_ALIGN = {
		Left = Enum.HorizontalAlignment.Left,
		Center = Enum.HorizontalAlignment.Center,
		Right = Enum.HorizontalAlignment.Right,
	}
	local V_ALIGN = {
		Top = Enum.VerticalAlignment.Top,
		Center = Enum.VerticalAlignment.Center,
		Bottom = Enum.VerticalAlignment.Bottom,
	}

	local function getSectionNaturalHeight(sec)
		local isNoSlide = sec._effectiveNoSlide
		if sec._fixedH and not isNoSlide then
			return sec._fixedH
		end
		local contentH = sec._container and sec._container.AbsoluteSize.Y or 0
		return math.max(sec._fixedH or 0, contentH)
	end

	local function applyNoSlideToSection(sec, noSlide)
		sec._effectiveNoSlide = noSlide == true
		if sec._scrollFrame then
			sec._scrollFrame.ScrollingEnabled = not sec._effectiveNoSlide
			sec._scrollFrame.ScrollBarThickness = sec._effectiveNoSlide and 0 or 2
			if sec._effectiveNoSlide then
				sec._scrollFrame.CanvasPosition = Vector2.zero
				sec._scrollFrame.AutomaticSize = Enum.AutomaticSize.Y
				sec._scrollFrame.Size = UDim2.new(1, 0, 0, 0)
				sec._scrollFrame.Position = UDim2.fromOffset(0, 0)
			else
				sec._scrollFrame.AutomaticSize = Enum.AutomaticSize.None
				sec._scrollFrame.Size = UDim2.new(1, -4, 1, -8)
				sec._scrollFrame.Position = UDim2.fromOffset(0, 4)
			end
		end
		if sec._fixedH then
			if sec._effectiveNoSlide then
				sec.Frame.AutomaticSize = Enum.AutomaticSize.Y
				sec.Frame.Size = UDim2.new(sec._wScale, sec._wOff, 0, 0)
				if sec._sizeConstraint then sec._sizeConstraint.MinSize = Vector2.new(0, sec._fixedH) end
			else
				sec.Frame.AutomaticSize = Enum.AutomaticSize.None
				sec.Frame.Size = UDim2.new(sec._wScale, sec._wOff, 0, sec._fixedH)
				if sec._sizeConstraint then sec._sizeConstraint.MinSize = Vector2.new(0, 0) end
			end
		end
	end

	local function createRouteContainer(tab, parentHost, routeOpts)
		routeOpts = routeOpts or {}
		local isNoSlide = routeOpts.NoSlide
		if isNoSlide == nil then isNoSlide = tab._noSlide end
		local alignRows = routeOpts.AlignRows
		if alignRows == nil then alignRows = tab._alignRows end
		alignRows = (alignRows ~= false)

		local routePage = create("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollingEnabled = true,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = theme.TrackOff,
			ScrollBarImageTransparency = 0.35,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			Visible = false,
			Parent = parentHost,
		}, {
			create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 10) }),
		})
		local routeLayout = create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			HorizontalAlignment = H_ALIGN[routeOpts.Align] or Enum.HorizontalAlignment.Left,
			VerticalAlignment = V_ALIGN[routeOpts.VerticalAlign] or Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = routePage,
		})

		local gridEnabled = false
		local gridColumns = 12
		local gridRowH = 34
		local gridGap = 10
		local gridLayoutMap = {}
		local animateNextGrid = false

		local function loadGridConfig(raw)
			if not raw then gridEnabled = false; return end
			gridEnabled = true
			if type(raw) ~= "table" then return end
			gridColumns = raw.Columns or raw.Cols or gridColumns
			gridRowH = raw.RowHeight or gridRowH
			gridGap = raw.Gap or gridGap
			local srcMap = raw.Layout or raw
			gridLayoutMap = {}
			for k, v in pairs(srcMap) do
				if type(v) == "table" and (v.w or v.h or v.x or v.y) then
					gridLayoutMap[k] = v
				end
			end
		end
		loadGridConfig(routeOpts.Grid or tab._grid)

		local routeObj = {
			Title = routeOpts.Title or "Route",
			Page = routePage,
			_layout = routeLayout,
			_noSlide = isNoSlide == true,
			_alignRows = alignRows,
			_gridEnabled = gridEnabled,
			_sections = {},
			_subRoutes = {},
			_subBar = nil,
		}

		local alignScheduled = false
		local function syncRowAlignment()
			if alignScheduled then return end
			alignScheduled = true
			task.defer(function()
				alignScheduled = false
				if not routePage.Parent then return end
				local visibleSecs = {}
				for _, sec in ipairs(routeObj._sections) do
					if sec.Frame.Visible and sec._sizeConstraint then
						table.insert(visibleSecs, sec)
					end
				end
				-- 12-column explicit Grid layout (equal Y sorted in declaration order)
				if routeObj._gridEnabled and #routeObj._subRoutes == 0 then
					if routeLayout.Parent then routeLayout.Parent = nil end
					routePage.AutomaticCanvasSize = Enum.AutomaticSize.None
					local availW = math.floor((routePage.AbsoluteWindowSize.X > 0 and routePage.AbsoluteWindowSize.X or routePage.AbsoluteSize.X) - 12)
					if availW < 40 then return end
					local colW = (availW - (gridColumns - 1) * gridGap) / gridColumns
					local items = {}
					for _, sec in ipairs(visibleSecs) do
						local spec = sec._gridSpec or (sec._id and gridLayoutMap[sec._id]) or {}
						local gy = tonumber(spec.y) or 0
						table.insert(items, {
							sec = sec,
							x = spec.x ~= nil and tonumber(spec.x) or nil,
							y = gy,
							w = math.clamp(tonumber(spec.w) or 6, 1, gridColumns),
							h = math.max(1, tonumber(spec.h) or 4),
							order = sec._declOrder or 0,
						})
					end
					table.sort(items, function(a, b)
						if a.y == b.y then return a.order < b.order end
						return a.y < b.y
					end)
					local rowCursorX = {}
					local maxBottom = 0
					local anim = animateNextGrid
					animateNextGrid = false
					for _, it in ipairs(items) do
						local gx = it.x
						if gx == nil then
							gx = rowCursorX[it.y] or 0
							rowCursorX[it.y] = gx + it.w
						else
							rowCursorX[it.y] = math.max(rowCursorX[it.y] or 0, gx + it.w)
						end
						gx = math.clamp(gx, 0, gridColumns - it.w)
						local px = math.floor(gx * (colW + gridGap) + 0.5)
						local pw = math.floor(it.w * colW + (it.w - 1) * gridGap + 0.5)
						local py = math.floor(it.y * (gridRowH + gridGap) + 0.5)
						local ph = math.floor(it.h * gridRowH + (it.h - 1) * gridGap + 0.5)
						local f = it.sec.Frame
						f.AutomaticSize = Enum.AutomaticSize.None
						it.sec._sizeConstraint.MinSize = Vector2.new(0, 0)
						if it.sec._scrollFrame then
							it.sec._scrollFrame.AutomaticSize = Enum.AutomaticSize.None
							it.sec._scrollFrame.Size = UDim2.new(1, -4, 1, -8)
							it.sec._scrollFrame.Position = UDim2.fromOffset(0, 4)
							local overflow = it.sec._container and (it.sec._container.AbsoluteSize.Y > ph + 2)
							it.sec._scrollFrame.ScrollingEnabled = overflow == true
							it.sec._scrollFrame.ScrollBarThickness = overflow and 2 or 0
						end
						if anim then
							tween(f, TWEEN_SMOOTH, { Position = UDim2.fromOffset(px, py), Size = UDim2.fromOffset(pw, ph) })
						else
							f.Position = UDim2.fromOffset(px, py)
							f.Size = UDim2.fromOffset(pw, ph)
						end
						maxBottom = math.max(maxBottom, py + ph)
					end
					routePage.CanvasSize = UDim2.fromOffset(0, maxBottom + 16)
					return
				end
				-- Masonry skyline packing when auto row alignment is disabled (and no nested sub-bar)
				if not routeObj._alignRows and #routeObj._subRoutes == 0 then
					if routeLayout.Parent then routeLayout.Parent = nil end
					routePage.AutomaticCanvasSize = Enum.AutomaticSize.None
					local availW = math.floor((routePage.AbsoluteWindowSize.X > 0 and routePage.AbsoluteWindowSize.X or routePage.AbsoluteSize.X) - 8)
					if availW < 40 then return end
					local gap = 10
					local segs = { { x0 = 0, x1 = availW, y = 0 } }
					local maxBottom = 0
					for _, sec in ipairs(visibleSecs) do
						sec._sizeConstraint.MinSize = Vector2.new(0, (sec._effectiveNoSlide and sec._fixedH) or 0)
						local w = sec.Frame.AbsoluteSize.X > 0 and sec.Frame.AbsoluteSize.X or math.max(40, math.floor(sec._wScale * availW + sec._wOff))
						w = math.min(w, availW)
						local h = math.max(sec.Frame.AbsoluteSize.Y, getSectionNaturalHeight(sec))
						local bestX, bestY = 0, math.huge
						local tried = {}
						local function tryCand(cx)
							if tried[cx] or (cx + w) > (availW + 4) then return end
							tried[cx] = true
							local cy = 0
							for _, seg in ipairs(segs) do
								if seg.x1 > cx and seg.x0 < (cx + w) then
									if seg.y > cy then cy = seg.y end
								end
							end
							if cy < bestY or (cy == bestY and cx < bestX) then
								bestX, bestY = cx, cy
							end
						end
						tryCand(0)
						for _, seg in ipairs(segs) do tryCand(seg.x1) end
						sec.Frame.Position = UDim2.fromOffset(bestX, bestY)
						maxBottom = math.max(maxBottom, bestY + h)
						local ax, bx = bestX, math.min(availW, bestX + w + gap)
						local newY = bestY + h + gap
						local nextSegs, inserted = {}, false
						for _, seg in ipairs(segs) do
							if seg.x1 <= ax or seg.x0 >= bx then
								table.insert(nextSegs, seg)
							else
								if seg.x0 < ax then table.insert(nextSegs, { x0 = seg.x0, x1 = ax, y = seg.y }) end
								if not inserted then table.insert(nextSegs, { x0 = ax, x1 = bx, y = newY }); inserted = true end
								if seg.x1 > bx then table.insert(nextSegs, { x0 = bx, x1 = seg.x1, y = seg.y }) end
							end
						end
						segs = nextSegs
					end
					routePage.CanvasSize = UDim2.fromOffset(0, maxBottom + 16)
					return
				end
				if not routeLayout.Parent then
					routeLayout.Parent = routePage
					routePage.AutomaticCanvasSize = Enum.AutomaticSize.Y
					routePage.CanvasSize = UDim2.new()
				end
				if not routeObj._alignRows then
					for _, sec in ipairs(visibleSecs) do
						sec._sizeConstraint.MinSize = Vector2.new(0, (sec._effectiveNoSlide and sec._fixedH) or 0)
					end
					return
				end
				-- Group sections sharing the same Y row and match all cards in that row to max natural height
				local rows = {}
				for _, sec in ipairs(visibleSecs) do
					local sy = sec.Frame.AbsolutePosition.Y
					local placed = false
					for _, row in ipairs(rows) do
						if math.abs(row.y - sy) < 6 then
							table.insert(row.items, sec)
							placed = true
							break
						end
					end
					if not placed then
						table.insert(rows, { y = sy, items = { sec } })
					end
				end
				for _, row in ipairs(rows) do
					local maxH = 0
					for _, sec in ipairs(row.items) do
						maxH = math.max(maxH, getSectionNaturalHeight(sec))
					end
					for _, sec in ipairs(row.items) do
						local targetMin = (#row.items > 1) and maxH or ((sec._effectiveNoSlide and sec._fixedH) or 0)
						if sec._sizeConstraint.MinSize.Y ~= targetMin then
							sec._sizeConstraint.MinSize = Vector2.new(0, targetMin)
						end
					end
				end
			end)
		end

		routeObj._syncLayout = syncRowAlignment
		routeLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncRowAlignment)
		routePage:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncRowAlignment)
		routePage:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(syncRowAlignment)
		routePage:GetPropertyChangedSignal("Visible"):Connect(syncRowAlignment)

		function routeObj:SetNoSlide(enabled)
			self._noSlide = enabled == true
			for _, sec in ipairs(self._sections) do
				applyNoSlideToSection(sec, self._noSlide or sec._ownNoSlide)
			end
			syncRowAlignment()
		end

		function routeObj:SetAlign(hAlign, vAlign)
			if hAlign and H_ALIGN[hAlign] then routeLayout.HorizontalAlignment = H_ALIGN[hAlign] end
			if vAlign and V_ALIGN[vAlign] then routeLayout.VerticalAlignment = V_ALIGN[vAlign] end
		end

		function routeObj:SetAlignRows(enabled)
			self._alignRows = enabled ~= false
			syncRowAlignment()
		end

		function routeObj:SetGridLayout(layoutMap, animate)
			if type(layoutMap) == "table" then
				loadGridConfig(layoutMap)
				self._gridEnabled = true
				animateNextGrid = animate ~= false
				syncRowAlignment()
			end
		end

		function routeObj:Section(secOpts)
			secOpts = secOpts or {}
			local wScale, wOff = parseWidthSpec(secOpts.Width)
			local fixedH = secOpts.Height
			local ownNoSlide = secOpts.NoSlide == true
			local secNoSlide = ownNoSlide or self._noSlide or tab._noSlide
			local usesGrid = routeObj._gridEnabled == true

			local secFrame = create("Frame", {
				Size = (fixedH and not secNoSlide) and UDim2.new(wScale, wOff, 0, fixedH) or UDim2.new(wScale, wOff, 0, 0),
				AutomaticSize = (fixedH and not secNoSlide) and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
				BackgroundColor3 = win.Theme.CardBg,
				BorderSizePixel = 0,
				ClipsDescendants = usesGrid,
				Parent = routePage,
			}, {
				create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				create("UIStroke", { Color = win.Theme.Border, Thickness = 1 }),
				create("UIGradient", { Rotation = 45, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(224, 224, 232)) }),
			})
			local sizeConstraint = create("UISizeConstraint", {
				MinSize = Vector2.new(0, (secNoSlide and fixedH) or 0),
				Parent = secFrame,
			})
			win:_bindTheme(secFrame, "BackgroundColor3", "CardBg")
			win:_bindTheme(secFrame:FindFirstChildOfClass("UIStroke"), "Color", "Border")

			local setMainIconFn = attachMainIcon(secFrame, win, secOpts.MainIcon)

			local containerParent = secFrame
			local secScroll = nil
			if fixedH or usesGrid then
				secScroll = create("ScrollingFrame", {
					Size = (secNoSlide and not usesGrid) and UDim2.new(1, 0, 0, 0) or UDim2.new(1, -4, 1, -8),
					Position = (secNoSlide and not usesGrid) and UDim2.fromOffset(0, 0) or UDim2.fromOffset(0, 4),
					AutomaticSize = (secNoSlide and not usesGrid) and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ScrollingEnabled = not secNoSlide and not usesGrid,
					ScrollBarThickness = (secNoSlide or usesGrid) and 0 or 2,
					ScrollBarImageColor3 = win.Theme.TrackOff,
					ScrollBarImageTransparency = 0.4,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(),
					ZIndex = 2,
					Parent = secFrame,
				})
				containerParent = secScroll
			end

			local inner = create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ZIndex = 2,
				Parent = containerParent,
			}, {
				create("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
			})
			local innerLayout = create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = H_ALIGN[secOpts.Align] or Enum.HorizontalAlignment.Left,
				VerticalAlignment = V_ALIGN[secOpts.VerticalAlign] or Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, 10),
				Parent = inner,
			})
			inner:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncRowAlignment)

			if secOpts.Title then
				local secTitle = create("TextLabel", {
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Font = win.Theme.FontBold,
					Text = secOpts.Title,
					TextSize = 13,
					TextColor3 = win.Theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = inner,
				})
				win:_bindTheme(secTitle, "TextColor3", "TextPrimary")
			end

			local secObj = setmetatable({
				_window = win,
				_container = inner,
				_innerLayout = innerLayout,
				_controls = {},
				_titleText = (secOpts.Title or ""):lower(),
				_id = secOpts.Id or secOpts.Name or secOpts.Key,
				_gridSpec = secOpts.Grid,
				_declOrder = #self._sections + 1,
				_wScale = wScale,
				_wOff = wOff,
				_fixedH = fixedH,
				_ownNoSlide = ownNoSlide,
				_effectiveNoSlide = secNoSlide == true,
				_scrollFrame = secScroll,
				_sizeConstraint = sizeConstraint,
				_syncLayout = syncRowAlignment,
				Frame = secFrame,
			}, ContainerMixin)

			function secObj:SetAlign(hAlign, vAlign)
				if hAlign and H_ALIGN[hAlign] then self._innerLayout.HorizontalAlignment = H_ALIGN[hAlign] end
				if vAlign and V_ALIGN[vAlign] then self._innerLayout.VerticalAlignment = V_ALIGN[vAlign] end
			end
			function secObj:SetNoSlide(enabled)
				self._ownNoSlide = enabled == true
				applyNoSlideToSection(self, self._ownNoSlide or routeObj._noSlide or tab._noSlide)
				syncRowAlignment()
			end
			function secObj:SetGrid(spec, animate)
				self._gridSpec = spec
				animateNextGrid = animate ~= false
				syncRowAlignment()
			end
			function secObj:SetMainIcon(iconOpts)
				setMainIconFn(iconOpts)
			end

			table.insert(self._sections, secObj)
			table.insert(tab._allSections, secObj)
			syncRowAlignment()
			return secObj
		end

		function routeObj:Route(subOpts)
			subOpts = subOpts or {}
			if not self._subBar then
				self._subBar = create("Frame", {
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					LayoutOrder = -100,
					Parent = routePage,
				}, {
					create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
				})
				self._subHost = create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = -99,
					Parent = routePage,
				})
			end

			local subRoute = createRouteContainer(tab, self._subHost, subOpts)
			subRoute.Page.AutomaticSize = Enum.AutomaticSize.Y
			subRoute.Page.Size = UDim2.new(1, 0, 0, 0)
			subRoute.Page.ScrollingEnabled = false

			local subTitle = subOpts.Title or "SubRoute"
			local pillW = TextService:GetTextSize(subTitle, 11, win.Theme.FontBold, Vector2.new(1000, 26)).X
			local pill = create("TextButton", {
				Size = UDim2.fromOffset(math.ceil(pillW) + 24, 26),
				BackgroundColor3 = win.Theme.ControlBg,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = win.Theme.FontBold,
				Text = subTitle,
				TextSize = 11,
				TextColor3 = win.Theme.TextSecondary,
				Parent = self._subBar,
			}, {
				create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				create("UIStroke", { Color = win.Theme.BorderHover, Transparency = 0.25, Thickness = 1 }),
			})
			subRoute._pill = pill
			subRoute._pillStroke = pill:FindFirstChildOfClass("UIStroke")
			table.insert(self._subRoutes, subRoute)

			local function activateSub()
				for _, sr in ipairs(self._subRoutes) do
					local on = sr == subRoute
					sr.Page.Visible = on
					tween(sr._pill, TWEEN_FAST, {
						BackgroundColor3 = on and win.Theme.Accent or win.Theme.ControlBg,
						TextColor3 = on and contrastOn(win.Theme.Accent) or win.Theme.TextSecondary,
					})
					tween(sr._pillStroke, TWEEN_FAST, {
						Color = on and win.Theme.Accent or win.Theme.BorderHover,
						Transparency = on and 0 or 0.25,
					})
				end
			end

			pill.MouseButton1Click:Connect(activateSub)
			if #self._subRoutes == 1 then activateSub() end
			subRoute.Activate = activateSub
			return subRoute
		end

		function routeObj:Navigate(target)
			for _, sr in ipairs(self._subRoutes) do
				if sr == target or sr.Title == target then sr.Activate(); break end
			end
		end

		return routeObj
	end

	local function buildTab(tabOpts, tabSectionObj)
		tabOpts = tabOpts or {}
		local btn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = theme.ControlBg,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Parent = sideScroll,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 8) }),
			create("UIStroke", { Color = theme.BorderHover, Transparency = 1, Thickness = 1 }),
		})
		local btnStroke = btn:FindFirstChildOfClass("UIStroke")

		local indicator = create("Frame", {
			Size = UDim2.new(0, 3, 0, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, 0),
			BackgroundColor3 = theme.Accent,
			BorderSizePixel = 0,
			Parent = btn,
		}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		win:_bindTheme(indicator, "BackgroundColor3", "Accent")

		local icon = buildIcon(btn, tabOpts.Icon or "circle-dot", theme.TextMuted, 16)
		icon.Position = UDim2.new(0, 12, 0.5, -8)

		local tabLbl = create("TextLabel", {
			Size = UDim2.new(1, -46, 1, 0),
			Position = UDim2.fromOffset(36, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			Text = tabOpts.Title or "Tab",
			TextSize = 13,
			TextColor3 = theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = btn,
		})

		local badgeLbl = create("TextLabel", {
			Size = UDim2.fromOffset(26, 18),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			BackgroundColor3 = tabOpts.BadgeColor or Color3.fromRGB(34, 139, 76),
			BorderSizePixel = 0,
			Font = theme.FontBold,
			Text = tabOpts.Badge and tostring(tabOpts.Badge) or "",
			TextSize = 10,
			TextColor3 = Color3.new(1, 1, 1),
			Visible = tabOpts.Badge ~= nil and tabOpts.Badge ~= "",
			Parent = btn,
		}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

		local page = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = pageHost,
		}, {
			create("UIPadding", { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 18) }),
		})

		local pHeader = create("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, Parent = page })
		local pIcon = buildIcon(pHeader, tabOpts.Icon or "circle-dot", theme.TextPrimary, 20)
		pIcon.Position = UDim2.fromOffset(0, 2)
		if pIcon:IsA("ImageLabel") then win:_bindTheme(pIcon, "ImageColor3", "TextPrimary") end

		local pTitle = create("TextLabel", {
			Size = UDim2.new(1, -28, 0, 22),
			Position = UDim2.fromOffset(26, 0),
			BackgroundTransparency = 1,
			Font = theme.FontBold,
			Text = tabOpts.Title or "Tab",
			TextSize = 18,
			TextColor3 = theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = pHeader,
		})
		win:_bindTheme(pTitle, "TextColor3", "TextPrimary")

		local pSub = create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 14),
			Position = UDim2.fromOffset(0, 24),
			BackgroundTransparency = 1,
			Font = theme.Font,
			Text = tabOpts.Subtitle or "",
			TextSize = 11,
			TextColor3 = theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = pHeader,
		})
		win:_bindTheme(pSub, "TextColor3", "TextMuted")

		-- Route underline bar with sliding indicator
		local routeBar = create("Frame", {
			Size = UDim2.new(1, 0, 0, 32),
			Position = UDim2.fromOffset(0, 48),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = page,
		})
		local routeBarDivider = create("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, -1),
			BackgroundColor3 = theme.Divider,
			BorderSizePixel = 0,
			Parent = routeBar,
		})
		win:_bindTheme(routeBarDivider, "BackgroundColor3", "Divider")

		local routeUnderline = create("Frame", {
			Size = UDim2.fromOffset(0, 2),
			Position = UDim2.new(0, 0, 1, -2),
			BackgroundColor3 = theme.Accent,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = routeBar,
		})
		win:_bindTheme(routeUnderline, "BackgroundColor3", "Accent")

		local routeButtons = create("Frame", {
			Size = UDim2.new(1, 0, 1, -1),
			BackgroundTransparency = 1,
			Parent = routeBar,
		}, {
			create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 22), SortOrder = Enum.SortOrder.LayoutOrder }),
		})

		local routeHost = create("Frame", {
			Size = UDim2.new(1, 0, 1, -48),
			Position = UDim2.fromOffset(0, 48),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = page,
		})

		local initialNoSlide = tabOpts.NoSlide
		if initialNoSlide == nil and tabSectionObj then
			initialNoSlide = tabSectionObj.NoSlide
		end
		local initialAlignRows = tabOpts.AlignRows
		if initialAlignRows == nil and tabSectionObj then
			initialAlignRows = tabSectionObj.AlignRows
		end
		if initialAlignRows == nil then
			initialAlignRows = win._alignRows
		end
		local tabObj = {
			Title = tabOpts.Title or "Tab",
			_noSlide = initialNoSlide == true,
			_alignRows = initialAlignRows ~= false,
			_grid = tabOpts.Grid,
			_routes = {},
			_activeRoute = nil,
			_allSections = {},
			_implicitRoute = nil,
		}
		function tabObj:SetBadge(text, col)
			if text == nil or text == "" then
				badgeLbl.Visible = false
			else
				local s = tostring(text)
				badgeLbl.Text = s
				badgeLbl.Size = UDim2.fromOffset(math.max(22, #s * 7 + 12), 18)
				if col then badgeLbl.BackgroundColor3 = col end
				badgeLbl.Visible = true
			end
		end
		local slideTween = nil

		function tabObj:SetNoSlide(enabled)
			self._noSlide = enabled == true
			for _, r in ipairs(self._routes) do
				r:SetNoSlide(self._noSlide)
			end
			if self._implicitRoute then
				self._implicitRoute:SetNoSlide(self._noSlide)
			end
		end

		function tabObj:SetAlignRows(enabled)
			self._alignRows = enabled ~= false
			for _, r in ipairs(self._routes) do
				r:SetAlignRows(self._alignRows)
			end
			if self._implicitRoute then
				self._implicitRoute:SetAlignRows(self._alignRows)
			end
		end

		local function setTabVisual(active, animate)
			local bgT = active and 0.12 or 1
			local stT = active and 0.45 or 1
			local indH = active and 18 or 0
			local txtCol = active and win.Theme.TextPrimary or win.Theme.TextMuted
			if animate then
				tween(btn, TWEEN_FAST, { BackgroundTransparency = bgT })
				tween(btnStroke, TWEEN_FAST, { Transparency = stT })
				tween(indicator, TWEEN_SMOOTH, { Size = UDim2.new(0, 3, 0, indH) })
				tween(tabLbl, TWEEN_FAST, { TextColor3 = txtCol })
			else
				btn.BackgroundTransparency = bgT
				btnStroke.Transparency = stT
				indicator.Size = UDim2.new(0, 3, 0, indH)
				tabLbl.TextColor3 = txtCol
			end
			btn.BackgroundColor3 = win.Theme.ControlBg
			btnStroke.Color = win.Theme.BorderHover
			tabLbl.Font = active and win.Theme.FontBold or win.Theme.Font
			tabLbl.TextSize = 13
			setIconColor(icon, active and win.Theme.TextPrimary or win.Theme.TextMuted)
		end

		local function moveUnderlineTo(rBtn, animate)
			task.defer(function()
				if not rBtn.Parent or not routeBar.Parent then return end
				local x = rBtn.AbsolutePosition.X - routeBar.AbsolutePosition.X
				local w = rBtn.AbsoluteSize.X
				if w <= 0 then return end
				if animate then
					tween(routeUnderline, TWEEN_SMOOTH, { Position = UDim2.new(0, x, 1, -2), Size = UDim2.fromOffset(w, 2) })
				else
					routeUnderline.Position = UDim2.new(0, x, 1, -2)
					routeUnderline.Size = UDim2.fromOffset(w, 2)
				end
			end)
		end

		function tabObj:Select(noAnim)
			for _, other in ipairs(win._tabs) do
				other._page.Visible = false
				other._setVisual(false, not noAnim)
			end
			page.Visible = true
			if slideTween then slideTween:Cancel(); slideTween = nil end
			local targetY = #self._routes > 0 and 88 or 48
			if noAnim then
				routeHost.Position = UDim2.fromOffset(0, targetY)
			else
				routeHost.Position = UDim2.fromOffset(0, targetY + 8)
				slideTween = tween(routeHost, TWEEN_SMOOTH, { Position = UDim2.fromOffset(0, targetY) })
			end
			setTabVisual(true, not noAnim)
			win._activeTab = self
			if self._implicitRoute and self._implicitRoute._syncLayout then self._implicitRoute._syncLayout() end
			if self._activeRoute and self._activeRoute._syncLayout then self._activeRoute._syncLayout() end
			if self._activeRoute and self._activeRoute._btn then moveUnderlineTo(self._activeRoute._btn, false) end
		end

		tabObj._page = page
		tabObj._setVisual = setTabVisual
		win:_onThemeUpdate(function() setTabVisual(win._activeTab == tabObj, false) end)

		btn.MouseEnter:Connect(function()
			if win._activeTab ~= tabObj then
				tween(btn, TWEEN_FAST, { BackgroundTransparency = 0.65 })
				tween(tabLbl, TWEEN_FAST, { TextColor3 = win.Theme.TextSecondary })
			end
		end)
		btn.MouseLeave:Connect(function()
			if win._activeTab ~= tabObj then
				tween(btn, TWEEN_FAST, { BackgroundTransparency = 1 })
				tween(tabLbl, TWEEN_FAST, { TextColor3 = win.Theme.TextMuted })
			end
		end)
		btn.MouseButton1Click:Connect(function()
			win:_closePopup()
			tabObj:Select()
		end)

		function tabObj:Route(rOpts)
			rOpts = rOpts or {}
			if slideTween then slideTween:Cancel(); slideTween = nil end
			routeBar.Visible = true
			routeHost.Position = UDim2.fromOffset(0, 88)
			routeHost.Size = UDim2.new(1, 0, 1, -88)

			local rObj = createRouteContainer(self, routeHost, rOpts)

			local rTitle = rOpts.Title or "Route"
			local rBtn = create("TextButton", {
				Size = UDim2.fromOffset(0, 31),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				Parent = routeButtons,
			})
			local rLayout = create("Frame", {
				Size = UDim2.fromOffset(0, 28),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Parent = rBtn,
			}, {
				create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local rIcon = rOpts.Icon and buildIcon(rLayout, rOpts.Icon, win.Theme.TextMuted, 13) or nil
			local rLbl = create("TextLabel", {
				Size = UDim2.fromOffset(0, 18),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Font = win.Theme.FontBold,
				Text = rTitle,
				TextSize = 12,
				TextColor3 = win.Theme.TextMuted,
				Parent = rLayout,
			})

			rObj._btn = rBtn
			rObj._lbl = rLbl
			rObj._icon = rIcon
			table.insert(self._routes, rObj)

			function rObj:Activate(noAnim)
				for _, other in ipairs(tabObj._routes) do
					local on = other == rObj
					other.Page.Visible = on
					local col = on and win.Theme.TextPrimary or win.Theme.TextMuted
					tween(other._lbl, TWEEN_FAST, { TextColor3 = col })
					if other._icon then setIconColor(other._icon, col) end
				end
				tabObj._activeRoute = rObj
				moveUnderlineTo(rBtn, not noAnim)
			end

			rBtn.MouseButton1Click:Connect(function()
				win:_closePopup()
				rObj:Activate(false)
			end)
			win:_onThemeUpdate(function()
				for _, r in ipairs(tabObj._routes) do
					local col = (tabObj._activeRoute == r) and win.Theme.TextPrimary or win.Theme.TextMuted
					r._lbl.TextColor3 = col
					if r._icon then setIconColor(r._icon, col) end
				end
			end)

			if #self._routes == 1 then rObj:Activate(true) end
			return rObj
		end

		tabObj.SubTab = tabObj.Route

		function tabObj:Navigate(target)
			for _, r in ipairs(self._routes) do
				if r == target or r.Title == target then r:Activate(false); return true end
			end
			return false
		end

		function tabObj:Section(secOpts)
			if not self._implicitRoute then
				self._implicitRoute = createRouteContainer(self, routeHost, { Title = "Main", AlignRows = self._alignRows })
				self._implicitRoute.Page.Visible = true
			end
			return self._implicitRoute:Section(secOpts)
		end

		table.insert(win._tabs, tabObj)
		if #win._tabs == 1 then tabObj:Select(true) end
		return tabObj
	end

	function win:TabSection(titleOrOpts, extraOpts)
		local secOpts = type(titleOrOpts) == "table" and titleOrOpts or (extraOpts or {})
		local title = type(titleOrOpts) == "table" and (titleOrOpts.Title or titleOrOpts.Name) or titleOrOpts
		local hdr = create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Font = theme.FontBold,
			Text = string.upper(title or "SECTION"),
			TextSize = 10,
			TextColor3 = theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = sideScroll,
		}, { create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 6) }) })
		win:_bindTheme(hdr, "TextColor3", "TextMuted")

		local secAlignRows = secOpts.AlignRows
		if secAlignRows == nil then secAlignRows = win._alignRows end
		local secObj = {
			NoSlide = secOpts.NoSlide == true,
			AlignRows = secAlignRows ~= false,
			_tabs = {},
		}
		function secObj:Tab(tabOpts)
			local t = buildTab(tabOpts, self)
			table.insert(self._tabs, t)
			return t
		end
		function secObj:SetTitle(newTitle) hdr.Text = string.upper(newTitle or "") end
		function secObj:SetNoSlide(enabled)
			self.NoSlide = enabled == true
			for _, t in ipairs(self._tabs) do
				t:SetNoSlide(self.NoSlide)
			end
		end
		function secObj:SetAlignRows(enabled)
			self.AlignRows = enabled ~= false
			for _, t in ipairs(self._tabs) do
				t:SetAlignRows(self.AlignRows)
			end
		end
		return secObj
	end

	function win:Tab(tabOpts)
		if not defaultSection then defaultSection = self:TabSection("MAIN") end
		return defaultSection:Tab(tabOpts)
	end

	return win
end

if getgenv then
	getgenv().N51va = N51va
end

return N51va
