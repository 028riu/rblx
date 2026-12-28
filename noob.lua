--========================================================
-- HEAD MAGNET V3
-- LOCAL SCRIPT
--========================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

--========================================================
-- SETTINGS
--========================================================

local PinDistance = 3.5
local SearchRadius = 50

local ToggleKey = Enum.KeyCode.E
local WaitingForKey = false

local RiseHeight = 12
local RiseSpeed = 18

local OrbitRadius = 8
local OrbitSpeed = 2.8
local OrbitHeight = 12

--========================================================
-- STATE
--========================================================

local Enabled = false
local Rising = false
local Orbiting = false

local Character
local Humanoid
local RootPart

local StartPosition
local OrbitAngle = 0

--========================================================
-- CHARACTER
--========================================================

local function UpdateCharacter()

	Character = LocalPlayer.Character

	if not Character then
		Humanoid = nil
		RootPart = nil
		return
	end

	Humanoid =
		Character:FindFirstChildOfClass("Humanoid")

	RootPart =
		Character:FindFirstChild("HumanoidRootPart")
end

UpdateCharacter()

LocalPlayer.CharacterAdded:Connect(function()

	task.wait(0.5)

	UpdateCharacter()

	if Enabled and RootPart then

		StartPosition =
			RootPart.Position

		Rising = true
		Orbiting = false
		OrbitAngle = 0
	end
end)

--========================================================
-- PLAYER CHARACTER CHECK
--========================================================

local function IsPlayerCharacter(Model)

	if not Model then
		return false
	end

	if not Model:IsA("Model") then
		return false
	end

	return Players:GetPlayerFromCharacter(Model) ~= nil
end

--========================================================
-- GET ALL HEADS
--========================================================

local function GetAllHeads()

	local Heads = {}

	if not RootPart then
		return Heads
	end

	local Center =
		RootPart.Position

	for _, Object in ipairs(
		workspace:GetDescendants()
	) do

		-- Tên chính xác
		if Object.Name ~= "Head" then
			continue
		end

		-- Phải là BasePart
		if not Object:IsA("BasePart") then
			continue
		end

		-- Không lấy Head của bản thân
		if Character
			and Object:IsDescendantOf(Character) then

			continue
		end

		-- Tìm Model chứa Head
		local Model =
			Object:FindFirstAncestorOfClass("Model")

		-- Không lấy player
		if Model
			and IsPlayerCharacter(Model) then

			continue
		end

		-- Kiểm tra bán kính
		local Distance =
			(Object.Position - Center).Magnitude

		if Distance <= SearchRadius then

			table.insert(
				Heads,
				Object
			)
		end
	end

	return Heads
end

--========================================================
-- GUI
--========================================================

local ScreenGui =
	Instance.new("ScreenGui")

ScreenGui.Name =
	"HeadMagnetGUI"

ScreenGui.ResetOnSpawn =
	false

ScreenGui.ZIndexBehavior =
	Enum.ZIndexBehavior.Sibling

ScreenGui.Parent =
	LocalPlayer:WaitForChild("PlayerGui")

--========================================================
-- MAIN
--========================================================

local Main =
	Instance.new("Frame")

Main.Size =
	UDim2.fromOffset(
		400,
		380
	)

Main.Position =
	UDim2.new(
		0.5,
		-200,
		0.5,
		-190
	)

Main.BackgroundColor3 =
	Color3.fromRGB(
		14,
		15,
		19
	)

Main.BorderSizePixel =
	0

Main.Parent =
	ScreenGui

local MainCorner =
	Instance.new("UICorner")

MainCorner.CornerRadius =
	UDim.new(
		0,
		16
	)

MainCorner.Parent =
	Main

local MainStroke =
	Instance.new("UIStroke")

MainStroke.Color =
	Color3.fromRGB(
		70,
		70,
		78
	)

MainStroke.Thickness =
	1

MainStroke.Transparency =
	0.2

MainStroke.Parent =
	Main

--========================================================
-- TOP BAR
--========================================================

local TopBar =
	Instance.new("Frame")

TopBar.Size =
	UDim2.new(
		1,
		0,
		0,
		65
	)

TopBar.BackgroundColor3 =
	Color3.fromRGB(
		22,
		23,
		29
	)

TopBar.BorderSizePixel =
	0

TopBar.Parent =
	Main

local TopCorner =
	Instance.new("UICorner")

TopCorner.CornerRadius =
	UDim.new(
		0,
		16
	)

