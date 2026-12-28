local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- ==========================================
-- 1. TẠO GIAO DIỆN (GUI) ON/OFF, HIỆU ỨNG & KÉO THẢ
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ClickToFlyGui"
screenGui.ResetOnSpawn = false 

local success, err = pcall(function()
    screenGui.Parent = game:GetService("CoreGui")
end)
if not success then
    screenGui.Parent = player:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 180, 0, 95)
frame.Position = UDim2.new(0.5, -90, 0, 30)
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

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, 0, 0, 50)
toggleBtn.Position = UDim2.new(0, 0, 0, 0)
toggleBtn.Text = "CLICK FLY: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 15
toggleBtn.BackgroundTransparency = 1
toggleBtn.Parent = frame

local keybindBox = Instance.new("TextBox")
keybindBox.Size = UDim2.new(0, 160, 0, 35)
keybindBox.Position = UDim2.new(0, 10, 0, 50)
keybindBox.Text = "Z" -- Phím mặc định đổi thành Z
keybindBox.PlaceholderText = "Nhập phím tắt..."
keybindBox.Font = Enum.Font.GothamSemibold
keybindBox.TextSize = 14
keybindBox.TextColor3 = Color3.fromRGB(200, 200, 200)
keybindBox.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
keybindBox.Parent = frame

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 6)
boxCorner.Parent = keybindBox

-- Hiệu ứng Hover & Click cho GUI
toggleBtn.MouseEnter:Connect(function()
    TweenService:Create(uiStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(200, 200, 255)}):Play()
    TweenService:Create(frame, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(35, 35, 45)}):Play()
end)

toggleBtn.MouseLeave:Connect(function()
    TweenService:Create(uiStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(100, 100, 100)}):Play()
    TweenService:Create(frame, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(25, 25, 30)}):Play()
end)

toggleBtn.MouseButton1Down:Connect(function()
    TweenService:Create(frame, TweenInfo.new(0.1), {Size = UDim2.new(0, 170, 0, 85)}):Play()
end)

toggleBtn.MouseButton1Up:Connect(function()
    TweenService:Create(frame, TweenInfo.new(0.1), {Size = UDim2.new(0, 180, 0, 95)}):Play()
end)

-- Kéo thả GUI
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
-- 2. LOGIC BAY & NOCLIP TỚI CHUỘT
-- ==========================================
local clickFlyEnabled = false
local isFlying = false
local currentTween = nil
local noclipConnection = nil
local toggleKey = Enum.KeyCode.Z
local FLY_SPEED = 300 -- Tốc độ bay (có thể chỉnh sửa)

local function stopFlying()
    isFlying = false
    if currentTween then 
        currentTween:Cancel() 
        currentTween = nil 
    end
    if noclipConnection then 
        noclipConnection:Disconnect() 
        noclipConnection = nil 
    end
    
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.Anchored = false
    end
end

local function flyToMouseTarget(targetPos)
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart

    -- Dừng chuyến bay hiện tại nếu đang bay mà bấm chỗ khác
    if isFlying then stopFlying() end
    task.wait(0.05)

    isFlying = true
    local goalPos = targetPos + Vector3.new(0, 5, 0) -- Bay cao hơn mặt đất 5 stud để không bị kẹt
    local CHUNK_DISTANCE = 300

    -- Bật Noclip
    if not noclipConnection then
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

    task.spawn(function()
        while isFlying do
            local currentPos = hrp.Position
            local distanceLeft = (currentPos - goalPos).Magnitude
            
            if distanceLeft <= 3 then break end -- Đã đến nơi

            hrp.Anchored = true 
            local stepDist = math.min(CHUNK_DISTANCE, distanceLeft)
            local direction = (goalPos - currentPos).Unit
            local nextWaypoint = currentPos + (direction * stepDist)

            local timeToTravel = stepDist / FLY_SPEED
            local tweenInfo = TweenInfo.new(timeToTravel, Enum.EasingStyle.Linear)
            
            currentTween = TweenService:Create(hrp, tweenInfo, {CFrame = CFrame.new(nextWaypoint)})
            currentTween:Play()
            
            local completed = false
            local conn
            conn = currentTween.Completed:Connect(function() completed = true end)

            while not completed and isFlying do task.wait() end
            if conn then conn:Disconnect() end

            -- Nhả Anchored ra một chút để by-pass anti cheat nếu bay xa
            if isFlying and distanceLeft > CHUNK_DISTANCE then
                hrp.Anchored = false
                task.wait(0.1) 
            end
        end

        if isFlying then stopFlying() end -- Dọn dẹp khi tới nơi
    end)
end

-- ==========================================
-- 3. XỬ LÝ SỰ KIỆN CLICK, PHÍM TẮT & NÚT BẤM
-- ==========================================

-- Lấy vị trí chuột khi bấm chuột trái
mouse.Button1Down:Connect(function()
    if clickFlyEnabled and mouse.Target then
        flyToMouseTarget(mouse.Hit.Position)
    end
end)

-- Hủy bay nếu bấm nút nhảy (Space)
UserInputService.JumpRequest:Connect(function()
    if isFlying then
        stopFlying()
    end
end)

-- Xử lý đổi phím tắt từ TextBox
keybindBox.FocusLost:Connect(function()
    local text = keybindBox.Text:upper()
    local success, keycode = pcall(function() return Enum.KeyCode[text] end)
    if success and keycode then
        toggleKey = keycode
        keybindBox.Text = text
    else
        keybindBox.Text = toggleKey.Name
    end
end)

local function toggleLogic()
    clickFlyEnabled = not clickFlyEnabled
    if clickFlyEnabled then
        toggleBtn.Text = "CLICK FLY: ON"
        toggleBtn.TextColor3 = Color3.fromRGB(70, 255, 70)
        uiStroke.Color = Color3.fromRGB(70, 255, 70)
    else
        toggleBtn.Text = "CLICK FLY: OFF"
        toggleBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
        uiStroke.Color = Color3.fromRGB(100, 100, 100)
        if isFlying then stopFlying() end
    end
end

toggleBtn.MouseButton1Click:Connect(toggleLogic)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == toggleKey then
        toggleLogic()
    end
end)

print("[ClickToFly] Script đã sẵn sàng! Bật UI và click chuột trái để bay.")