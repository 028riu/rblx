-- BẢN NÂNG CẤP V3: TỐI ƯU HÓA, CHỐNG CHẠY ĐÈ VÀ GÁN PHÍM THÔNG MINH

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- [DỌN DẸP BẢN CŨ NẾU CHẠY NHIỀU LẦN ĐỂ TRÁNH LỖI BẬT/TẮT LIÊN TỤC]
if getgenv().TeleportGui_Instances then
    pcall(function() getgenv().TeleportGui_Instances:Destroy() end)
end
if getgenv().TeleportKey_Connection then
    pcall(function() getgenv().TeleportKey_Connection:Disconnect() end)
end

local LocalPlayer = Players.LocalPlayer
local targetName = ""
local delayTime = 1
local autoTeleporting = false
local visited = {} 
local toggleKey = nil
local isListeningForKey = false
local debounceToggle = false

-- ================= KHỞI TẠO GIAO DIỆN =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TeleportUpgradeGui_V3"
ScreenGui.ResetOnSpawn = false
getgenv().TeleportGui_Instances = ScreenGui -- Lưu lại để dọn dẹp cho lần chạy sau

-- Đưa GUI vào vị trí an toàn
local success, _ = pcall(function() ScreenGui.Parent = CoreGui end)
if not success then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 275)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -135)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "MENU TELEPORT (V3 - BẢN FIX)"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 15
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Nút đóng (X)
local BtnClose = Instance.new("TextButton")
BtnClose.Size = UDim2.new(0, 30, 0, 30)
BtnClose.Position = UDim2.new(1, -35, 0, 5)
BtnClose.Text = "X"
BtnClose.BackgroundTransparency = 1
BtnClose.TextColor3 = Color3.fromRGB(255, 80, 80)
BtnClose.Font = Enum.Font.GothamBold
BtnClose.TextSize = 18
BtnClose.Parent = MainFrame

local TxtTarget = Instance.new("TextBox")
TxtTarget.Size = UDim2.new(0.9, 0, 0, 35)
TxtTarget.Position = UDim2.new(0.05, 0, 0, 45)
TxtTarget.PlaceholderText = "Nhập tên vật cần tele..."
TxtTarget.Text = ""
TxtTarget.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
TxtTarget.TextColor3 = Color3.fromRGB(255, 255, 255)
TxtTarget.Font = Enum.Font.Gotham
TxtTarget.TextSize = 14
TxtTarget.ClearTextOnFocus = false
TxtTarget.Parent = MainFrame
Instance.new("UICorner", TxtTarget).CornerRadius = UDim.new(0, 6)

local BtnTele = Instance.new("TextButton")
BtnTele.Size = UDim2.new(0.9, 0, 0, 35)
BtnTele.Position = UDim2.new(0.05, 0, 0, 90)
BtnTele.Text = "Bay đến vật gần nhất (1 lần)"
BtnTele.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
BtnTele.TextColor3 = Color3.fromRGB(255, 255, 255)
BtnTele.Font = Enum.Font.GothamBold
BtnTele.TextSize = 14
BtnTele.Parent = MainFrame
Instance.new("UICorner", BtnTele).CornerRadius = UDim.new(0, 6)

local TxtDelay = Instance.new("TextBox")
TxtDelay.Size = UDim2.new(0.9, 0, 0, 35)
TxtDelay.Position = UDim2.new(0.05, 0, 0, 135)
TxtDelay.PlaceholderText = "Số giây dừng (VD: 1.5)"
TxtDelay.Text = "1"
TxtDelay.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
TxtDelay.TextColor3 = Color3.fromRGB(255, 255, 255)
TxtDelay.Font = Enum.Font.Gotham
TxtDelay.TextSize = 14
TxtDelay.ClearTextOnFocus = false
TxtDelay.Parent = MainFrame
Instance.new("UICorner", TxtDelay).CornerRadius = UDim.new(0, 6)

local BtnAuto = Instance.new("TextButton")
BtnAuto.Size = UDim2.new(0.9, 0, 0, 40)
BtnAuto.Position = UDim2.new(0.05, 0, 0, 180)
BtnAuto.Text = "AUTO TELE: TẮT"
BtnAuto.BackgroundColor3 = Color3.fromRGB(215, 60, 60)
BtnAuto.TextColor3 = Color3.fromRGB(255, 255, 255)
BtnAuto.Font = Enum.Font.GothamBold
BtnAuto.TextSize = 14
BtnAuto.Parent = MainFrame
Instance.new("UICorner", BtnAuto).CornerRadius = UDim.new(0, 6)

