
--==================================================
-- PUMPKIN ESP CONTROL PANEL
-- Roblox Studio | LocalScript
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- CONFIGURATION
--==================================================

local Config = {
    Enabled = true,
    Tracer = true,
    Highlight = true,
    ShowName = true,

    Range = 200,
    FlightSpeed = 500,
    FlightHeight = 10,

    TargetName = "pumpkin",
    Hotkey = Enum.KeyCode.G,
}

local tracked = {}
local isFlying = false
local flightToken = 0

local character
local humanoid
local root

local espFolder
local connections = {}

--==================================================
-- CHARACTER
--==================================================

local function updateCharacter(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    root = char:WaitForChild("HumanoidRootPart")
end

if Player.Character then
    task.spawn(updateCharacter, Player.Character)
end

Player.CharacterAdded:Connect(updateCharacter)

--==================================================
-- GUI CREATION
--==================================================

local oldGui = PlayerGui:FindFirstChild("PumpkinControl")
if oldGui then
    oldGui:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "PumpkinControl"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 100
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(310, 490)
Main.Position = UDim2.new(0, 30, 0.5, -245)
Main.BackgroundColor3 = Color3.fromRGB(20, 25, 29)
Main.BorderSizePixel = 0
Main.Parent = GUI

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = Main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(65, 155, 95)
mainStroke.Thickness = 1.5
mainStroke.Parent = Main

-- Header

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Color3.fromRGB(30, 65, 43)
Header.BorderSizePixel = 0
Header.Parent = Main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 12)
headerCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -55, 1, 0)
Title.Position = UDim2.fromOffset(15, 0)
Title.BackgroundTransparency = 1
Title.Text = "PUMPKIN CONTROL"
Title.TextColor3 = Color3.fromRGB(160, 255, 180)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(35, 35)
Minimize.Position = UDim2.new(1, -43, 0, 10)
Minimize.Text = "-"
Minimize.TextSize = 23
Minimize.Font = Enum.Font.GothamBold
Minimize.TextColor3 = Color3.new(1, 1, 1)
Minimize.BackgroundColor3 = Color3.fromRGB(45, 90, 60)
Minimize.Parent = Header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 7)
minCorner.Parent = Minimize

-- Drag GUI

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Content container

local Content = Instance.new("ScrollingFrame")
Content.Position = UDim2.fromOffset(0, 65)
Content.Size = UDim2.new(1, 0, 1, -70)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = Color3.fromRGB(80, 180, 110)
Content.CanvasSize = UDim2.fromOffset(0, 650)
Content.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Layout.Parent = Content

local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 8)
Padding.PaddingBottom = UDim.new(0, 12)
Padding.Parent = Content

--==================================================
-- GUI HELPERS
--==================================================

local function createSection(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -24, 0, 25)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(125, 220, 150)
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = Content

    return label
end

local function createButton(text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 38)
    button.BackgroundColor3 = Color3.fromRGB(39, 48, 44)
    button.TextColor3 = Color3.fromRGB(235, 245, 235)
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.Text = text
    button.AutoButtonColor = true
    button.Parent = Content

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    button.MouseButton1Click:Connect(callback)

    return button
end

local function createInput(labelText, defaultValue, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -24, 0, 55)
    container.BackgroundTransparency = 1
    container.Parent = Content

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(190, 205, 195)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 30)
    box.Position = UDim2.fromOffset(0, 23)
    box.BackgroundColor3 = Color3.fromRGB(36, 44, 40)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.PlaceholderColor3 = Color3.fromRGB(130, 140, 130)
    box.Text = tostring(defaultValue)
    box.TextSize = 13
    box.Font = Enum.Font.Gotham
    box.ClearTextOnFocus = false
    box.Parent = container

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = box

    box.FocusLost:Connect(function(enterPressed)
        local result = callback(box.Text)

        if result ~= nil then
            box.Text = tostring(result)
        end
    end)

    return box
end

local function updateButton(button, name, enabled)
    button.Text = name .. ": " .. (enabled and "ON" or "OFF")
    button.BackgroundColor3 = enabled
        and Color3.fromRGB(34, 105, 65)
        or Color3.fromRGB(100, 48, 48)
end

--==================================================
-- ESP OBJECT DETECTION
--==================================================

local function findPart(object)
    if object:IsA("BasePart") then
        return object
    end

    if object:IsA("Model") then
        return object.PrimaryPart
            or object:FindFirstChildWhichIsA("BasePart", true)
    end

    return nil
end

local function isPumpkin(object)
    if not (object:IsA("Model") or object:IsA("BasePart")) then
        return false
    end

    return string.find(
        string.lower(object.Name),
        Config.TargetName,
        1,
        true
    ) ~= nil
end

local function destroyESP(object)
    local data = tracked[object]
    if not data then return end

    if data.highlight then
        data.highlight:Destroy()
    end

    if data.billboard then
        data.billboard:Destroy()
    end

    if data.line then
        data.line:Destroy()
    end

    tracked[object] = nil
end

