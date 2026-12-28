local player = game.Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

-- ==========================================
-- XÁC ĐỊNH THIẾT BỊ (PC / MOBILE)
-- ==========================================
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- ==========================================
-- 0. TỰ ĐỘNG CHỌN PHE (HẢI TẶC / HẢI QUÂN)
-- ==========================================
local TEAM_TO_JOIN = "Pirates" 

task.spawn(function()
    if player.Team and (player.Team.Name == "Pirates" or player.Team.Name == "Marines") then
        pcall(function()
            local playerGui = player:WaitForChild("PlayerGui")
            if playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("ChooseTeam") then
                playerGui.Main.ChooseTeam.Visible = false
            end
        end)
        return
    end

    pcall(function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        if ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_") then
            ReplicatedStorage.Remotes.CommF_:InvokeServer("SetTeam", TEAM_TO_JOIN)
        end
    end)
    pcall(function()
        local playerGui = player:WaitForChild("PlayerGui")
        if playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("ChooseTeam") then
            playerGui.Main.ChooseTeam.Visible = false
        end
    end)
end)

-- ==========================================
-- 1. TẠO GIAO DIỆN (GUI)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoChestGuiV2"
screenGui.ResetOnSpawn = false 

-- Đưa vào CoreGui hoặc PlayerGui
local success, _ = pcall(function() screenGui.Parent = game:GetService("CoreGui") end)
if not success then screenGui.Parent = player:WaitForChild("PlayerGui") end

-- Khung chính
local frame = Instance.new("Frame")
local frameHeight = isMobile and 85 or 125 
frame.Size = UDim2.new(0, 200, 0, frameHeight)
frame.Position = UDim2.new(0.5, -100, 0, 50)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = frame

local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Color3.fromRGB(60, 60, 70)
uiStroke.Thickness = 2
uiStroke.Parent = frame

-- Thanh Tiêu đề
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 30)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🍎 Auto Chest V2"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.Parent = frame

-- Nút Tắt/Bật ESP
local espBtn = Instance.new("TextButton")
espBtn.Size = UDim2.new(0, 40, 0, 18)
espBtn.Position = UDim2.new(1, -45, 0, 6)
espBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50) -- Đỏ (Tắt mặc định)
espBtn.Text = "ESP"
espBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
espBtn.Font = Enum.Font.GothamBold
espBtn.TextSize = 10
espBtn.Parent = frame

local espCorner = Instance.new("UICorner")
espCorner.CornerRadius = UDim.new(0, 4)
espCorner.Parent = espBtn

-- Nút Bật/Tắt Auto Farm
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 180, 0, 40)
toggleBtn.Position = UDim2.new(0.5, -90, 0, 35)
toggleBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
toggleBtn.Text = "BẬT AUTO CHEST"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = toggleBtn

-- Ô nhập Phím Tắt (PC)
local keybindBox = Instance.new("TextBox")
if not isMobile then
    keybindBox.Size = UDim2.new(0, 180, 0, 30)
    keybindBox.Position = UDim2.new(0.5, -90, 0, 85)
    keybindBox.Text = "F"
    keybindBox.PlaceholderText = "Nhập phím (vd: F)"
    keybindBox.Font = Enum.Font.GothamSemibold
    keybindBox.TextSize = 12
    keybindBox.TextColor3 = Color3.fromRGB(200, 200, 200)
    keybindBox.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    keybindBox.Parent = frame

    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 6)
    boxCorner.Parent = keybindBox
end

-- ==========================================
-- 2. KÉO THẢ GUI
-- ==========================================
local dragging, dragInput, dragStart, startPos

local function updateInput(input)
    local delta = input.Position - dragStart
    frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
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
        updateInput(input)
    end
end)

-- ==========================================
-- 3. BIẾN CƠ BẢN & ESP SETUP
-- ==========================================
local isFarming = false
local isDodging = false 
local currentTween = nil
local noclipConnection = nil
local toggleKey = Enum.KeyCode.F 
local MAX_SCAN_RADIUS = 500

local isEspOn = false
local activeEsps = {}
local knownChests = {}

-- ESP UI Containers
local espFolder = Instance.new("Folder")
espFolder.Name = "ChestEspFolder"
espFolder.Parent = screenGui.Parent -- Phải để ngoài ScreenGui thì BillboardGui mới nhận không gian 3D

local linesFrame = Instance.new("Frame", screenGui)
linesFrame.Name = "LinesFrame"
linesFrame.BackgroundTransparency = 1
linesFrame.Size = UDim2.new(1, 0, 1, 0)
linesFrame.ZIndex = 0

