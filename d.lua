local player = game.Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

-- ==========================================
-- 0. TỰ ĐỘNG CHỌN PHE & ANTI AFK / AUTO REJOIN
-- ==========================================
local TEAM_TO_JOIN = "Pirates" -- Đổi thành "Marines" nếu muốn chọn Hải Quân

task.spawn(function()
    -- Gửi lệnh chọn phe lên server
    pcall(function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        if ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_") then
            ReplicatedStorage.Remotes.CommF_:InvokeServer("SetTeam", TEAM_TO_JOIN)
        end
    end)
    -- Tự động ẩn luôn cái bảng đen (UI) bắt chọn phe chắn màn hình
    pcall(function()
        local playerGui = player:WaitForChild("PlayerGui")
        if playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("ChooseTeam") then
            playerGui.Main.ChooseTeam.Visible = false
        end
    end)
end)

-- Anti AFK (Tránh bị kick sau 20 phút)
player.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- Tự động Rejoin khi bị mất kết nối / Kick
pcall(function()
    local CoreGui = game:GetService("CoreGui")
    local promptOverlay = CoreGui:WaitForChild("RobloxPromptGui"):WaitForChild("promptOverlay")
    promptOverlay.ChildAdded:Connect(function(child)
        if child.Name == "ErrorPrompt" then
            print("[AutoFarm] Bị mất kết nối hoặc Kick! Đang tự động Rejoin...")
            task.wait(2)
            TeleportService:Teleport(game.PlaceId, player)
        end
    end)
end)

-- ==========================================
-- 1. TẠO GIAO DIỆN (GUI) ON/OFF, HIỆU ỨNG & KÉO THẢ
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmGui"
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
toggleBtn.Text = "AUTO FARM: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 15
toggleBtn.BackgroundTransparency = 1
toggleBtn.Parent = frame

local keybindBox = Instance.new("TextBox")
keybindBox.Size = UDim2.new(0, 160, 0, 35)
keybindBox.Position = UDim2.new(0, 10, 0, 50)
keybindBox.Text = "F"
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

-- Sửa lỗi tính năng kéo thả GUI cho PC
local dragging, dragInput, dragStart, startPos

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
        local delta = input.Position - dragStart
        TweenService:Create(frame, TweenInfo.new(0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        }):Play()
    end
end)

-- ==========================================
-- 2. DỮ LIỆU RƯƠNG/TRỨNG, BIẾN TOÀN CỤC & PHÍM TẮT
-- ==========================================
local isFarming = false
local currentTween = nil
local noclipConnection = nil
local toggleKey = Enum.KeyCode.F -- Phím mặc định
local hopTimeLimit = 180 -- 3 phút (180 giây)
local hopTimer = 0
local MAX_SCAN_RADIUS = 10000000 -- Phạm vi quét cực đại toàn map

-- Danh sách các đảo để bay tới load map khi không thấy item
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

local knownItems = {}
local currentIslandIndex = 1

-- Hàm lưu/tải trạng thái để giữ nguyên sau khi Server Hop
local stateFile = "AutoFarmHopState.txt"
local function saveState(state)
    if writefile then pcall(function() writefile(stateFile, state and "ON" or "OFF") end) end
end
local function loadState()
    if isfile and readfile and isfile(stateFile) then
        local success, data = pcall(function() return readfile(stateFile) end)
        return success and data == "ON"
    end
    return false
end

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

-- Các hàm tiện ích Vị trí & Tên Item
local function getPosKey(pos)
    return math.floor(pos.X/5) .. "," .. math.floor(pos.Y/5) .. "," .. math.floor(pos.Z/5)
end

local function getItemPosition(item)
    if item:IsA("BasePart") then return item.Position end
    if item:IsA("Model") and item.PrimaryPart then return item.PrimaryPart.Position end
    for _, part in ipairs(item:GetDescendants()) do
        if part:IsA("BasePart") then return part.Position end
    end
    return nil
end