local function createESP(object)
    if tracked[object] or not isPumpkin(object) then
        return
    end

    local part = findPart(object)
    if not part then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "PumpkinHighlight"
    highlight.Adornee = object
    highlight.FillColor = Color3.fromRGB(255, 145, 20)
    highlight.OutlineColor = Color3.fromRGB(255, 220, 80)
    highlight.FillTransparency = 0.7
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Enabled = Config.Enabled and Config.Highlight
    highlight.Parent = GUI

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "PumpkinLabel"
    billboard.Adornee = part
    billboard.Size = UDim2.fromOffset(190, 45)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = false
    billboard.Parent = GUI

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.TextColor3 = Color3.fromRGB(255, 190, 60)
    text.TextStrokeTransparency = 0
    text.Font = Enum.Font.GothamBold
    text.TextSize = 14
    text.Parent = billboard

    -- Screen-space tracer line
    local line = Instance.new("Frame")
    line.Name = "PumpkinTracer"
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BorderSizePixel = 0
    line.BackgroundColor3 = Color3.fromRGB(255, 160, 30)
    line.Visible = false
    line.Parent = GUI

    tracked[object] = {
        part = part,
        highlight = highlight,
        billboard = billboard,
        label = text,
        line = line,
    }
end

--==================================================
-- SCAN WORKSPACE
--==================================================

local function scanWorkspace()
    for _, object in ipairs(Workspace:GetDescendants()) do
        createESP(object)
    end
end

scanWorkspace()

connections.added = Workspace.DescendantAdded:Connect(function(object)
    createESP(object)
end)

connections.removed = Workspace.DescendantRemoving:Connect(function(object)
    destroyESP(object)
end)

--==================================================
-- FLIGHT SYSTEM
--==================================================

local function getNearestPumpkin()
    if not root then return nil end

    local nearest = nil
    local nearestDistance = math.huge

    for object, data in pairs(tracked) do
        if object:IsDescendantOf(Workspace)
            and data.part
            and data.part:IsDescendantOf(Workspace) then

            local distance = (data.part.Position - root.Position).Magnitude

            if distance < nearestDistance then
                nearestDistance = distance
                nearest = data.part
            end
        end
    end

    return nearest, nearestDistance
end

local function stopFlight()
    if not isFlying then return end

    flightToken += 1
    isFlying = false
end

local function startFlight()
    if isFlying then
        stopFlight()
        return
    end

    if not character or not humanoid or not root then
        return
    end

    local target, distance = getNearestPumpkin()

    if not target then
        Status.Text = "No Pumpkin found!"
        return
    end

    isFlying = true
    flightToken += 1

    local myToken = flightToken

    Status.Text = "Flying to nearest Pumpkin..."

    local oldAutoRotate = humanoid.AutoRotate
    humanoid.AutoRotate = false

    -- Save original collision properties
    local originalCollision = {}

    local function setNoclip(enabled)
        if not character then return end

        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                if enabled then
                    if originalCollision[part] == nil then
                        originalCollision[part] = part.CanCollide
                    end
                    part.CanCollide = false
                elseif originalCollision[part] ~= nil then
                    part.CanCollide = originalCollision[part]
                end
            end
        end
    end

    setNoclip(true)

    local targetPosition =
        target.Position + Vector3.new(0, Config.FlightHeight, 0)

    local completed = false

    while isFlying
        and flightToken == myToken
        and character
        and character.Parent
        and root
        and root.Parent
        and target
        and target:IsDescendantOf(Workspace) do

        local currentPosition = root.Position
        local direction = targetPosition - currentPosition
        local remaining = direction.Magnitude

        if remaining <= 2 then
            completed = true
            break
        end

        local step = math.min(
            Config.FlightSpeed * RunService.Heartbeat:Wait(),
            remaining
        )

        local nextPosition =
            currentPosition + direction.Unit * step

        local rotation = root.CFrame - root.Position
        root.CFrame = CFrame.new(nextPosition) * rotation
        root.AssemblyLinearVelocity = Vector3.zero
    end

    -- Restore collision
    setNoclip(false)

    if humanoid and humanoid.Parent then
        humanoid.AutoRotate = oldAutoRotate
    end

    if myToken == flightToken then
        isFlying = false

        if completed then
            Status.Text = "Arrived above Pumpkin!"
        else
            Status.Text = "Flight stopped."
        end
    end
end

--==================================================
-- MENU
--==================================================

createSection("ESP SETTINGS")

local espButton = createButton("", function()
    Config.Enabled = not Config.Enabled
    updateButton(espButton, "ESP", Config.Enabled)
end)

updateButton(espButton, "ESP", Config.Enabled)

local tracerButton = createButton("", function()
    Config.Tracer = not Config.Tracer
    updateButton(tracerButton, "TRACER", Config.Tracer)
end)

updateButton(tracerButton, "TRACER", Config.Tracer)

local highlightButton = createButton("", function()
    Config.Highlight = not Config.Highlight
    updateButton(highlightButton, "HIGHLIGHT", Config.Highlight)
end)

updateButton(highlightButton, "HIGHLIGHT", Config.Highlight)