local islandCoords = {
    Vector3.new(2400, 21, -6500),
    Vector3.new(-5040.65, 314.56, -3007.66),
    Vector3.new(-12238.66, 331.77, -9083.60),
    Vector3.new(-290.00, 20.65, 5600.00),
    Vector3.new(5847.27, 1013.09, 204.92),
    Vector3.new(-16200, 100, -100),
    Vector3.new(-2000, 50, -12000),
    Vector3.new(-900, 100, -11000),
    Vector3.new(-9500, 140, 5500)
}

if not isMobile then
    keybindBox.FocusLost:Connect(function()
        local text = keybindBox.Text:upper()
        local success, keycode = pcall(function() return Enum.KeyCode[text] end)
        if success and keycode then
            toggleKey = keycode
            keybindBox.Text = "Phím: " .. text
        else
            keybindBox.Text = "Phím: " .. toggleKey.Name
        end
    end)
    keybindBox.Text = "Phím: " .. toggleKey.Name
end

local function getPosKey(pos)
    return math.floor(pos.X/5) .. "," .. math.floor(pos.Y/5) .. "," .. math.floor(pos.Z/5)
end

local function getChestPosition(chest)
    if chest:IsA("BasePart") then return chest.Position end
    if chest:IsA("Model") and chest.PrimaryPart then return chest.PrimaryPart.Position end
    for _, part in ipairs(chest:GetDescendants()) do
        if part:IsA("BasePart") then return part.Position end
    end
    return nil
end

local function getChestInfo(name)
    name = string.lower(name)
    if string.find(name, "chest 3") or string.find(name, "chest3") then return "Diamond", 15 * 60
    elseif string.find(name, "chest 2") or string.find(name, "chest2") then return "Gold", 10 * 60
    elseif string.find(name, "chest 1") or string.find(name, "chest1") or string.find(name, "chest") then return "Silver", 5 * 60
    end
    return nil, nil
end

local function getRandomSpeed()
    if math.random(1, 100) <= 75 then return math.random(250, 350)
    else return math.random(351, 1000) end
end

-- ==========================================
-- 4. LOGIC ESP XUYÊN TƯỜNG (KẾT HỢP BỘ NHỚ VÀ COOLDOWN)
-- ==========================================
espBtn.MouseButton1Click:Connect(function()
    isEspOn = not isEspOn
    if isEspOn then
        TweenService:Create(espBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(50, 200, 80)}):Play()
    else
        TweenService:Create(espBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(220, 50, 50)}):Play()
    end
end)

local function getChestAdornee(chest)
    if chest:IsA("BasePart") then return chest end
    if chest:IsA("Model") and chest.PrimaryPart then return chest.PrimaryPart end
    for _, part in ipairs(chest:GetDescendants()) do
        if part:IsA("BasePart") then return part end
    end
    return nil
end

local function getChestColor(typeName)
    if typeName == "Diamond" then return Color3.fromRGB(0, 200, 255)
    elseif typeName == "Gold" then return Color3.fromRGB(255, 215, 0)
    else return Color3.fromRGB(200, 200, 200) end
end

local function registerChestESP(chest, typeName, key)
    if not activeEsps[chest] then
        local adornee = getChestAdornee(chest)
        if not adornee then return end

        local color = getChestColor(typeName)

        -- Tạo line nối từ màn hình
        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.BackgroundColor3 = color
        line.BorderSizePixel = 0
        line.Visible = false
        line.Parent = linesFrame

        -- Tạo tên rương (BillboardGui)
        local bb = Instance.new("BillboardGui")
        bb.Adornee = adornee
        bb.Size = UDim2.new(0, 100, 0, 20)
        bb.AlwaysOnTop = true
        bb.Enabled = false
        
        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.BackgroundTransparency = 1
        txt.Text = typeName
        txt.TextColor3 = color
        txt.TextStrokeTransparency = 0
        txt.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 12
        txt.Parent = bb
        bb.Parent = espFolder

        -- Lưu key để có thể đọc bộ nhớ cooldown từ knownChests
        activeEsps[chest] = { line = line, billboard = bb, key = key }
    end
end

