local player = game.Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- ==========================================
-- 1. KHỞI TẠO GIAO DIỆN (GUI)
-- ==========================================
local coreGui = nil
local success, err = pcall(function() coreGui = game:GetService("CoreGui") end)
if not success then coreGui = player:WaitForChild("PlayerGui") end

-- Xóa GUI cũ nếu đã chạy trước đó để tránh trùng lặp
if coreGui:FindFirstChild("SimpleFlyGui") then
    coreGui.SimpleFlyGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SimpleFlyGui"
screenGui.ResetOnSpawn = false 
screenGui.Parent = coreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 180, 0, 165) -- Mở rộng Frame để chứa mục nhập tọa độ
frame.Position = UDim2.new(0.5, -90, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Selectable = true
frame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = frame

local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Color3.fromRGB(100, 100, 100)
uiStroke.Thickness = 2
uiStroke.Parent = frame

-- Nút Bật/Tắt Fly
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, 0, 0, 45)
toggleBtn.Position = UDim2.new(0, 0, 0, 0)
toggleBtn.Text = "FLY: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 16
toggleBtn.BackgroundTransparency = 1
toggleBtn.Parent = frame

-- Đường kẻ phân cách 1
local divider1 = Instance.new("Frame")
divider1.Size = UDim2.new(0.9, 0, 0, 1)
divider1.Position = UDim2.new(0.05, 0, 0, 45)
divider1.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
divider1.BorderSizePixel = 0
divider1.Parent = frame

-- Khung chỉnh tốc độ
local speedFrame = Instance.new("Frame")
speedFrame.Size = UDim2.new(1, 0, 0, 40)
speedFrame.Position = UDim2.new(0, 0, 0, 46)
speedFrame.BackgroundTransparency = 1
speedFrame.Parent = frame

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0.3, 0, 1, 0)
minusBtn.Position = UDim2.new(0, 0, 0, 0)
minusBtn.Text = "-"
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 20
minusBtn.BackgroundTransparency = 1
minusBtn.Parent = speedFrame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.4, 0, 1, 0)
speedLabel.Position = UDim2.new(0.3, 0, 0, 0)
speedLabel.Text = "100"
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 16
speedLabel.BackgroundTransparency = 1
speedLabel.Parent = speedFrame

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0.3, 0, 1, 0)
plusBtn.Position = UDim2.new(0.7, 0, 0, 0)
plusBtn.Text = "+"
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 20
plusBtn.BackgroundTransparency = 1
plusBtn.Parent = speedFrame

-- Đường kẻ phân cách 2
local divider2 = Instance.new("Frame")
divider2.Size = UDim2.new(0.9, 0, 0, 1)
divider2.Position = UDim2.new(0.05, 0, 0, 86)
divider2.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
divider2.BorderSizePixel = 0
divider2.Parent = frame

-- Khung nhập tọa độ
local coordFrame = Instance.new("Frame")
coordFrame.Size = UDim2.new(1, 0, 0, 30)
coordFrame.Position = UDim2.new(0, 0, 0, 92)
coordFrame.BackgroundTransparency = 1
coordFrame.Parent = frame

local function createTextBox(name, pos, placeholder)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.3, -5, 1, 0)
    box.Position = pos
    box.Text = ""
    box.PlaceholderText = placeholder
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.Parent = coordFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = box
    return box
end

local xBox = createTextBox("X", UDim2.new(0.05, 0, 0, 0), "X")
local yBox = createTextBox("Y", UDim2.new(0.35, 2.5, 0, 0), "Y")
local zBox = createTextBox("Z", UDim2.new(0.65, 5, 0, 0), "Z")

-- Nút Bay Đến Tọa Độ
local tpBtn = Instance.new("TextButton")
tpBtn.Size = UDim2.new(0.9, 0, 0, 25)
tpBtn.Position = UDim2.new(0.05, 0, 0, 130)
tpBtn.Text = "BAY ĐẾN TỌA ĐỘ"
tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tpBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 255)
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 12
tpBtn.Parent = frame

local tpCorner = Instance.new("UICorner")
tpCorner.CornerRadius = UDim.new(0, 4)
tpCorner.Parent = tpBtn

-- ==========================================
-- 2. KÉO THẢ UI MƯỢT MÀ (PC & MOBILE)
-- ==========================================
local dragging, dragInput, dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        TweenService:Create(frame, TweenInfo.new(0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        }):Play()
    end
end)

-- ==========================================
-- 3. LOGIC BAY & DI CHUYỂN
-- ==========================================
local isFlying = false
local flySpeed = 100 -- Tốc độ bay mặc định
local bodyVel, bodyGyro, flyConnection, noclipConnection
local tpTween, tweenNoclip -- Biến cho hệ thống bay tự động

local function updateSpeedDisplay()
    speedLabel.Text = tostring(flySpeed)
end

minusBtn.MouseButton1Click:Connect(function()
    flySpeed = math.clamp(flySpeed - 20, 20, 500)
    updateSpeedDisplay()
end)