local nameButton = createButton("", function()
    Config.ShowName = not Config.ShowName
    updateButton(nameButton, "NAME", Config.ShowName)
end)

updateButton(nameButton, "NAME", Config.ShowName)

createInput("ESP RANGE (STUDS)", Config.Range, function(value)
    local number = tonumber(value)
    if number and number > 0 then
        Config.Range = math.clamp(number, 1, 100000)
    end
    return Config.Range
end)

createSection("FLIGHT SETTINGS")

createInput("FLIGHT SPEED", Config.FlightSpeed, function(value)
    local number = tonumber(value)
    if number and number > 0 then
        Config.FlightSpeed = math.clamp(number, 1, 2000)
    end
    return Config.FlightSpeed
end)

createInput("FLIGHT HEIGHT", Config.FlightHeight, function(value)
    local number = tonumber(value)
    if number and number >= 0 then
        Config.FlightHeight = math.clamp(number, 0, 1000)
    end
    return Config.FlightHeight
end)

createInput("FLIGHT HOTKEY", Config.Hotkey.Name, function(value)
    local key = Enum.KeyCode[value]

    if key and key ~= Enum.KeyCode.Unknown then
        Config.Hotkey = key
    end

    return Config.Hotkey.Name
end)

local flyButton = createButton("FLY TO NEAREST PUMPKIN", function()
    if isFlying then
        stopFlight()
    else
        task.spawn(startFlight)
    end
end)

flyButton.BackgroundColor3 = Color3.fromRGB(30, 125, 70)

createSection("STATUS")

Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -24, 0, 40)
Status.BackgroundColor3 = Color3.fromRGB(34, 42, 37)
Status.Text = "ESP Ready"
Status.TextColor3 = Color3.fromRGB(150, 230, 165)
Status.Font = Enum.Font.Gotham
Status.TextSize = 12
Status.Parent = Content

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 7)
statusCorner.Parent = Status

-- Minimize menu

local minimized = false

Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    Content.Visible = not minimized
    Main.Size = minimized
        and UDim2.fromOffset(310, 55)
        or UDim2.fromOffset(310, 490)

    Minimize.Text = minimized and "+" or "-"
end)

--==================================================
-- HOTKEY
--==================================================

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if UserInputService:GetFocusedTextBox() then
        return
    end

    if input.KeyCode == Config.Hotkey then
        if isFlying then
            stopFlight()
        else
            task.spawn(startFlight)
        end
    end
end)

--==================================================
-- ESP UPDATE LOOP
--==================================================

local Camera = Workspace.CurrentCamera

connections.render = RunService.RenderStepped:Connect(function()
    Camera = Workspace.CurrentCamera

    local currentCharacter = Player.Character
    local currentRoot = currentCharacter
        and currentCharacter:FindFirstChild("HumanoidRootPart")

    local viewport = Camera.ViewportSize

    for object, data in pairs(tracked) do
        local valid = object:IsDescendantOf(Workspace)
            and data.part
            and data.part:IsDescendantOf(Workspace)

        local inRange = false
        local distance = math.huge

        if valid and currentRoot then
            distance = (data.part.Position - currentRoot.Position).Magnitude
            inRange = distance <= Config.Range
        end

        local visible = Config.Enabled and valid and inRange

        data.highlight.Enabled =
            visible and Config.Highlight

        data.billboard.Enabled =
            visible and Config.ShowName

        if visible then
            data.label.Text = string.format(
                "%s | %.0f studs",
                object.Name,
                distance
            )
        end

        local line = data.line

        if visible and Config.Tracer then
            local pos, onScreen =
                Camera:WorldToViewportPoint(data.part.Position)

            local screenPoint = Vector2.new(pos.X, pos.Y)
            local center = Vector2.new(
                viewport.X / 2,
                viewport.Y
            )

            local delta = screenPoint - center
            local length = delta.Magnitude

            line.Size = UDim2.fromOffset(length, 2)
            line.Position = UDim2.fromOffset(
                (screenPoint.X + center.X) / 2,
                (screenPoint.Y + center.Y) / 2
            )

            line.Rotation = math.deg(
                math.atan2(delta.Y, delta.X)
            )

            line.Visible = onScreen and pos.Z > 0
        else
            line.Visible = false
        end
    end

    flyButton.Text = isFlying
        and "STOP FLIGHT"
        or "FLY TO NEAREST PUMPKIN"

    flyButton.BackgroundColor3 = isFlying
        and Color3.fromRGB(150, 55, 45)
        or Color3.fromRGB(30, 125, 70)
end)

--==================================================
-- CLEANUP
--==================================================

GUI.Destroying:Connect(function()
    stopFlight()

    for object in pairs(tracked) do
        destroyESP(object)
    end

    for _, connection in pairs(connections) do
        connection:Disconnect()
    end
end)

print("================================")
print(" PUMPKIN ESP CONTROL PANEL")
print(" Loaded successfully!")
print(" Hotkey:", Config.Hotkey.Name)
print(" Range:", Config.Range)
print(" Flight Speed:", Config.FlightSpeed)
print("================================")