-- KẾT HỢP NHẬN DIỆN CẢ CHEST VÀ EGG (_PRIMARYPART)
local function getItemInfo(name)
    name = string.lower(name)
    
    -- Diamond / Tier 3
    if string.find(name, "chest 3") or string.find(name, "chest3") or 
       string.find(name, "_primarypart 3") or string.find(name, "_primarypart3") or 
       string.find(name, "egg 3") or string.find(name, "egg3") then 
        return "Diamond", 15 * 60
        
    -- Gold / Tier 2
    elseif string.find(name, "chest 2") or string.find(name, "chest2") or 
           string.find(name, "_primarypart 2") or string.find(name, "_primarypart2") or 
           string.find(name, "egg 2") or string.find(name, "egg2") then 
        return "Gold", 10 * 60
        
    -- Silver / Tier 1 / Normal
    elseif string.find(name, "chest 1") or string.find(name, "chest1") or string.find(name, "chest") or 
           string.find(name, "_primarypart 1") or string.find(name, "_primarypart1") or string.find(name, "_primarypart") or 
           string.find(name, "egg 1") or string.find(name, "egg1") or string.find(name, "egg") then 
        return "Silver", 5 * 60
    end
    
    return nil, nil
end

local function getRandomSpeed()
    if math.random(1, 100) <= 75 then return math.random(250, 350)
    else return math.random(351, 1000) end
end

-- ==========================================
-- 3. LOGIC BAY & QUÉT ITEM GẦN NHẤT
-- ==========================================
local function flyTo(targetPos)
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart

    local goalPos = targetPos + Vector3.new(0, 3, 0)
    local CHUNK_DISTANCE = 300

    while isFarming do
        local currentPos = hrp.Position
        local distanceToGoal = (currentPos - goalPos).Magnitude
        
        if distanceToGoal <= 3 then break end

        -- XỬ LÝ TRÁNH NƯỚC BIỂN: Tạo đường bay vòng cung lên cao
        local currentWaypoint = goalPos
        -- Nếu khoảng cách còn hơn 150 stud, duy trì bay ở độ cao an toàn để không quẹt qua mặt biển
        if distanceToGoal > 150 then
            local safeY = math.max(currentPos.Y, goalPos.Y, 250)
            currentWaypoint = Vector3.new(goalPos.X, safeY, goalPos.Z)
        end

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
        
        local distToWaypoint = (currentPos - currentWaypoint).Magnitude
        -- Xử lý mượt để không bị giật lùi nếu điểm trung gian quá gần
        if distToWaypoint < 5 then
            currentWaypoint = goalPos
            distToWaypoint = (currentPos - currentWaypoint).Magnitude
        end

        local stepDist = math.min(CHUNK_DISTANCE, distToWaypoint)
        local direction = (currentWaypoint - currentPos).Unit
        local nextWaypoint = currentPos + (direction * stepDist)

        local currentSpeed = getRandomSpeed()
        local timeToTravel = stepDist / currentSpeed
        local tweenInfo = TweenInfo.new(timeToTravel, Enum.EasingStyle.Linear)
        
        currentTween = TweenService:Create(hrp, tweenInfo, {CFrame = CFrame.new(nextWaypoint)})
        currentTween:Play()
        
        local completed = false
        local conn
        conn = currentTween.Completed:Connect(function() completed = true end)

        while not completed and isFarming do task.wait() end
        if conn then conn:Disconnect() end

        if not isFarming then break end

        if distanceToGoal > CHUNK_DISTANCE then
            hrp.Anchored = false
            if noclipConnection then
                noclipConnection:Disconnect()
                noclipConnection = nil
            end
            task.wait(0.1) 
        end
    end

    if isFarming and char and char:FindFirstChild("HumanoidRootPart") then
        hrp.Anchored = false
        if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
        task.wait(0.5)
    end
end

local function scanAndUpdateItems()
    for _, obj in ipairs(workspace:GetDescendants()) do
        local typeName, cooldown = getItemInfo(obj.Name)
        if typeName then
            local pos = getItemPosition(obj)
            if pos then
                local key = getPosKey(pos)
                if not knownItems[key] then
                    knownItems[key] = { position = pos, type = typeName, cooldown = cooldown, readyTime = 0 }
                end
            end
        end
    end
end

