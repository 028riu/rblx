--// POSITION LOGGER GUI (JJSPLOIT SAFE)

local player = game.Players.LocalPlayer

-- GUI
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "PosLogger"

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 350, 0, 400)
Main.Position = UDim2.new(0.5, -175, 0.5, -200)
Main.BackgroundColor3 = Color3.fromRGB(25,25,25)

-- TITLE
local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1,0,0,40)
Title.Text = "Position Logger"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundColor3 = Color3.fromRGB(35,35,35)

-- DRAG
local dragging, dragStart, startPos
Title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = Main.Position
		
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
	if dragging then
		local delta = input.Position - dragStart
		Main.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- BUTTON EXTRACT
local ExtractBtn = Instance.new("TextButton", Main)
ExtractBtn.Size = UDim2.new(1, -20, 0, 40)
ExtractBtn.Position = UDim2.new(0,10,0,50)
ExtractBtn.Text = "📍 Extract Position"
ExtractBtn.BackgroundColor3 = Color3.fromRGB(50,50,50)
ExtractBtn.TextColor3 = Color3.new(1,1,1)

-- SCROLL FRAME
local Scroll = Instance.new("ScrollingFrame", Main)
Scroll.Size = UDim2.new(1, -20, 1, -110)
Scroll.Position = UDim2.new(0,10,0,100)
Scroll.CanvasSize = UDim2.new(0,0,0,0)
Scroll.BackgroundColor3 = Color3.fromRGB(20,20,20)

local UIList = Instance.new("UIListLayout", Scroll)
UIList.Padding = UDim.new(0,5)

-- GET POSITION
local function getPos()
	local char = player.Character or player.CharacterAdded:Wait()
	return char:WaitForChild("HumanoidRootPart").Position
end

-- ADD ENTRY
local function addEntry(pos)
	local Frame = Instance.new("Frame", Scroll)
	Frame.Size = UDim2.new(1, -5, 0, 50)
	Frame.BackgroundColor3 = Color3.fromRGB(40,40,40)

	local Text = Instance.new("TextLabel", Frame)
	Text.Size = UDim2.new(0.7,0,1,0)
	Text.BackgroundTransparency = 1
	Text.TextColor3 = Color3.new(1,1,1)
	Text.TextXAlignment = Enum.TextXAlignment.Left
	
	local formatted = string.format("%.2f, %.2f, %.2f", pos.X, pos.Y, pos.Z)
	Text.Text = formatted

	local CopyBtn = Instance.new("TextButton", Frame)
	CopyBtn.Size = UDim2.new(0.3, -5, 1, -10)
	CopyBtn.Position = UDim2.new(0.7,5,0,5)
	CopyBtn.Text = "Copy"
	CopyBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
	CopyBtn.TextColor3 = Color3.new(1,1,1)

	CopyBtn.MouseButton1Click:Connect(function()
		print("Copied:", formatted)
		if setclipboard then
			setclipboard(formatted)
		end
	end)

	-- update scroll size
	task.wait()
	Scroll.CanvasSize = UDim2.new(0,0,0,UIList.AbsoluteContentSize.Y + 10)
end

-- CLICK EXTRACT
ExtractBtn.MouseButton1Click:Connect(function()
	local pos = getPos()
	addEntry(pos)
end)

print("Position Logger GUI Loaded!")