RunService.RenderStepped:Connect(function()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local bottomCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
    
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    
    for chest, espObj in pairs(activeEsps) do
        -- Kiểm tra xem rương đã bị farm (đang trong cooldown) chưa
        local isReady = true
        if espObj.key and knownChests[espObj.key] then
            if tick() < knownChests[espObj.key].readyTime then
                isReady = false
            end
        end

        -- Lấy vị trí của rương và tính khoảng cách
        local pos = chest and chest.Parent and getChestPosition(chest)
        local inRange = false
        if hrp and pos then
            if (pos - hrp.Position).Magnitude <= 500 then
                inRange = true
            end
        end

        if not chest or not chest.Parent then
            -- Rương bị xoá hẳn -> gỡ ESP
            espObj.line:Destroy()
            espObj.billboard:Destroy()
            activeEsps[chest] = nil
        elseif not isEspOn or not isReady or not inRange or not pos then
            -- Nếu tắt ESP HOẶC rương chưa sẵn sàng HOẶC xa quá 500 studs -> Ẩn ESP đi
            espObj.line.Visible = false
            espObj.billboard.Enabled = false
        else
            -- Hiển thị bình thường nếu đang bật, rương đã sẵn sàng và nằm trong bán kính 500
            local screenPos, onScreen = camera:WorldToViewportPoint(pos)
            if onScreen then
                espObj.line.Visible = true
                espObj.billboard.Enabled = true

                local chestScreenPos = Vector2.new(screenPos.X, screenPos.Y)
                local distance = (bottomCenter - chestScreenPos).Magnitude
                
                espObj.line.Size = UDim2.new(0, distance, 0, 1)
                espObj.line.Position = UDim2.new(0, (bottomCenter.X + chestScreenPos.X) / 2, 0, (bottomCenter.Y + chestScreenPos.Y) / 2)
                espObj.line.Rotation = math.deg(math.atan2(chestScreenPos.Y - bottomCenter.Y, chestScreenPos.X - bottomCenter.X))
            else
                espObj.line.Visible = false
                espObj.billboard.Enabled = false
            end
        end
    end
end)

-- ==========================================
-- 5. AUTO HAKI & XỬ LÝ NÉ ĐÒN
-- ==========================================
local function activateHaki()
    task.wait(2) 
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.J, false, game)
        task.wait(0.1)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.J, false, game)
    end)
    task.wait(0.5)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        task.wait(0.1)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    end)
end

local function onCharacterAdded(char)
    isDodging = false 
    task.spawn(activateHaki)
    
    local humanoid = char:WaitForChild("Humanoid", 10)
    if humanoid then
        local lastHealth = humanoid.Health
        humanoid.HealthChanged:Connect(function(newHealth)
            if newHealth < lastHealth and isFarming and not isDodging then
                isDodging = true
                titleLabel.Text = "Bị đánh! Đang né đòn..."
                
                if currentTween then currentTween:Cancel() end
                
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Anchored = true 
                    local dodgePos = hrp.Position + Vector3.new(0, 500, 0) 
                    local dodgeTween = TweenService:Create(hrp, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {CFrame = CFrame.new(dodgePos)})
                    currentTween = dodgeTween
                    dodgeTween:Play()
                    
                    task.spawn(function()
                        dodgeTween.Completed:Wait()
                        isDodging = false 
                    end)
                else
                    isDodging = false
                end
            end
            lastHealth = newHealth
        end)
    end
end

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
    task.spawn(function() onCharacterAdded(player.Character) end)
end

-- ==========================================
-- 6. LOGIC BAY & TÌM RƯƠNG
-- ==========================================
local function flyTo(targetPos, isIslandHop)
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end
    local hrp = char.HumanoidRootPart

    local goalPos = targetPos + Vector3.new(0, 3, 0)
    local CHUNK_DISTANCE = 300

    while isFarming and not isDodging do
        local currentPos = hrp.Position
        local distanceLeft = (currentPos - goalPos).Magnitude
        
        if distanceLeft <= 3 then break end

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

        hrp.Anchored = true 
        local stepDist = math.min(CHUNK_DISTANCE, distanceLeft)
        local direction = (goalPos - currentPos).Unit
        local nextWaypoint = currentPos + (direction * stepDist)

        -- Nếu bay đổi đảo (isIslandHop = true) thì dùng tốc độ ngẫu nhiên, ngược lại (nhặt rương) dùng tốc độ cố định 750
        local currentSpeed = isIslandHop and getRandomSpeed() or 750
        local timeToTravel = stepDist / currentSpeed
        local tweenInfo = TweenInfo.new(timeToTravel, Enum.EasingStyle.Linear)
        
        currentTween = TweenService:Create(hrp, tweenInfo, {CFrame = CFrame.new(nextWaypoint)})
        currentTween:Play()
        
        local completed = false
        local conn
        conn = currentTween.Completed:Connect(function(state) 
            if state == Enum.PlaybackState.Completed then completed = true end 
        end)

        while not completed and isFarming and not isDodging do task.wait() end
        if conn then conn:Disconnect() end

        if not isFarming or isDodging then break end

        if distanceLeft > CHUNK_DISTANCE then
            hrp.Anchored = false
            if noclipConnection then
                noclipConnection:Disconnect()
                noclipConnection = nil
            end
            task.wait(0.1) 
        end
    end

    if isDodging then return false end

    if isFarming and char and char:FindFirstChild("HumanoidRootPart") then
        hrp.Anchored = false
        if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
        task.wait(0.5)
    end
    
    return true 
end