local function getNearestAvailableItem()
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local hrpPos = char.HumanoidRootPart.Position

    scanAndUpdateItems()

    local nearestKey, nearestData = nil, nil
    local minDistance = math.huge
    local currentTime = tick()

    for key, data in pairs(knownItems) do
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
-- 4. VÒNG LẶP AUTO FARM & SERVER HOP / REJOIN
-- ==========================================
local function serverHop()
    print("[AutoFarm] Đã đủ 3 phút! Đang tìm Server mới...")
    local req = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
    
    local function hopAPI()
        if not req then return false end
        local success, res = pcall(function()
            return req({
                Url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100",
                Method = "GET"
            })
        end)
        
        if success and res and res.Body then
            local body = HttpService:JSONDecode(res.Body)
            if body and body.data then
                local servers = {}
                for _, v in pairs(body.data) do
                    if type(v) == "table" and v.playing < v.maxPlayers and v.id ~= game.JobId then
                        table.insert(servers, v.id)
                    end
                end
                
                if #servers > 0 then
                    local randomServer = servers[math.random(1, #servers)]
                    print("[AutoFarm] Đang Teleport sang Server: " .. randomServer)
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, randomServer, player)
                    return true
                end
            end
        end
        return false
    end

    local queue_on_teleport = queue_on_teleport or syn_queue_on_teleport or (fluxus and fluxus.queue_on_teleport)
    if queue_on_teleport then
        pcall(function()
            -- queue_on_teleport('loadstring(game:HttpGet("LINK_CỦA_BAN"))()')
        end)
    end

    -- Nếu API lỗi hoặc không tìm thấy server, sử dụng Rejoin bằng TeleportService
    if not hopAPI() then
        print("[AutoFarm] API thất bại hoặc không có request, đang sử dụng Rejoin thông thường...")
        TeleportService:Teleport(game.PlaceId, player)
    end
end

local function stopFarming()
    isFarming = false
    toggleBtn.Text = "AUTO FARM: OFF"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
    uiStroke.Color = Color3.fromRGB(100, 100, 100)

    if currentTween then currentTween:Cancel() currentTween = nil end
    if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
    
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.Anchored = false
    end
    print("[AutoFarm] Đã TẮT bay!")
end

local function startFarmingLoop()
    hopTimer = 0
    
    task.spawn(function()
        while isFarming do
            task.wait(1)
            hopTimer = hopTimer + 1
            if hopTimer >= hopTimeLimit then
                serverHop()
                task.wait(15) 
            end
        end
    end)

    task.spawn(function()
        print("[AutoFarm] Bắt đầu quét map với bán kính " .. MAX_SCAN_RADIUS .. " mét...")
        while isFarming do
            local targetItem = getNearestAvailableItem()
            
            if targetItem then
                print("[AutoFarm] Đang bay đến mục tiêu " .. targetItem.data.type .. "...")
                flyTo(targetItem.data.position)
                
                if not isFarming then break end

                task.wait(0.5) 
                knownItems[targetItem.key].readyTime = tick() + targetItem.data.cooldown
                print("[AutoFarm] Đã thu thập " .. targetItem.data.type .. ". Hồi sinh sau " .. (targetItem.data.cooldown / 60) .. " phút.")
            else
                local char = player.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local hrpPos = char.HumanoidRootPart.Position
                    
                    -- Đi tuần tự qua các đảo để tránh kẹt ping-pong giữa 2 đảo
                    local bestIsland = islandCoords[currentIslandIndex]
                    local printIndex = currentIslandIndex
                    
                    -- Tăng index cho lần bay tiếp theo
                    currentIslandIndex = currentIslandIndex + 1
                    if currentIslandIndex > #islandCoords then
                        currentIslandIndex = 1
                    end
                    
                    print("[AutoFarm] Hết rương/trứng! Đang bay sang khu vực số " .. printIndex .. " để tải thêm bản đồ...")
                    flyTo(bestIsland)
                    
                    if not isFarming then break end

                    local waitTime = math.random(5, 10)
                    print("[AutoFarm] Đã đến khu vực mới, chờ " .. waitTime .. " giây để load rương/trứng...")
                    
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
-- 5. XỬ LÝ NÚT BẤM VÀ PHÍM TẮT
-- ==========================================
local function toggleFarmLogic(forceStart)
    if forceStart == true then
        isFarming = true
    elseif forceStart == false then
        isFarming = false
    else
        isFarming = not isFarming
    end

    saveState(isFarming)

    if isFarming then
        toggleBtn.Text = "AUTO FARM: ON"
        toggleBtn.TextColor3 = Color3.fromRGB(70, 255, 70)
        uiStroke.Color = Color3.fromRGB(70, 255, 70)
        startFarmingLoop()
    else
        stopFarming()
    end
end

toggleBtn.MouseButton1Click:Connect(function() toggleFarmLogic() end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == toggleKey then
        toggleFarmLogic()
    end
end)

-- ==========================================
-- 6. TỰ ĐỘNG BẬT KHI CHẠY SCRIPT
-- ==========================================
task.spawn(function()
    task.wait(3) 
    print("[AutoFarm] Kích hoạt tự động bật Farm ngay khi chạy script!")
    
    toggleFarmLogic(true)
end)