local Players = game:GetService("Players")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoKeyMultiGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 200)
frame.Position = UDim2.new(0.5, -125, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(35,35,35)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

Instance.new("UICorner",frame)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,30)
title.BackgroundTransparency = 1
title.Text = "Auto Key + Click"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = frame

-- textbox key
local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(0,200,0,35)
keyBox.Position = UDim2.new(0.5,-100,0,40)
keyBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
keyBox.TextColor3 = Color3.new(1,1,1)
keyBox.PlaceholderText = "Nhập phím (vd: w)"
keyBox.Text = ""
keyBox.Parent = frame
Instance.new("UICorner",keyBox)

-- nút thêm key
local addKey = Instance.new("TextButton")
addKey.Size = UDim2.new(0,200,0,30)
addKey.Position = UDim2.new(0.5,-100,0,80)
addKey.BackgroundColor3 = Color3.fromRGB(0,120,200)
addKey.Text = "Thêm phím"
addKey.TextColor3 = Color3.new(1,1,1)
addKey.Font = Enum.Font.GothamBold
addKey.TextSize = 14
addKey.Parent = frame
Instance.new("UICorner",addKey)

-- toggle click
local clickBtn = Instance.new("TextButton")
clickBtn.Size = UDim2.new(0,200,0,30)
clickBtn.Position = UDim2.new(0.5,-100,0,115)
clickBtn.BackgroundColor3 = Color3.fromRGB(200,120,0)
clickBtn.Text = "Auto Click: OFF"
clickBtn.TextColor3 = Color3.new(1,1,1)
clickBtn.Font = Enum.Font.GothamBold
clickBtn.TextSize = 14
clickBtn.Parent = frame
Instance.new("UICorner",clickBtn)

-- start
local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(0,200,0,35)
startBtn.Position = UDim2.new(0.5,-100,0,150)
startBtn.BackgroundColor3 = Color3.fromRGB(0,170,0)
startBtn.Text = "Bắt đầu"
startBtn.TextColor3 = Color3.new(1,1,1)
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 16
startBtn.Parent = frame
Instance.new("UICorner",startBtn)

-- logic
local keys = {}
local autoClick = false
local running = false
local thread

local function getKeyCode(str)
	if str:lower()=="space" then
		return Enum.KeyCode.Space
	end
	
	local success,key = pcall(function()
		return Enum.KeyCode[string.upper(str)]
	end)
	
	if success then
		return key
	end
end

-- thêm key
addKey.MouseButton1Click:Connect(function()

	local key = getKeyCode(keyBox.Text)

	if key then
		table.insert(keys,key)
		keyBox.Text = "Đã thêm "..keyBox.Text
		task.wait(1)
		keyBox.Text = ""
	else
		keyBox.Text = "Key lỗi!"
		task.wait(1)
		keyBox.Text = ""
	end
	
end)

-- bật tắt autoclick
clickBtn.MouseButton1Click:Connect(function()

	autoClick = not autoClick
	
	if autoClick then
		clickBtn.Text = "Auto Click: ON"
		clickBtn.BackgroundColor3 = Color3.fromRGB(0,170,0)
	else
		clickBtn.Text = "Auto Click: OFF"
		clickBtn.BackgroundColor3 = Color3.fromRGB(200,120,0)
	end
	
end)

-- start
startBtn.MouseButton1Click:Connect(function()

	if running then
		
		running=false
		
		if thread then
			task.cancel(thread)
		end
		
		startBtn.Text="Bắt đầu"
		startBtn.BackgroundColor3=Color3.fromRGB(0,170,0)
		
	else
		
		running=true
		
		startBtn.Text="Dừng"
		startBtn.BackgroundColor3=Color3.fromRGB(170,0,0)
		
		thread=task.spawn(function()
			
			while running do
				
				-- loop keys
				for _,key in pairs(keys) do
					
					VirtualInputManager:SendKeyEvent(true,key,false,game)
					task.wait(0.03)
					VirtualInputManager:SendKeyEvent(false,key,false,game)
					
				end
				
				-- auto click
				if autoClick then
					
					VirtualInputManager:SendMouseButtonEvent(
						0,0,0,true,game,0
					)
					
					task.wait(0.02)
					
					VirtualInputManager:SendMouseButtonEvent(
						0,0,0,false,game,0
					)
					
				end
				
				task.wait(0.05)
				
			end
			
		end)
		
	end
	
end)