local function scanAndUpdateChests()
    for _, obj in ipairs(workspace:GetDescendants()) do
        local typeName, cooldown = getChestInfo(obj.Name)
        if typeName then
            local pos = getChestPosition(obj)
            if pos then
                local key = getPosKey(pos)
                if not knownChests[key] then
                    knownChests[key] = { position = pos, type = typeName, cooldown = cooldown, readyTime = 0 }
                end
                -- Cấp phát ESP dựa vào ID key của bộ nhớ
                registerChestESP(obj, typeName, key)
            end
        end
    end
end

-- TỰ ĐỘNG REFRESH ESP/QUÉT RƯƠNG MỖI 5 GIÂY
task.spawn(function()
    while true do
        task.wait(5)
        pcall(function()
            scanAndUpdateChests()
        end)
    end
end)

local function getNearestAvailableChest()
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local hrpPos = char.HumanoidRootPart.Position

    scanAndUpdateChests()

    local nearestKey, nearestData = nil, nil
    local minDistance = math.huge
    local currentTime = tick()

    for key, data in pairs(knownChests) do
        if currentTime >= data.readyTime then
            local dist = (data.position - hrpPos).Magnitude
            if dist < minDistance and dist <= MAX_SCAN_RADIUS then
                minDistance = dist
                nearestKey = key
                nearestData = data
            end
        end
    end

    if nearestKey then return {key = nearestKey, data = nearestData} end
    return nil
end

-- ==========================================
-- 7. VÒNG LẶP START/STOP FARMING
-- ==========================================
local function stopFarming()
    isFarming = false
    isDodging = false
    
    toggleBtn.Text = "BẬT AUTO CHEST"
    TweenService:Create(toggleBtn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(220, 50, 50)}):Play()
    TweenService:Create(uiStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(60, 60, 70)}):Play()
    titleLabel.Text = "🍎 Auto Chest V2"

    if currentTween then currentTween:Cancel() currentTween = nil end
    if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
    
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.Anchored = false
    end
end

local function startFarmingLoop()
    task.spawn(function()
        while isFarming do
            while isDodging do task.wait(0.5) end
            
            local targetChest = getNearestAvailableChest()
            
            if targetChest then
                titleLabel.Text = "Đang nhặt: " .. targetChest.data.type
                -- Truyền false để sử dụng tốc độ 750 khi nhặt rương
                local success = flyTo(targetChest.data.position, false)
                
                if not success then
                    titleLabel.Text = "Tạm bỏ rương, tìm rương khác..."
                    knownChests[targetChest.key].readyTime = tick() + 60
                else
                    if not isFarming then break end
                    task.wait(0.5) 
                    -- Đặt cooldown (Ghi vào bộ nhớ rương đã được farm)
                    knownChests[targetChest.key].readyTime = tick() + targetChest.data.cooldown
                end
            else
                local char = player.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local hrpPos = char.HumanoidRootPart.Position
                    local bestIsland = nil
                    local bestDist = math.huge

                    for _, islandPos in ipairs(islandCoords) do
                        local dist = (islandPos - hrpPos).Magnitude
                        if dist < bestDist and dist > 1500 then
                            bestDist = dist
                            bestIsland = islandPos
                        end
                    end

                    if not bestIsland then bestIsland = islandCoords[math.random(1, #islandCoords)] end
                    
                    titleLabel.Text = "Đang đổi đảo chờ rương..."
                    -- Truyền true để sử dụng tốc độ ngẫu nhiên (fake on/off) khi đổi đảo
                    flyTo(bestIsland, true)
                    
                    if not isFarming then break end

                    local waitTime = math.random(5, 10)
                    titleLabel.Text = "Đang chờ load rương..."
                    
                    local elapsed = 0
                    while isFarming and elapsed < waitTime do
                        task.wait(1)
                        elapsed = elapsed + 1
                    end
                end
            end
        end
    end)
end

-- ==========================================
-- 8. SỰ KIỆN CLICK & BÀN PHÍM
-- ==========================================
local function toggleFarmLogic(forceStart)
    if forceStart == true then
        isFarming = true
    elseif forceStart == false then
        isFarming = false
    else
        isFarming = not isFarming
    end

    if isFarming then
        toggleBtn.Text = "ĐANG AUTO..."
        TweenService:Create(toggleBtn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(50, 200, 80)}):Play()
        TweenService:Create(uiStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(50, 200, 80)}):Play()
        startFarmingLoop()
    else
        stopFarming()
    end
end

toggleBtn.MouseButton1Click:Connect(function() 
    toggleFarmLogic() 
end)

if not isMobile then
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == toggleKey then
            toggleFarmLogic()
        end
    end)
end

task.spawn(function()
    task.wait(3)
    toggleFarmLogic(true)
end)