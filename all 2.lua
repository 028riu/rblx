-- LocalScript (StarterPlayerScripts hoặc StarterGui)
-- Menu UI: draggable, resizable, minimize, close, tabs, keybind (Alt / Alt+Key)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

-- ====== CONFIG ======
local DEFAULT_SIZE = UDim2.fromOffset(360, 260)
local MIN_SIZE = Vector2.new(280, 190)
local MAX_SIZE = Vector2.new(720, 520)

-- Keybind state
local bind = {
	altOnly = false,
	requireAlt = false,
	key = Enum.KeyCode.RightShift,
	display = "RightShift",
}

local function normalizeKeyName(s: string)
	s = (s or ""):gsub("%s+", ""):lower()
	return s
end

local function parseKeybind(text: string)
	-- Accept:
	-- "RightShift"
	-- "Alt"
	-- "Alt+Q" / "alt+e" / "ALT+RightShift"
	local raw = (text or "")
	local s = normalizeKeyName(raw)

	if s == "" then
		return nil, "Empty"
	end

	local parts = {}
	for token in s:gmatch("[^%+]+") do
		table.insert(parts, token)
	end

	local hasAlt = false
	local other = nil

	for _, p in ipairs(parts) do
		if p == "alt" or p == "lalt" or p == "leftalt" or p == "ralt" or p == "rightalt" then
			hasAlt = true
		else
			other = p
		end
	end

	if hasAlt and not other then
		return {
			altOnly = true,
			requireAlt = false,
			key = nil,
			display = "Alt",
		}
	end

	-- Map other -> Enum.KeyCode
	local function toKeyCode(token: string)
		-- Common aliases
		local alias = {
			rshift = "RightShift", rightshift = "RightShift",
			lshift = "LeftShift", leftshift = "LeftShift",
			rctrl = "RightControl", rightctrl = "RightControl",
			lctrl = "LeftControl", leftctrl = "LeftControl",
			esc = "Escape",
			del = "Delete",
			space = "Space",
			enter = "Return",
			tab = "Tab",
		}
		token = alias[token] or token

		-- Single letter/digit
		if #token == 1 then
			local c = token:upper()
			if c:match("%a") then
				return Enum.KeyCode[c]
			end
			if c:match("%d") then
				return Enum.KeyCode["One"] -- will be replaced below
			end
		end

		-- Digits mapping
		local digitMap = {
			["0"]="Zero",["1"]="One",["2"]="Two",["3"]="Three",["4"]="Four",
			["5"]="Five",["6"]="Six",["7"]="Seven",["8"]="Eight",["9"]="Nine",
		}
		if digitMap[token] then
			return Enum.KeyCode[digitMap[token]]
		end

		-- Try exact name match (case-insensitive)
		for _, kc in ipairs(Enum.KeyCode:GetEnumItems()) do
			if kc.Name:lower() == token:lower() then
				return kc
			end
		end
		return nil
	end

	local keyCode = other and toKeyCode(other) or nil
	if not keyCode then
		return nil, "Unknown key"
	end

	local display = hasAlt and ("Alt+" .. keyCode.Name) or keyCode.Name
	return {
		altOnly = false,
		requireAlt = hasAlt,
		key = keyCode,
		display = display,
	}
end

-- ====== GUI ROOT ======
local gui = Instance.new("ScreenGui")
gui.Name = "UnifiedMenu"
gui.ResetOnSpawn = false

pcall(function()
	gui.Parent = game:GetService("CoreGui")
end)
if not gui.Parent then
	gui.Parent = PG
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Parent = gui
main.Size = DEFAULT_SIZE
main.Position = UDim2.new(0.5, -DEFAULT_SIZE.X.Offset/2, 0.5, -DEFAULT_SIZE.Y.Offset/2)
main.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(60, 60, 70)
stroke.Thickness = 1
stroke.Parent = main

local top = Instance.new("Frame")
top.Name = "TopBar"
top.Parent = main
top.Size = UDim2.new(1, 0, 0, 38)
top.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
top.BorderSizePixel = 0

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 10)
topCorner.Parent = top

local title = Instance.new("TextLabel")
title.Parent = top
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(12, 0)
title.Size = UDim2.new(1, -120, 1, 0)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(240, 240, 245)
title.Text = "Unified Menu"

local function makeTopButton(txt, x)
	local b = Instance.new("TextButton")
	b.Parent = top
	b.Size = UDim2.fromOffset(30, 26)
	b.Position = UDim2.new(1, x, 0.5, -13)
	b.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
	b.BorderSizePixel = 0
	b.Text = txt
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = Color3.fromRGB(235, 235, 240)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 7)
	c.Parent = b
	return b
end

local btnMin = makeTopButton("—", -70)
local btnClose = makeTopButton("X", -35)
btnClose.BackgroundColor3 = Color3.fromRGB(140, 50, 55)

local body = Instance.new("Frame")
body.Name = "Body"
body.Parent = main
body.Position = UDim2.fromOffset(0, 38)
body.Size = UDim2.new(1, 0, 1, -38)
body.BackgroundTransparency = 1

