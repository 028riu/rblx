-- Lấy các dịch vụ cần thiết trong Roblox
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- ==========================================
-- [1] BẢNG CÀI ĐẶT (SETTINGS)
-- ==========================================
local Settings = {
    Aimbot = false,
    ShowFOV = true,
    FOVRadius = 250,
    SmoothAim = false,
    Smoothness = 0.2, -- Từ 0.01 (chậm) đến 1 (tức thì)
    TargetAnything = true, -- true = mọi vật di chuyển, false = chỉ người chơi
    ScanRadius = 1000,
    MinVelocity = 1,
    ESP = false,
    ExpandHead = false,
    HeadSize = 5
}

-- ==========================================
-- [2] TẠO GUI ĐIỀU KHIỂN (FULL MENU)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AimbotProGUI"
screenGui.ResetOnSpawn = false

local success, _ = pcall(function() screenGui.Parent = game:GetService("CoreGui") end)
if not success then screenGui.Parent = player:WaitForChild("PlayerGui") end

-- Khung chính của Menu
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 350)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -175)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true -- Cho phép kéo thả GUI
mainFrame.Parent = screenGui

local uiCornerMain = Instance.new("UICorner")
uiCornerMain.CornerRadius = UDim.new(0, 8)
uiCornerMain.Parent = mainFrame

-- Tiêu đề
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
title.Text = " 🎯 AIMBOT PRO - FULL VERSION"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = mainFrame

local uiCornerTitle = Instance.new("UICorner")
uiCornerTitle.CornerRadius = UDim.new(0, 8)
uiCornerTitle.Parent = title

local noteLabel = Instance.new("TextLabel")
noteLabel.Size = UDim2.new(1, 0, 0, 20)
noteLabel.Position = UDim2.new(0, 0, 0, 40)
noteLabel.BackgroundTransparency = 1
noteLabel.Text = "Ẩn/Hiện Menu: Right Shift | Bật/Tắt Aimbot: F"
noteLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
noteLabel.Font = Enum.Font.Gotham
noteLabel.TextSize = 11
noteLabel.Parent = mainFrame

-- Khu vực chứa các nút chức năng
local container = Instance.new("ScrollingFrame")
container.Size = UDim2.new(1, -20, 1, -70)
container.Position = UDim2.new(0, 10, 0, 65)
container.BackgroundTransparency = 1
container.ScrollBarThickness = 4
container.Parent = mainFrame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 10)
uiListLayout.Parent = container

-- Hàm tạo Nút Toggle (Bật/Tắt)
local function createToggle(name, text, settingKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.BackgroundTransparency = 1
    frame.Parent = container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.3, 0, 0.8, 0)
    btn.Position = UDim2.new(0.7, 0, 0.1, 0)
    btn.Text = Settings[settingKey] and "BẬT" or "TẮT"
    btn.BackgroundColor3 = Settings[settingKey] and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = frame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        btn.Text = Settings[settingKey] and "BẬT" or "TẮT"
        btn.BackgroundColor3 = Settings[settingKey] and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    end)
    
    return btn
end

-- Hàm tạo Ô Nhập Số (TextBox)
local function createInput(name, text, settingKey, isFloat)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.BackgroundTransparency = 1
    frame.Parent = container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.3, 0, 0.8, 0)
    box.Position = UDim2.new(0.7, 0, 0.1, 0)
    box.Text = tostring(Settings[settingKey])
    box.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.Parent = frame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = box
    
    box.FocusLost:Connect(function()
        local val = tonumber(box.Text)
        if val then
            Settings[settingKey] = val
        else
            box.Text = tostring(Settings[settingKey]) -- Phục hồi nếu nhập sai
        end
    end)
end

-- Thêm các nút điều khiển vào Menu
local aimbotBtn = createToggle("AimbotToggle", "Bật Aimbot (Phím F)", "Aimbot")
createToggle("ShowFOV", "Hiển Thị Vòng FOV", "ShowFOV")
createToggle("TargetAny", "Ngắm Mọi Vật Di Chuyển\n(Tắt = Chỉ ngắm người)", "TargetAnything")
createToggle("SmoothAim", "Sử Dụng Khóa Mượt (Smooth)", "SmoothAim")
createToggle("ESP", "Bật ESP (Nhìn Xuyên Tường)", "ESP")
createToggle("ExpandHead", "Ép To Tất Cả Đầu (Hitbox)", "ExpandHead")
createInput("HeadSize", "Kích Thước Đầu:", "HeadSize", false)
createInput("FOVRadius", "Kích Thước Vòng FOV:", "FOVRadius", false)
createInput("Smoothness", "Độ Mượt (0.01 - 1.0):", "Smoothness", true)

-- ==========================================
-- [3] TẠO VÒNG TRÒN FOV (VIỀN XANH LÁ)
-- ==========================================
local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = screenGui

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(0.5, 0)
fovCorner.Parent = fovCircle

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(0, 255, 0)
fovStroke.Thickness = 1.5
fovStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
fovStroke.Parent = fovCircle