TopCorner.Parent =
	TopBar

local Title =
	Instance.new("TextLabel")

Title.BackgroundTransparency =
	1

Title.Position =
	UDim2.fromOffset(
		18,
		9
	)

Title.Size =
	UDim2.new(
		1,
		-80,
		0,
		25
	)

Title.Font =
	Enum.Font.GothamBold

Title.Text =
	"HEAD MAGNET"

Title.TextColor3 =
	Color3.fromRGB(
		245,
		245,
		248
	)

Title.TextSize =
	18

Title.TextXAlignment =
	Enum.TextXAlignment.Left

Title.Parent =
	TopBar

local Subtitle =
	Instance.new("TextLabel")

Subtitle.BackgroundTransparency =
	1

Subtitle.Position =
	UDim2.fromOffset(
		19,
		35
	)

Subtitle.Size =
	UDim2.new(
		1,
		-80,
		0,
		18
	)

Subtitle.Font =
	Enum.Font.Gotham

Subtitle.Text =
	"ALL HEADS  •  PIN UNDER FEET  •  DODGE"

Subtitle.TextColor3 =
	Color3.fromRGB(
		125,
		128,
		140
	)

Subtitle.TextSize =
	10

Subtitle.TextXAlignment =
	Enum.TextXAlignment.Left

Subtitle.Parent =
	TopBar

--========================================================
-- MINIMIZE
--========================================================

local Minimize =
	Instance.new("TextButton")

Minimize.Size =
	UDim2.fromOffset(
		34,
		34
	)

Minimize.Position =
	UDim2.new(
		1,
		-45,
		0,
		15
	)

Minimize.BackgroundColor3 =
	Color3.fromRGB(
		35,
		36,
		43
	)

Minimize.BorderSizePixel =
	0

Minimize.Font =
	Enum.Font.GothamBold

Minimize.Text =
	"—"

Minimize.TextColor3 =
	Color3.fromRGB(
		220,
		220,
		225
	)

Minimize.TextSize =
	18

Minimize.Parent =
	TopBar

local MinCorner =
	Instance.new("UICorner")

MinCorner.CornerRadius =
	UDim.new(
		1,
		0
	)

MinCorner.Parent =
	Minimize

--========================================================
-- STATUS
--========================================================

local StatusFrame =
	Instance.new("Frame")

StatusFrame.Position =
	UDim2.fromOffset(
		16,
		80
	)

StatusFrame.Size =
	UDim2.new(
		1,
		-32,
		0,
		48
	)

StatusFrame.BackgroundColor3 =
	Color3.fromRGB(
		24,
		25,
		31
	)

StatusFrame.BorderSizePixel =
	0

StatusFrame.Parent =
	Main

local StatusCorner =
	Instance.new("UICorner")

StatusCorner.CornerRadius =
	UDim.new(
		0,
		10
	)

StatusCorner.Parent =
	StatusFrame

local StatusDot =
	Instance.new("Frame")

StatusDot.Size =
	UDim2.fromOffset(
		10,
		10
	)

StatusDot.Position =
	UDim2.fromOffset(
		15,
		19
	)

StatusDot.BackgroundColor3 =
	Color3.fromRGB(
		100,
		100,
		110
	)

StatusDot.BorderSizePixel =
	0

StatusDot.Parent =
	StatusFrame

local DotCorner =
	Instance.new("UICorner")

DotCorner.CornerRadius =
	UDim.new(
		1,
		0
	)

DotCorner.Parent =
	StatusDot

local Status =
	Instance.new("TextLabel")

Status.BackgroundTransparency =
	1

Status.Position =
	UDim2.fromOffset(
		35,
		5
	)

Status.Size =
	UDim2.new(
		1,
		-45,
		0,
		38
	)

Status.Font =
	Enum.Font.GothamMedium

Status.Text =
	"OFF  •  Head: 0"

Status.TextColor3 =
	Color3.fromRGB(
		190,
		192,
		200
	)

Status.TextSize =
	12

Status.TextXAlignment =
	Enum.TextXAlignment.Left

Status.Parent =
	StatusFrame

--========================================================
-- ON / OFF
--========================================================

local Toggle =
	Instance.new("TextButton")

Toggle.Position =
	UDim2.fromOffset(
		16,
		140
	)

Toggle.Size =
	UDim2.new(
		1,
		-32,
		0,
		46
	)

Toggle.BackgroundColor3 =
	Color3.fromRGB(
		38,
		39,
		47
	)

