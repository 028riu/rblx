local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Danh sách các vật phẩm cần farm
local TARGET_ITEMS = {
    "BrokenCrate2", 
    "Stool", 
    "CarBattery", 
    "ScrapMetal",
    "Plank"
}

-- Biến toàn cục
local isFarming = false
local currentTween = nil
local noclipConnection = nil

-- ==========================================
-- 1. TẠO GIAO DIỆN (GUI) BẬT/TẮT
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = game:GetService("CoreGui") or player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 80)
frame.Position = UDim2.new(0.5, -100, 0, 50)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "AUTO FARM ITEMS"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 180, 0, 35)
toggleBtn.Position = UDim2.new(0.5, -90, 0, 35)
toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 14
toggleBtn.Text = "BẬT (OFF)"
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = toggleBtn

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
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ==========================================
-- 2. HÀM TÌM VẬT THỂ GẦN NHẤT
-- ==========================================
local function getPosition(obj)
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Model") and obj.PrimaryPart then return obj.PrimaryPart.Position end
    for _, part in ipairs(obj:GetDescendants()) do
        if part:IsA("BasePart") then return part.Position end
    end
    return nil
end

local function getNearestItem()
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local hrpPos = char.HumanoidRootPart.Position

    local nearestObj = nil
    local minDistance = math.huge

    for _, obj in ipairs(workspace:GetDescendants()) do
        if table.find(TARGET_ITEMS, obj.Name) then
            local pos = getPosition(obj)
            if pos then
                local dist = (pos - hrpPos).Magnitude
                if dist < minDistance then
                    minDistance = dist
                    nearestObj = obj
                end
            end
        end
    end

    return nearestObj
end

-- ==========================================
-- 3. LOGIC BAY (TWEEN) VÀ CHUỖI HÀNH ĐỘNG
-- ==========================================
local function enableNoclip()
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
end

local function disableNoclip()
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
end

local function executeActions(targetObj)
    if not targetObj or not targetObj.Parent then return false end
    
    local timeout = 0
    -- Liên tục aim camera và ấn F cho đến khi vật thể bị phá hủy/biến mất (tối đa 5 giây chống kẹt)
    while isFarming and targetObj and targetObj.Parent and timeout < 50 do
        local targetPos = getPosition(targetObj)
        if not targetPos then break end

        -- 1. Aim Camera vào vật thể
        camera.CFrame = CFrame.lookAt(camera.CFrame.Position, targetPos)

        -- 2. Ấn phím "F" 1 lần
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
        
        task.wait(0.1) -- Đợi một chút xem vật đã biến mất chưa
        timeout = timeout + 1
    end
    
    -- Nếu vật thể đã không còn, trả về true luôn mà không thả rơi
    if not targetObj or not targetObj.Parent then
        return true
    end

    return false
end

local function farmLoop()
    local itemsFarmedCount = 0 -- Bộ đếm số lượng đồ đã nhặt được
    
    while isFarming do
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then
            task.wait(1)
            continue
        end
        
        local hrp = char.HumanoidRootPart
        
        -- KHI ĐÃ FARM ĐỦ 5 VẬT
        if itemsFarmedCount >= 5 then
            local basePos = Vector3.new(255.65, 157.96, -256.34)
            enableNoclip()
            
            -- Tính thời gian bay đến toạ độ Base
            local dist = (hrp.Position - basePos).Magnitude
            local speed = 300 
            local timeToTravel = dist / speed
            
            hrp.Anchored = true -- Neo lại trên không
            currentTween = TweenService:Create(hrp, TweenInfo.new(timeToTravel, Enum.EasingStyle.Linear), {CFrame = CFrame.new(basePos)})
            currentTween:Play()
            
            -- Đợi bay đến nơi
            local tweenCompleted = false
            local conn
            conn = currentTween.Completed:Connect(function() tweenCompleted = true end)
            
            while not tweenCompleted and isFarming do
                task.wait()
            end
            if conn then conn:Disconnect() end
            
            -- Cố tình không unanchor ở đây để nhân vật giữ nguyên độ cao lơ lửng
            
            -- Sau khi đến nơi, spam phím F 10 lần
            if isFarming then
                for i = 1, 10 do
                    if not isFarming then break end
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
                    task.wait(0.1)
                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
                    task.wait(0.2) -- Khoảng cách giữa các lần nhấn F
                end
                
                -- Reset bộ đếm để đi tìm đồ lại từ đầu
                itemsFarmedCount = 0
            end
            
        -- KHI CHƯA ĐỦ 5 VẬT, ĐI TÌM VẬT PHẨM
        else
            local target = getNearestItem()
            
            if target then
                local targetPos = getPosition(target)
                
                if targetPos then
                    enableNoclip()
                    
                    -- Tính toán thời gian bay
                    local dist = (hrp.Position - targetPos).Magnitude
                    local speed = 300 
                    local timeToTravel = dist / speed
                    
                    -- Luôn bay lên TRÊN vật thể một chút (cách 3 studs)
                    local goalCFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0))
                    
                    hrp.Anchored = true -- Giữ cho người chơi bay trên không
                    currentTween = TweenService:Create(hrp, TweenInfo.new(timeToTravel, Enum.EasingStyle.Linear), {CFrame = goalCFrame})
                    currentTween:Play()
                    
                    -- Chờ bay đến nơi
                    local tweenCompleted = false
                    local conn
                    conn = currentTween.Completed:Connect(function() tweenCompleted = true end)
                    
                    while not tweenCompleted and isFarming and target.Parent do
                        task.wait()
                    end
                    if conn then conn:Disconnect() end
                    
                    -- KHÔNG unanchor (bỏ đoạn hrp.Anchored = false) để người chơi bay lơ lửng luôn
                    
                    -- Thu thập và tăng bộ đếm
                    if isFarming and target.Parent then
                        local success = executeActions(target)
                        if success then
                            itemsFarmedCount = itemsFarmedCount + 1
                        end
                    end
                end
            else
                -- Không tìm thấy vật thể nào, chờ 1 giây rồi quét lại
                task.wait(1)
            end
        end
    end
    
    -- Khi tắt farming mới thả rơi người chơi lại
    disableNoclip()
    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        player.Character.HumanoidRootPart.Anchored = false
    end
end

-- ==========================================
-- 4. KẾT NỐI NÚT BẤM
-- ==========================================
toggleBtn.MouseButton1Click:Connect(function()
    isFarming = not isFarming
    
    if isFarming then
        toggleBtn.Text = "ĐANG CHẠY (ON)"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(70, 255, 70)
        task.spawn(farmLoop)
    else
        toggleBtn.Text = "BẬT (OFF)"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
        if currentTween then 
            currentTween:Cancel() 
            currentTween = nil 
        end
    end
end)