plusBtn.MouseButton1Click:Connect(function()
    flySpeed = math.clamp(flySpeed + 20, 20, 500)
    updateSpeedDisplay()
end)

local function stopAutoFly()
    if tpTween then tpTween:Cancel() tpTween = nil end
    if tweenNoclip then tweenNoclip:Disconnect() tweenNoclip = nil end
    tpBtn.Text = "BAY ĐẾN TỌA ĐỘ"
    tpBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 255)
end

local function stopFly()
    isFlying = false
    toggleBtn.Text = "FLY: OFF"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
    uiStroke.Color = Color3.fromRGB(100, 100, 100)

    if bodyVel then bodyVel:Destroy() bodyVel = nil end
    if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
    if flyConnection then flyConnection:Disconnect() flyConnection = nil end
    if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end

    local char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.PlatformStand = false
    end
end

local function startFly()
    stopAutoFly() -- Hủy bay tự động nếu đang bật fly tay
    
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChild("Humanoid") then return end

    isFlying = true
    toggleBtn.Text = "FLY: ON"
    toggleBtn.TextColor3 = Color3.fromRGB(70, 255, 70)
    uiStroke.Color = Color3.fromRGB(70, 255, 70)

    local hrp = char.HumanoidRootPart
    local humanoid = char.Humanoid

    bodyVel = Instance.new("BodyVelocity")
    bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bodyVel.Velocity = Vector3.new(0, 0, 0)
    bodyVel.Parent = hrp

    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bodyGyro.P = 10000
    bodyGyro.CFrame = workspace.CurrentCamera.CFrame
    bodyGyro.Parent = hrp

    humanoid.PlatformStand = true

    flyConnection = RunService.RenderStepped:Connect(function()
        if not isFlying or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
            stopFly()
            return
        end

        local cam = workspace.CurrentCamera
        bodyGyro.CFrame = cam.CFrame

        local moveVec = Vector3.new(0, 0, 0)

        if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then moveVec += Vector3.new(0, 0, -1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then moveVec += Vector3.new(0, 0, 1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then moveVec += Vector3.new(-1, 0, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then moveVec += Vector3.new(1, 0, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveVec += Vector3.new(0, -1, 0) end

        if moveVec.Magnitude > 0 then
            moveVec = moveVec.Unit
            bodyVel.Velocity = cam.CFrame:VectorToWorldSpace(moveVec) * flySpeed
        else
            local joystickDir = humanoid.MoveDirection
            if joystickDir.Magnitude > 0 then
                local camForward = cam.CFrame.LookVector
                local camForwardFlat = Vector3.new(camForward.X, 0, camForward.Z).Unit
                local dotForward = joystickDir:Dot(camForwardFlat)
                local dotRight = joystickDir:Dot(cam.CFrame.RightVector)
                local mobileMoveVec = Vector3.new(dotRight, 0, -dotForward).Unit
                bodyVel.Velocity = cam.CFrame:VectorToWorldSpace(mobileMoveVec) * flySpeed
            else
                bodyVel.Velocity = Vector3.new(0, 0, 0)
            end
        end
    end)

    noclipConnection = RunService.Stepped:Connect(function()
        if player.Character then
            for _, part in ipairs(player.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then 
                    part.CanCollide = false 
                end
            end
        end
    end)
end

-- ==========================================
-- 4. SỰ KIỆN NÚT BẤM
-- ==========================================
toggleBtn.MouseButton1Click:Connect(function()
    if isFlying then stopFly() else startFly() end
end)

-- Xử lý nút Bay Đến Tọa Độ
tpBtn.MouseButton1Click:Connect(function()
    if tpTween then -- Nếu đang bay tự động, bấm lại để hủy
        stopAutoFly()
        return
    end

    local x = tonumber(xBox.Text)
    local y = tonumber(yBox.Text)
    local z = tonumber(zBox.Text)

    if not (x and y and z) then
        tpBtn.Text = "LỖI: SAI ĐỊNH DẠNG SỐ!"
        tpBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        task.wait(1)
        tpBtn.Text = "BAY ĐẾN TỌA ĐỘ"
        tpBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 255)
        return
    end

    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart

    -- Tắt fly tay nếu đang bật
    if isFlying then stopFly() end

    local targetCFrame = CFrame.new(x, y, z)
    local distance = (hrp.Position - targetCFrame.Position).Magnitude
    local timeToFly = distance / flySpeed -- Thời gian phụ thuộc vào khoảng cách và tốc độ chỉnh trên GUI

    -- Bật noclip trong lúc bay
    tweenNoclip = RunService.Stepped:Connect(function()
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
        end
    end)

    tpBtn.Text = "ĐANG BAY... (BẤM ĐỂ HỦY)"
    tpBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 0)

    tpTween = TweenService:Create(hrp, TweenInfo.new(timeToFly, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
    tpTween:Play()

    tpTween.Completed:Connect(function(playbackState)
        if playbackState == Enum.PlaybackState.Completed then
            stopAutoFly()
        end
    end)
end)

player.CharacterAdded:Connect(function()
    if isFlying then stopFly() end
    stopAutoFly()
end)