Toggle.BorderSizePixel =
	0

Toggle.Font =
	Enum.Font.GothamBold

Toggle.Text =
	"BẬT CHỨC NĂNG"

Toggle.TextColor3 =
	Color3.fromRGB(
		240,
		240,
		245
	)

Toggle.TextSize =
	13

Toggle.Parent =
	Main

local ToggleCorner =
	Instance.new("UICorner")

ToggleCorner.CornerRadius =
	UDim.new(
		0,
		10
	)

ToggleCorner.Parent =
	Toggle

--========================================================
-- PIN DISTANCE
--========================================================

local PinLabel =
	Instance.new("TextLabel")

PinLabel.BackgroundTransparency =
	1

PinLabel.Position =
	UDim2.fromOffset(
		18,
		200
	)

PinLabel.Size =
	UDim2.new(
		0.48,
		0,
		0,
		20
	)

PinLabel.Font =
	Enum.Font.GothamMedium

PinLabel.Text =
	"Ghim dưới chân"

PinLabel.TextColor3 =
	Color3.fromRGB(
		190,
		192,
		200
	)

PinLabel.TextSize =
	11

PinLabel.TextXAlignment =
	Enum.TextXAlignment.Left

PinLabel.Parent =
	Main

local PinBox =
	Instance.new("TextBox")

PinBox.Position =
	UDim2.new(
		0.5,
		0,
		0,
		194
	)

PinBox.Size =
	UDim2.new(
		0.5,
		-16,
		0,
		34
	)

PinBox.BackgroundColor3 =
	Color3.fromRGB(
		25,
		26,
		32
	)

PinBox.BorderSizePixel =
	0

PinBox.ClearTextOnFocus =
	false

PinBox.Font =
	Enum.Font.GothamMedium

PinBox.Text =
	tostring(PinDistance)

PinBox.TextColor3 =
	Color3.fromRGB(
		245,
		245,
		248
	)

PinBox.TextSize =
	12

PinBox.Parent =
	Main

local PinCorner =
	Instance.new("UICorner")

PinCorner.CornerRadius =
	UDim.new(
		0,
		9
	)

PinCorner.Parent =
	PinBox

--========================================================
-- SEARCH RADIUS
--========================================================

local RadiusLabel =
	Instance.new("TextLabel")

RadiusLabel.BackgroundTransparency =
	1

RadiusLabel.Position =
	UDim2.fromOffset(
		18,
		245
	)

RadiusLabel.Size =
	UDim2.new(
		0.48,
		0,
		0,
		20
	)

RadiusLabel.Font =
	Enum.Font.GothamMedium

RadiusLabel.Text =
	"Bán kính thu Head"

RadiusLabel.TextColor3 =
	Color3.fromRGB(
		190,
		192,
		200
	)

RadiusLabel.TextSize =
	11

RadiusLabel.TextXAlignment =
	Enum.TextXAlignment.Left

RadiusLabel.Parent =
	Main

local RadiusBox =
	Instance.new("TextBox")

RadiusBox.Position =
	UDim2.new(
		0.5,
		0,
		0,
		239
	)

RadiusBox.Size =
	UDim2.new(
		0.5,
		-16,
		0,
		34
	)

RadiusBox.BackgroundColor3 =
	Color3.fromRGB(
		25,
		26,
		32
	)

RadiusBox.BorderSizePixel =
	0

RadiusBox.ClearTextOnFocus =
	false

RadiusBox.Font =
	Enum.Font.GothamMedium

RadiusBox.Text =
	tostring(SearchRadius)

RadiusBox.TextColor3 =
	Color3.fromRGB(
		245,
		245,
		248
	)

RadiusBox.TextSize =
	12

RadiusBox.Parent =
	Main

local RadiusCorner =
	Instance.new("UICorner")

RadiusCorner.CornerRadius =
	UDim.new(
		0,
		9
	)

RadiusCorner.Parent =
	RadiusBox

--========================================================
-- KEY LABEL
--========================================================

local KeyLabel =
	Instance.new("TextLabel")

KeyLabel.BackgroundTransparency =
	1

KeyLabel.Position =
	UDim2.fromOffset(
		18,
		290
	)

KeyLabel.Size =
	UDim2.new(
		0.5,
		-10,
		0,
		20
	)

KeyLabel.Font =
	Enum.Font.GothamMedium

KeyLabel.Text =
	"Phím ON / OFF"

KeyLabel.TextColor3 =
	Color3.fromRGB(
		190,
		192,
		200
	)