-- ==========================================
-- [4] LẮNG NGHE PHÍM TẮT (F và Right Shift)
-- ==========================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end 
    
    -- Phím F để bật/tắt Aimbot nhanh
    if input.KeyCode == Enum.KeyCode.F then
        Settings.Aimbot = not Settings.Aimbot
        aimbotBtn.Text = Settings.Aimbot and "BẬT" or "TẮT"
        aimbotBtn.BackgroundColor3 = Settings.Aimbot and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    end
    
    -- Phím Right Shift để ẩn/hiện Menu GUI
    if input.KeyCode == Enum.KeyCode.RightShift then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

-- ==========================================
-- [5] HÀM TÌM MỤC TIÊU GẦN NHẤT (THEO CHẾ ĐỘ)
-- ==========================================
local function getClosestTarget()
    local closestPart = nil
    local shortestDistance3D = math.huge
    local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    
    if Settings.TargetAnything then
        -- [CHẾ ĐỘ 1] Ngắm mọi vật thể di chuyển (Đồ vật, Part, Xe cộ, v.v...)
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        if player.Character then
            params.FilterDescendantsInstances = {player.Character}
        end

        local partsNearby = Workspace:GetPartBoundsInRadius(camera.CFrame.Position, Settings.ScanRadius, params)
        for _, part in ipairs(partsNearby) do
            if part:IsA("BasePart") and part.AssemblyLinearVelocity.Magnitude >= Settings.MinVelocity then
                local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    if dist2D <= Settings.FOVRadius then
                        local dist3D = (camera.CFrame.Position - part.Position).Magnitude
                        if dist3D < shortestDistance3D then
                            shortestDistance3D = dist3D
                            closestPart = part
                        end
                    end
                end
            end
        end
    else
        -- [CHẾ ĐỘ 2] Chỉ ngắm vào Người chơi (Head/Torso)
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            if otherPlayer ~= player and otherPlayer.Character then
                local character = otherPlayer.Character
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local targetBodyPart = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
                
                if humanoid and humanoid.Health > 0 and targetBodyPart then
                    local screenPos, onScreen = camera:WorldToViewportPoint(targetBodyPart.Position)
                    if onScreen then
                        local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        if dist2D <= Settings.FOVRadius then
                            local dist3D = (camera.CFrame.Position - targetBodyPart.Position).Magnitude
                            if dist3D < shortestDistance3D then
                                shortestDistance3D = dist3D
                                closestPart = targetBodyPart
                            end
                        end
                    end
                end
            end
        end
    end
    
    return closestPart
end

-- ==========================================
-- [6] VÒNG LẶP RENDER (CẬP NHẬT GIAO DIỆN & AIM)
-- ==========================================
RunService.RenderStepped:Connect(function()
    -- 1. Cập nhật FOV GUI
    if Settings.ShowFOV then
        fovCircle.Visible = true
        fovCircle.Size = UDim2.new(0, Settings.FOVRadius * 2, 0, Settings.FOVRadius * 2)
    else
        fovCircle.Visible = false
    end
    
    -- 2. Thực hiện Aimbot
    if Settings.Aimbot then
        local targetPart = getClosestTarget()
        
        if targetPart then
            local targetCFrame = CFrame.new(camera.CFrame.Position, targetPart.Position)
            
            if Settings.SmoothAim then
                -- Nếu bật khóa mượt, camera sẽ di chuyển từ từ vào mục tiêu (Lerp)
                camera.CFrame = camera.CFrame:Lerp(targetCFrame, Settings.Smoothness)
            else
                -- Nếu không bật khóa mượt, camera khóa tức thì (Snap)
                camera.CFrame = targetCFrame
            end
        end
    end
end)

-- ==========================================
-- [7] VÒNG LẶP XỬ LÝ ESP VÀ HITBOX (HEAD)
-- ==========================================
-- Chạy độc lập bằng Heartbeat để không làm lag camera
RunService.Heartbeat:Connect(function()
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character then
            local char = otherPlayer.Character
            
            -- 1. Xử lý ESP (Highlight - Nhìn xuyên tường)
            local esp = char:FindFirstChild("ESPHighlight")
            if Settings.ESP then
                if not esp then
                    esp = Instance.new("Highlight")
                    esp.Name = "ESPHighlight"
                    esp.FillColor = Color3.fromRGB(255, 0, 0) -- Đổ màu đỏ
                    esp.OutlineColor = Color3.fromRGB(255, 255, 255)
                    esp.FillTransparency = 0.5
                    esp.Parent = char
                end
            else
                if esp then esp:Destroy() end
            end

            -- 2. Xử lý Ép To Đầu (Head Expander)
            local head = char:FindFirstChild("Head") or char:FindFirstChild("head")
            if head and head:IsA("BasePart") then
                if Settings.ExpandHead then
                    -- Ép kích thước đầu to lên theo thông số
                    head.Size = Vector3.new(Settings.HeadSize, Settings.HeadSize, Settings.HeadSize)
                    head.Transparency = 0.6 -- Làm mờ để không cản trở tầm nhìn của bạn
                    head.CanCollide = false -- Tắt va chạm vật lý để đối phương không bị kẹt vào tường
                    head.Massless = true    -- Tắt trọng lượng để nhân vật họ không bị bay loạn xạ
                end
            end
        end
    end
end)