-- Tabs bar
local tabs = Instance.new("Frame")
tabs.Parent = body
tabs.Size = UDim2.new(1, 0, 0, 36)
tabs.BackgroundTransparency = 1

local tabList = Instance.new("UIListLayout")
tabList.Parent = tabs
tabList.FillDirection = Enum.FillDirection.Horizontal
tabList.Padding = UDim.new(0, 8)
tabList.SortOrder = Enum.SortOrder.LayoutOrder

local content = Instance.new("Frame")
content.Parent = body
content.Position = UDim2.fromOffset(0, 36)
content.Size = UDim2.new(1, 0, 1, -36)
content.BackgroundTransparency = 1

local function makeTabButton(name)
	local b = Instance.new("TextButton")
	b.Parent = tabs
	b.Size = UDim2.fromOffset(120, 32)
	b.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
	b.BorderSizePixel = 0
	b.Text = name
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 13
	b.TextColor3 = Color3.fromRGB(220, 220, 228)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	return b
end

local function makePage()
	local p = Instance.new("Frame")
	p.Parent = content
	p.Size = UDim2.new(1, 0, 1, 0)
	p.BackgroundTransparency = 1
	p.Visible = false
	return p
end

local function makeScroller(parent)
	local s = Instance.new("ScrollingFrame")
	s.Parent = parent
	s.Size = UDim2.new(1, -16, 1, -16)
	s.Position = UDim2.fromOffset(8, 8)
	s.BackgroundTransparency = 1
	s.ScrollBarThickness = 4
	s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	s.CanvasSize = UDim2.new()
	local l = Instance.new("UIListLayout")
	l.Parent = s
	l.Padding = UDim.new(0, 8)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	return s
end

local function makeCard(parent, height)
	local f = Instance.new("Frame")
	f.Parent = parent
	f.Size = UDim2.new(1, 0, 0, height or 56)
	f.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
	f.BorderSizePixel = 0
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = f
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(55, 55, 65)
	s.Thickness = 1
	s.Parent = f
	return f
end

local function makeActionRow(parent, labelText, buttonText, onClick)
	local card = makeCard(parent, 56)

	local lab = Instance.new("TextLabel")
	lab.Parent = card
	lab.BackgroundTransparency = 1
	lab.Position = UDim2.fromOffset(12, 0)
	lab.Size = UDim2.new(1, -120, 1, 0)
	lab.Font = Enum.Font.GothamSemibold
	lab.TextSize = 13
	lab.TextXAlignment = Enum.TextXAlignment.Left
	lab.TextColor3 = Color3.fromRGB(235, 235, 240)
	lab.Text = labelText

	local btn = Instance.new("TextButton")
	btn.Parent = card
	btn.Size = UDim2.fromOffset(92, 32)
	btn.Position = UDim2.new(1, -104, 0.5, -16)
	btn.BackgroundColor3 = Color3.fromRGB(0, 135, 255)
	btn.BorderSizePixel = 0
	btn.Text = buttonText
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = btn

	btn.MouseButton1Click:Connect(function()
		if onClick then onClick(btn) end
	end)

	return card, btn
end

-- Pages
local tabScriptsBtn = makeTabButton("Scripts")
local tabMenuBtn = makeTabButton("Menu")

local pageScripts = makePage()
local pageMenu = makePage()

local scriptsScroll = makeScroller(pageScripts)
local menuScroll = makeScroller(pageMenu)

-- Tabs behavior
local currentPage = nil
local function showPage(p, activeBtn)
	if currentPage then currentPage.Visible = false end
	currentPage = p
	currentPage.Visible = true

	for _, b in ipairs(tabs:GetChildren()) do
		if b:IsA("TextButton") then
			b.BackgroundColor3 = (b == activeBtn) and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(40, 40, 46)
		end
	end
end

tabScriptsBtn.MouseButton1Click:Connect(function() showPage(pageScripts, tabScriptsBtn) end)
tabMenuBtn.MouseButton1Click:Connect(function() showPage(pageMenu, tabMenuBtn) end)
showPage(pageScripts, tabScriptsBtn)

-- ====== RESIZE HANDLE ======
local resize = Instance.new("TextButton")
resize.Parent = main
resize.Size = UDim2.fromOffset(18, 18)
resize.Position = UDim2.new(1, -22, 1, -22)
resize.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
resize.BorderSizePixel = 0
resize.Text = ""
local rc = Instance.new("UICorner")
rc.CornerRadius = UDim.new(0, 6)
rc.Parent = resize

local resizing = false
local startMouse, startSize

local function clamp(n, a, b)
	return math.max(a, math.min(b, n))
end

resize.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		resizing = true
		startMouse = UIS:GetMouseLocation()
		startSize = main.AbsoluteSize
	end
end)

UIS.InputChanged:Connect(function(input)
	if not resizing then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end

	local m = UIS:GetMouseLocation()
	local delta = m - startMouse
	local w = clamp(startSize.X + delta.X, MIN_SIZE.X, MAX_SIZE.X)
	local h = clamp(startSize.Y + delta.Y, MIN_SIZE.Y, MAX_SIZE.Y)
	main.Size = UDim2.fromOffset(w, h)
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		resizing = false
	end
end)