KeyLabel.TextSize =
	11

KeyLabel.TextXAlignment =
	Enum.TextXAlignment.Left

KeyLabel.Parent =
	Main

--========================================================
-- KEY BUTTON
--========================================================

local KeyButton =
	Instance.new("TextButton")

KeyButton.Position =
	UDim2.new(
		0.5,
		0,
		0,
		284
	)

KeyButton.Size =
	UDim2.new(
		0.5,
		-16,
		0,
		34
	)

KeyButton.BackgroundColor3 =
	Color3.fromRGB(
		25,
		26,
		32
	)

KeyButton.BorderSizePixel =
	0

KeyButton.Font =
	Enum.Font.GothamMedium

KeyButton.Text =
	"ĐỔI PHÍM  [ E ]"

KeyButton.TextColor3 =
	Color3.fromRGB(
		245,
		245,
		248
	)

KeyButton.TextSize =
	11

KeyButton.Parent =
	Main

local KeyCorner =
	Instance.new("UICorner")

KeyCorner.CornerRadius =
	UDim.new(
		0,
		9
	)

KeyCorner.Parent =
	KeyButton

--========================================================
-- INFO
--========================================================

local Info =
	Instance.new("TextLabel")

Info.BackgroundTransparency =
	1

Info.Position =
	UDim2.fromOffset(
		18,
		328
	)

Info.Size =
	UDim2.new(
		1,
		-36,
		0,
		40
	)

Info.Font =
	Enum.Font.Gotham

Info.Text =
	"Tất cả Head trong vòng đỏ → ghim dưới chân\n"
	.. "ON: bay lên → xoay vòng né"

Info.TextColor3 =
	Color3.fromRGB(
		105,
		108,
		118
	)

Info.TextSize =
	10

Info.TextWrapped =
	true

Info.TextXAlignment =
	Enum.TextXAlignment.Left

Info.Parent =
	Main

--========================================================
-- RED SEARCH RADIUS
--========================================================

local RadiusPart =
	Instance.new("Part")

RadiusPart.Name =
	"HeadSearchRadius"

RadiusPart.Shape =
	Enum.PartType.Cylinder

RadiusPart.Anchored =
	true

RadiusPart.CanCollide =
	false

RadiusPart.CanTouch =
	false

RadiusPart.CanQuery =
	false

RadiusPart.CastShadow =
	false

RadiusPart.Material =
	Enum.Material.ForceField

RadiusPart.Color =
	Color3.fromRGB(
		255,
		35,
		35
	)

RadiusPart.Transparency =
	1

RadiusPart.Size =
	Vector3.new(
		0.05,
		SearchRadius * 2,
		SearchRadius * 2
	)

RadiusPart.Parent =
	workspace

local RadiusSelection =
	Instance.new("SelectionSphere")

RadiusSelection.Name =
	"RedRadius"

RadiusSelection.Adornee =
	RadiusPart

RadiusSelection.Color3 =
	Color3.fromRGB(
		255,
		35,
		35
	)

RadiusSelection.SurfaceTransparency =
	1

RadiusSelection.Transparency =
	1

RadiusSelection.Parent =
	RadiusPart

--========================================================
-- UPDATE RADIUS
--========================================================

local function UpdateRadiusVisual()

	if not RootPart then

		RadiusPart.Transparency = 1
		RadiusSelection.Transparency = 1

		return
	end

	RadiusPart.Size =
		Vector3.new(
			0.05,
			SearchRadius * 2,
			SearchRadius * 2
		)

	RadiusPart.CFrame =
		CFrame.new(
			RootPart.Position
		)
		* CFrame.Angles(
			0,
			0,
			math.rad(90)
		)

	if Enabled then

		RadiusPart.Transparency = 0.94
		RadiusSelection.Transparency = 0

	else

		RadiusPart.Transparency = 1
		RadiusSelection.Transparency = 1
	end
end

--========================================================
-- DRAG
--========================================================

local Dragging = false
local DragStart
local StartPosition

TopBar.InputBegan:Connect(function(Input)

	if Input.UserInputType ==
		Enum.UserInputType.MouseButton1 then

		Dragging = true

		DragStart =
			Input.Position

		StartPosition =
			Main.Position
	end
end)