-- NÚT GÁN PHÍM THÔNG MINH (Thay thế cho TextBox cũ)
local BtnBindKey = Instance.new("TextButton")
BtnBindKey.Size = UDim2.new(0.9, 0, 0, 35)
BtnBindKey.Position = UDim2.new(0.05, 0, 0, 230)
BtnBindKey.Text = "Phím Tắt: Chưa cài (Nhấn để gán)"
BtnBindKey.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
BtnBindKey.TextColor3 = Color3.fromRGB(255, 255, 255)
BtnBindKey.Font = Enum.Font.GothamBold
BtnBindKey.TextSize = 13
BtnBindKey.Parent = MainFrame
Instance.new("UICorner", BtnBindKey).CornerRadius = UDim.new(0, 6)

-- ================= CÁC HÀM XỬ LÝ LOGIC =================

local function getClosest()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local hrp = char.HumanoidRootPart
    local closestDist = math.huge
    local closestObj = nil

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj.Name == targetName then
            local pos = nil
            if obj:IsA("BasePart") then pos = obj.Position
            elseif obj:IsA("Model") and obj.PrimaryPart then pos = obj.PrimaryPart.Position end

            if pos and not visited[obj] then
                local dist = (pos - hrp.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closestObj = obj
                end
            end
        end
    end
    return closestObj
end

local function teleportTo(obj)
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") and obj then
        local targetCFrame = nil
        if obj:IsA("BasePart") then targetCFrame = obj.CFrame
        elseif obj:IsA("Model") and obj.PrimaryPart then targetCFrame = obj.PrimaryPart.CFrame end
        
        if targetCFrame then
            char.HumanoidRootPart.CFrame = targetCFrame
            visited[obj] = true
        end
    end
end

-- Hàm Bật/Tắt chính
local function toggleAutoTele()
    -- Thêm bộ chống nháy phím (Debounce), chống Spam dội phím
    if debounceToggle then return end
    debounceToggle = true
    task.delay(0.2, function() debounceToggle = false end)

    autoTeleporting = not autoTeleporting
    if autoTeleporting then
        BtnAuto.Text = "AUTO TELE: ĐANG BẬT"
        BtnAuto.BackgroundColor3 = Color3.fromRGB(60, 215, 60)
        targetName = TxtTarget.Text
        delayTime = tonumber(TxtDelay.Text) or 1
        visited = {}
        
        task.spawn(function()
            while autoTeleporting do
                local obj = getClosest()
                if obj then
                    teleportTo(obj)
                else
                    visited = {} -- Hết mục tiêu, xoá danh sách để farm lại từ đầu
                end
                
                -- Thời gian Delay cho vòng lặp
                if delayTime <= 0.015 then
                    RunService.Heartbeat:Wait()
                else
                    task.wait(delayTime)
                end
            end
        end)
    else
        BtnAuto.Text = "AUTO TELE: TẮT"
        BtnAuto.BackgroundColor3 = Color3.fromRGB(215, 60, 60)
    end
end

-- ================= SỰ KIỆN (EVENTS) =================

TxtTarget.FocusLost:Connect(function() targetName = TxtTarget.Text; visited = {} end)
TxtDelay.FocusLost:Connect(function() 
    local num = tonumber(TxtDelay.Text)
    if num then delayTime = num else TxtDelay.Text = tostring(delayTime) end
end)

BtnTele.MouseButton1Click:Connect(function()
    targetName = TxtTarget.Text
    local obj = getClosest()
    if obj then teleportTo(obj) else visited = {} obj = getClosest() if obj then teleportTo(obj) end end
end)

BtnAuto.MouseButton1Click:Connect(toggleAutoTele)

-- Kích hoạt chế độ gán phím thông minh
BtnBindKey.MouseButton1Click:Connect(function()
    isListeningForKey = true
    BtnBindKey.Text = "... Đang chờ bạn nhấn 1 phím ..."
    BtnBindKey.BackgroundColor3 = Color3.fromRGB(150, 150, 0)
end)

-- Bắt sự kiện bàn phím (Được lưu vào biến Global để dọn dẹp chống đè)
getgenv().TeleportKey_Connection = UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    -- 1. Nếu đang chờ gán phím, bắt mọi phím được nhấn
    if isListeningForKey and input.UserInputType == Enum.UserInputType.Keyboard then
        toggleKey = input.KeyCode
        isListeningForKey = false
        BtnBindKey.Text = "Phím Tắt: " .. toggleKey.Name
        BtnBindKey.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
        task.wait(0.5)
        BtnBindKey.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        return -- Dừng lại ở đây để lúc gán phím không vô tình bật Auto luôn
    end
    
    -- 2. Nếu đang gõ phím vào ô chat (gameProcessedEvent) thì bỏ qua
    if gameProcessedEvent or isListeningForKey then return end
    
    -- 3. Kiểm tra xem phím vừa nhấn có khớp với phím đã gán không
    if toggleKey and input.KeyCode == toggleKey then
        toggleAutoTele()
    end
end)

-- Xóa hẳn Script & Sự kiện khi đóng Menu
BtnClose.MouseButton1Click:Connect(function()
    autoTeleporting = false
    if getgenv().TeleportKey_Connection then getgenv().TeleportKey_Connection:Disconnect() end
    ScreenGui:Destroy()
end)