-- ====== MINIMIZE / CLOSE ======
local minimized = false
local lastSize = main.Size
btnMin.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		lastSize = main.Size
		main.Size = UDim2.fromOffset(main.AbsoluteSize.X, 38)
		body.Visible = false
		resize.Visible = false
	else
		main.Size = lastSize
		body.Visible = true
		resize.Visible = true
	end
end)

btnClose.MouseButton1Click:Connect(function()
	gui.Enabled = false
end)

-- ====== MENU SETTINGS TAB ======
local cardKey, _ = makeCard(menuScroll, 92), nil

local keyTitle = Instance.new("TextLabel")
keyTitle.Parent = cardKey
keyTitle.BackgroundTransparency = 1
keyTitle.Position = UDim2.fromOffset(12, 10)
keyTitle.Size = UDim2.new(1, -24, 18)
keyTitle.Font = Enum.Font.GothamBold
keyTitle.TextSize = 13
keyTitle.TextXAlignment = Enum.TextXAlignment.Left
keyTitle.TextColor3 = Color3.fromRGB(235, 235, 240)
keyTitle.Text = "Toggle keybind (hỗ trợ Alt / Alt+Key)"

local keyBox = Instance.new("TextBox")
keyBox.Parent = cardKey
keyBox.Position = UDim2.fromOffset(12, 36)
keyBox.Size = UDim2.new(1, -24, 0, 34)
keyBox.BackgroundColor3 = Color3.fromRGB(25, 25, 28)
keyBox.BorderSizePixel = 0
keyBox.Font = Enum.Font.GothamSemibold
keyBox.TextSize = 13
keyBox.TextColor3 = Color3.fromRGB(240, 240, 245)
keyBox.PlaceholderText = "VD: RightShift  |  Alt  |  Alt+Q"
keyBox.Text = bind.display
local keyBoxCorner = Instance.new("UICorner")
keyBoxCorner.CornerRadius = UDim.new(0, 8)
keyBoxCorner.Parent = keyBox

local keyHint = Instance.new("TextLabel")
keyHint.Parent = cardKey
keyHint.BackgroundTransparency = 1
keyHint.Position = UDim2.fromOffset(12, 72)
keyHint.Size = UDim2.new(1, -24, 16)
keyHint.Font = Enum.Font.Gotham
keyHint.TextSize = 12
keyHint.TextXAlignment = Enum.TextXAlignment.Left
keyHint.TextColor3 = Color3.fromRGB(170, 170, 180)
keyHint.Text = "Hiện tại: " .. bind.display

keyBox.FocusLost:Connect(function(enterPressed)
	local parsed, err = parseKeybind(keyBox.Text)
	if not parsed then
		keyBox.Text = bind.display
		keyHint.Text = "Sai key: " .. (err or "unknown")
		task.delay(1.2, function()
			if keyHint then keyHint.Text = "Hiện tại: " .. bind.display end
		end)
		return
	end
	bind = parsed
	keyBox.Text = bind.display
	keyHint.Text = "Hiện tại: " .. bind.display
end)

-- Toggle menu with keybind
local function isAltDown()
	return UIS:IsKeyDown(Enum.KeyCode.LeftAlt) or UIS:IsKeyDown(Enum.KeyCode.RightAlt)
end

UIS.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

	if bind.altOnly then
		if input.KeyCode == Enum.KeyCode.LeftAlt or input.KeyCode == Enum.KeyCode.RightAlt then
			gui.Enabled = not gui.Enabled
		end
		return
	end

	if bind.key and input.KeyCode == bind.key then
		if bind.requireAlt and not isAltDown() then
			return
		end
		gui.Enabled = not gui.Enabled
	end
end)

-- ====== SCRIPTS TAB: load internal modules ======
-- Put your modules here: ReplicatedStorage/MenuModules/*.lua (ModuleScript)
-- Each module should return a table:
-- { Name="...", Run=function() ... end }
local modulesFolder = RS:FindFirstChild("MenuModules")

local loaded = {}

local function addModuleButton(modName, runner)
	makeActionRow(scriptsScroll, modName, "Run", function(btn)
		if loaded[modName] then
			btn.Text = "Done"
			return
		end
		loaded[modName] = true
		btn.Text = "Running..."
		local ok, err = pcall(function()
			runner()
		end)
		btn.Text = ok and "Done" or "Error"
		if not ok then warn("[Menu Module Error]", modName, err) end
	end)
end

if modulesFolder then
	for _, m in ipairs(modulesFolder:GetChildren()) do
		if m:IsA("ModuleScript") then
			local ok, mod = pcall(require, m)
			if ok and type(mod) == "table" and type(mod.Run) == "function" then
				addModuleButton(mod.Name or m.Name, mod.Run)
			else
				addModuleButton(m.Name .. " (invalid)", function()
					error("Module must return {Name=?, Run=function() end}")
				end)
			end
		end
	end
else
	makeActionRow(scriptsScroll, "Chưa có MenuModules", "How?", function()
		warn("Tạo folder ReplicatedStorage/MenuModules và đặt ModuleScript vào đó.")
	end)
end