UserInputService.InputChanged:Connect(function(Input)

	if not Dragging then
		return
	end

	if Input.UserInputType ~=
		Enum.UserInputType.MouseMovement then

		return
	end

	local Delta =
		Input.Position - DragStart

	Main.Position =
		UDim2.new(
			StartPosition.X.Scale,
			StartPosition.X.Offset + Delta.X,

			StartPosition.Y.Scale,
			StartPosition.Y.Offset + Delta.Y
		)
end)

UserInputService.InputEnded:Connect(function(Input)

	if Input.UserInputType ==
		Enum.UserInputType.MouseButton1 then

		Dragging = false
	end
end)

--========================================================
-- PIN DISTANCE
--========================================================

PinBox.FocusLost:Connect(function()

	local Value =
		tonumber(PinBox.Text)

	if not Value then

		PinBox.Text =
			tostring(PinDistance)

		return
	end

	PinDistance =
		math.clamp(
			Value,
			0.1,
			100
		)

	PinBox.Text =
		tostring(PinDistance)
end)

--========================================================
-- SEARCH RADIUS
--========================================================

RadiusBox.FocusLost:Connect(function()

	local Value =
		tonumber(RadiusBox.Text)

	if not Value then

		RadiusBox.Text =
			tostring(SearchRadius)

		return
	end

	SearchRadius =
		math.clamp(
			Value,
			1,
			1000
		)

	RadiusBox.Text =
		tostring(SearchRadius)

	UpdateRadiusVisual()
end)

--========================================================
-- ENABLE
--========================================================

local function Enable()

	UpdateCharacter()

	if not RootPart or not Humanoid then

		Status.Text =
			"Không tìm thấy nhân vật"

		return
	end

	Enabled = true

	StartPosition =
		RootPart.Position

	Rising = true
	Orbiting = false
	OrbitAngle = 0

	Humanoid.AutoRotate = false

	Toggle.Text =
		"TẮT CHỨC NĂNG"

	StatusDot.BackgroundColor3 =
		Color3.fromRGB(
			255,
			55,
			55
		)

	UpdateRadiusVisual()
end

--========================================================
-- DISABLE
--========================================================

local function Disable()

	Enabled = false

	Rising = false
	Orbiting = false

	StartPosition = nil
	OrbitAngle = 0

	if Humanoid then
		Humanoid.AutoRotate = true
	end

	Toggle.Text =
		"BẬT CHỨC NĂNG"

	StatusDot.BackgroundColor3 =
		Color3.fromRGB(
			100,
			100,
			110
		)

	Status.Text =
		"OFF  •  Head: 0"

	UpdateRadiusVisual()
end

--========================================================
-- BUTTON TOGGLE
--========================================================

Toggle.MouseButton1Click:Connect(function()

	if Enabled then
		Disable()
	else
		Enable()
	end
end)

--========================================================
-- CHANGE KEY
--========================================================

KeyButton.MouseButton1Click:Connect(function()

	if WaitingForKey then
		return
	end

	WaitingForKey = true

	KeyButton.Text =
		"NHẤN PHÍM MỚI..."

	Status.Text =
		"Đang chờ phím ON / OFF..."

end)

UserInputService.InputBegan:Connect(function(Input, GameProcessed)

	if GameProcessed then
		return
	end

	--====================================================
	-- ĐỔI PHÍM
	--====================================================

	if WaitingForKey then

		if Input.UserInputType ==
			Enum.UserInputType.Keyboard then

			local NewKey =
				Input.KeyCode

			if NewKey ~= Enum.KeyCode.Unknown then

				ToggleKey =
					NewKey

				WaitingForKey =
					false

				KeyButton.Text =
					"ĐỔI PHÍM  [ "
					.. ToggleKey.Name
					.. " ]"

				if Enabled then

					Status.Text =
						"ON  •  Phím: "
						.. ToggleKey.Name

				else

					Status.Text =
						"OFF  •  Phím: "
						.. ToggleKey.Name
				end
			end
		end

		return
	end

	--====================================================
	-- ON / OFF HOTKEY
	--====================================================

	if Input.UserInputType ==
		Enum.UserInputType.Keyboard
		and Input.KeyCode ==
		ToggleKey then

		if Enabled then
			Disable()
		else
			Enable()
		end
	end
end)

--========================================================
-- MINIMIZE
--========================================================

local OpenButton =
	Instance.new("TextButton")

OpenButton.Size =
	UDim2.fromOffset(
		64,
		64
	)

OpenButton.Position =
	UDim2.new(
		0,
		20,
		0.5,
		-32
	)

OpenButton.BackgroundColor3 =
	Color3.fromRGB(
		18,
		19,
		24
	)

