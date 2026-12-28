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
frame.Size = UDim2.new(0, 180, 0, 90) -- Mở rộng Frame để chứa thanh tốc độ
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

-- Đường kẻ phân cách
local divider = Instance.new("Frame")
divider.Size = UDim2.new(0.9, 0, 0, 1)
divider.Position = UDim2.new(0.05, 0, 0, 45)
divider.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
divider.BorderSizePixel = 0
divider.Parent = frame

-- Khung chỉnh tốc độ
local speedFrame = Instance.new("Frame")
speedFrame.Size = UDim2.new(1, 0, 0, 44)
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
-- 3. LOGIC BAY (FLY & NOCLIP)
-- ==========================================
local isFlying = false
local flySpeed = 100 -- Tốc độ bay mặc định
local bodyVel = nil
local bodyGyro = nil
local flyConnection = nil
local noclipConnection = nil

-- Cập nhật tốc độ
local function updateSpeedDisplay()
    speedLabel.Text = tostring(flySpeed)
end

minusBtn.MouseButton1Click:Connect(function()
    flySpeed = math.clamp(flySpeed - 20, 20, 500) -- Tốc độ tối thiểu 20, tối đa 500
    updateSpeedDisplay()
end)

plusBtn.MouseButton1Click:Connect(function()
    flySpeed = math.clamp(flySpeed + 20, 20, 500)
    updateSpeedDisplay()
end)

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

        -- Kiểm tra phím PC (Bao gồm Space và Left Shift)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then moveVec += Vector3.new(0, 0, -1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then moveVec += Vector3.new(0, 0, 1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then moveVec += Vector3.new(-1, 0, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then moveVec += Vector3.new(1, 0, 0) end
        
        -- Phím bay thẳng lên / xuống
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveVec += Vector3.new(0, -1, 0) end

        if moveVec.Magnitude > 0 then
            -- Tính toán di chuyển cho PC
            moveVec = moveVec.Unit
            bodyVel.Velocity = cam.CFrame:VectorToWorldSpace(moveVec) * flySpeed
        else
            -- Tính toán di chuyển cho Mobile (Joystick)
            local joystickDir = humanoid.MoveDirection
            if joystickDir.Magnitude > 0 then
                -- Map joystick di chuyển theo góc ngước của Camera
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
-- 4. SỰ KIỆN CLICK BẬT/TẮT
-- ==========================================
toggleBtn.MouseButton1Click:Connect(function()
    if isFlying then
        stopFly()
    else
        startFly()
    end
end)

player.CharacterAdded:Connect(function()
    if isFlying then stopFly() end
end)