OpenButton.BorderSizePixel =
	0

OpenButton.Font =
	Enum.Font.GothamBold

OpenButton.Text =
	"HEAD"

OpenButton.TextColor3 =
	Color3.fromRGB(
		255,
		55,
		55
	)

OpenButton.TextSize =
	11

OpenButton.Visible =
	false

OpenButton.Parent =
	ScreenGui

local OpenCorner =
	Instance.new("UICorner")

OpenCorner.CornerRadius =
	UDim.new(
		1,
		0
	)

OpenCorner.Parent =
	OpenButton

local OpenStroke =
	Instance.new("UIStroke")

OpenStroke.Color =
	Color3.fromRGB(
		255,
		50,
		50
	)

OpenStroke.Thickness =
	1.5

OpenStroke.Parent =
	OpenButton

Minimize.MouseButton1Click:Connect(function()

	Main.Visible = false
	OpenButton.Visible = true

end)

OpenButton.MouseButton1Click:Connect(function()

	Main.Visible = true
	OpenButton.Visible = false

end)

--========================================================
-- MAIN LOOP
--========================================================

RunService.RenderStepped:Connect(function(dt)

	if not Enabled then

		UpdateRadiusVisual()

		return
	end

	UpdateCharacter()

	if not RootPart
		or not Humanoid then

		return
	end

	if Humanoid.Health <= 0 then
		return
	end

	UpdateRadiusVisual()

	--====================================================
	-- LẤY TOÀN BỘ HEAD
	--====================================================

	local Heads =
		GetAllHeads()

	--====================================================
	-- GHIM TOÀN BỘ HEAD DƯỚI CHÂN
	--====================================================

	for _, Head in ipairs(Heads) do

		if Head
			and Head.Parent then

			-- Vị trí ngay dưới nhân vật
			local UnderFeet =
				RootPart.Position
				- Vector3.new(
					0,
					PinDistance,
					0
				)

			Head.AssemblyLinearVelocity =
				Vector3.zero

			Head.AssemblyAngularVelocity =
				Vector3.zero

			Head.CFrame =
				CFrame.new(
					UnderFeet
				)
		end
	end

	--====================================================
	-- STATUS
	--====================================================

	if Rising then

		Status.Text =
			"ON  •  BAY LÊN  •  HEAD: "
			.. tostring(#Heads)

	elseif Orbiting then

		Status.Text =
			"ON  •  XOAY NÉ  •  HEAD: "
			.. tostring(#Heads)

	else

		Status.Text =
			"ON  •  HEAD: "
			.. tostring(#Heads)
	end

	--====================================================
	-- RISE
	--====================================================

	if Rising then

		local TargetY =
			StartPosition.Y
			+ RiseHeight

		local Current =
			RootPart.Position

		local NewY =
			math.min(
				Current.Y
				+ RiseSpeed * dt,
				TargetY
			)

		RootPart.AssemblyLinearVelocity =
			Vector3.zero

		RootPart.AssemblyAngularVelocity =
			Vector3.zero

		RootPart.CFrame =
			CFrame.new(
				StartPosition.X,
				NewY,
				StartPosition.Z
			)

		if NewY >= TargetY then

			Rising = false
			Orbiting = true
			OrbitAngle = 0
		end

		return
	end

	--====================================================
	-- ORBIT DODGE
	--====================================================

	if Orbiting then

		OrbitAngle =
			OrbitAngle
			+ OrbitSpeed * dt

		local X =
			math.cos(
				OrbitAngle
			)
			* OrbitRadius

		local Z =
			math.sin(
				OrbitAngle
			)
			* OrbitRadius

		local Position =
			StartPosition
			+ Vector3.new(
				X,
				OrbitHeight,
				Z
			)

		local NextAngle =
			OrbitAngle + 0.05

		local NextPosition =
			StartPosition
			+ Vector3.new(
				math.cos(NextAngle)
				* OrbitRadius,

				OrbitHeight,

				math.sin(NextAngle)
				* OrbitRadius
			)

		RootPart.AssemblyLinearVelocity =
			Vector3.zero

		RootPart.AssemblyAngularVelocity =
			Vector3.zero

		RootPart.CFrame =
			CFrame.lookAt(
				Position,
				NextPosition
			)
	end
end)

--========================================================
-- START
--========================================================

Status.Text =
	"OFF  •  Phím: E  •  Head: 0"

KeyButton.Text =
	"ĐỔI PHÍM  [ E ]"