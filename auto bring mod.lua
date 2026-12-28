-- BIẾN CÀI ĐẶT
local isBringOn = false
local isDeleteTorsoOn = false
local BringRadius = 80 -- Mặc định là 80
local YOffset = 8
local isFakeOff = false

local Player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- ================= CƠ CHẾ TẠO GUI HIỆN ĐẠI =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoBringPremium"
ScreenGui.ResetOnSpawn = false

-- Bypass CoreGui để tránh bị phát hiện hoặc lỗi
local success, err = pcall(function()
    ScreenGui.Parent = game:GetService("CoreGui")
end)
if not success then
    ScreenGui.Parent = Player:WaitForChild("PlayerGui")
end

-- Main Frame (Khung chính)
local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.Position = UDim2.new(0.5, -135, 0.2, 0)
MainFrame.Size = UDim2.new(0, 270, 0, 310)
MainFrame.Active = true
MainFrame.Draggable = true

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Parent = MainFrame
MainStroke.Color = Color3.fromRGB(60, 60, 70)
MainStroke.Thickness = 1.5

-- Bóng đổ (Drop Shadow)
local Shadow = Instance.new("ImageLabel")
Shadow.Parent = MainFrame
Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
Shadow.Position = UDim2.new(0.5, 0, 0.5, 2)
Shadow.Size = UDim2.new(1, 20, 1, 20)
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://1316930010"
Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
Shadow.ImageTransparency = 0.6
Shadow.ZIndex = -1

-- Tiêu đề (Cầu Vồng)
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Font = Enum.Font.GothamBlack
Title.Text = "AUTO BRING PREMIUM"
Title.TextSize = 16
Title.BackgroundTransparency = 1

-- Hiệu ứng chữ cầu vồng
task.spawn(function()
    local hue = 0
    RunService.RenderStepped:Connect(function(dt)
        hue = (hue + dt * 0.2) % 1
        Title.TextColor3 = Color3.fromHSV(hue, 0.8, 1)
    end)
end)

-- Nút chung (Template)
local function CreateButton(text, yPos)
    local Btn = Instance.new("TextButton")
    Btn.Parent = MainFrame
    Btn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    Btn.Position = UDim2.new(0.08, 0, 0, yPos)
    Btn.Size = UDim2.new(0.84, 0, 0, 38)
    Btn.Font = Enum.Font.GothamBold
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 14
    Btn.AutoButtonColor = false

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Btn
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Parent = Btn
    Stroke.Color = Color3.fromRGB(40, 40, 40)
    Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    return Btn
end

local ToggleBringBtn = CreateButton("Bring Mobs: TẮT", 45)
local ToggleTorsoBtn = CreateButton("Xóa Upper Torso: TẮT", 90)

-- Hàm tạo hiệu ứng Gradient Cầu Vồng cho thanh trượt
local function ApplyRainbowGradient(instance)
    local UIGradient = Instance.new("UIGradient")
    UIGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 127, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(139, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
    })
    UIGradient.Parent = instance

    task.spawn(function()
        local offset = 0
        RunService.RenderStepped:Connect(function(dt)
            offset = offset + (dt * 0.3)
            if offset > 1 then offset = 0 end
            UIGradient.Offset = Vector2.new(offset, 0)
        end)
    end)
end

-- ================= TẠO THANH KÉO (CÓ BOX NHẬP SỐ) =================
local function CreateSlider(name, yPos, min, max, default, callback)
    local currentVal = default

    local Frame = Instance.new("Frame", MainFrame)
    Frame.Position = UDim2.new(0.08, 0, 0, yPos)
    Frame.Size = UDim2.new(0.84, 0, 0, 50)
    Frame.BackgroundTransparency = 1

    -- Nhãn Tên
    local Label = Instance.new("TextLabel", Frame)
    Label.Size = UDim2.new(0.65, 0, 0.4, 0)
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.GothamSemibold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left

    -- Ô Nhập Số (TextBox)
    local InputBox = Instance.new("TextBox", Frame)
    InputBox.Position = UDim2.new(0.7, 0, 0, 0)
    InputBox.Size = UDim2.new(0.3, 0, 0.4, 0)
    InputBox.Text = tostring(default)
    InputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    InputBox.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    InputBox.Font = Enum.Font.GothamBold
    InputBox.TextSize = 12
    InputBox.ClearTextOnFocus = false
    
    Instance.new("UICorner", InputBox).CornerRadius = UDim.new(0, 4)
    Instance.new("UIStroke", InputBox).Color = Color3.fromRGB(60, 60, 70)

    -- Khung nền của thanh kéo (Track)
    local Track = Instance.new("Frame", Frame)
    Track.Position = UDim2.new(0, 0, 0.65, 0)
    Track.Size = UDim2.new(1, 0, 0, 8)
    Track.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)
    Instance.new("UIStroke", Track).Color = Color3.fromRGB(20, 20, 20)

    -- Phần màu lấp đầy (Fill - Cầu Vồng)
    local Fill = Instance.new("Frame", Track)
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)
    ApplyRainbowGradient(Fill)

    -- Cái Hạt (Knob)
    local Knob = Instance.new("TextButton", Fill)
    Knob.Text = ""
    Knob.Size = UDim2.new(0, 18, 0, 18)
    Knob.AnchorPoint = Vector2.new(0.5, 0.5)
    Knob.Position = UDim2.new(1, 0, 0.5, 0)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)
    
    local KnobStroke = Instance.new("UIStroke", Knob)
    KnobStroke.Color = Color3.fromRGB(100, 100, 100)
    KnobStroke.Thickness = 2

    -- Logic Kéo hạt
    local dragging = false

    Knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            TweenService:Create(Knob, TweenInfo.new(0.2), {Size = UDim2.new(0, 22, 0, 22)}):Play()
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            TweenService:Create(Knob, TweenInfo.new(0.2), {Size = UDim2.new(0, 18, 0, 18)}):Play()
        end
    end)

    -- Xử lý di chuyển bằng chuột
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local mousePos = input.Position.X
            local trackPos = Track.AbsolutePosition.X
            local trackSize = Track.AbsoluteSize.X
            
            local relX = math.clamp((mousePos - trackPos) / trackSize, 0, 1)
            currentVal = math.floor(min + (max - min) * relX)
            
            Fill.Size = UDim2.new(relX, 0, 1, 0)
            InputBox.Text = tostring(currentVal)
            callback(currentVal)
        end
    end)

    -- Xử lý khi nhập số vào TextBox
    InputBox.FocusLost:Connect(function(enterPressed)
        local num = tonumber(InputBox.Text)
        if num then
            -- Nếu nhập đúng là số, kẹp giá trị giữa min và max
            currentVal = math.clamp(math.floor(num), min, max)
        end
        
        -- Cập nhật lại UI và chạy callback
        local relX = (currentVal - min) / (max - min)
        TweenService:Create(Fill, TweenInfo.new(0.2), {Size = UDim2.new(relX, 0, 1, 0)}):Play()
        InputBox.Text = tostring(currentVal)
        callback(currentVal)
    end)
end

-- ================= KHỞI TẠO THANH KÉO =================
CreateSlider("Bán Kính", 140, 10, 500, BringRadius, function(val)
    BringRadius = val
    if VisualRing then
        VisualRing.Radius = BringRadius
        VisualRing.InnerRadius = BringRadius - 0.8
    end
end)

CreateSlider("Độ cao Y", 200, -50, 50, YOffset, function(val)
    YOffset = val
end)

-- ================= CHỨC NĂNG CHÍNH =================

-- Tạo vòng tròn hiển thị bán kính
local VisualRing = Instance.new("CylinderHandleAdornment")
VisualRing.Height = 0.05
VisualRing.Color3 = Color3.fromRGB(50, 255, 50)
VisualRing.Transparency = 0.2
VisualRing.CFrame = CFrame.Angles(math.rad(90), 0, 0)
VisualRing.Radius = BringRadius
VisualRing.InnerRadius = BringRadius - 0.8
VisualRing.Visible = false
VisualRing.ZIndex = 10
pcall(function() VisualRing.Parent = game:GetService("CoreGui") end)

-- Nút Bring
ToggleBringBtn.MouseButton1Click:Connect(function()
    isBringOn = not isBringOn
    if isBringOn then
        ToggleBringBtn.Text = "Bring Mobs: BẬT"
        ToggleBringBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        VisualRing.Visible = true
    else
        ToggleBringBtn.Text = "Bring Mobs: TẮT"
        ToggleBringBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        VisualRing.Visible = false
    end
end)

-- Nút Torso
ToggleTorsoBtn.MouseButton1Click:Connect(function()
    isDeleteTorsoOn = not isDeleteTorsoOn
    if isDeleteTorsoOn then
        ToggleTorsoBtn.Text = "Xóa Upper Torso: BẬT"
        ToggleTorsoBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
    else
        ToggleTorsoBtn.Text = "Xóa Upper Torso: TẮT"
        ToggleTorsoBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    end
end)

-- Logic Xóa Upper Torso
task.spawn(function()
    while task.wait(0.5) do
        if isDeleteTorsoOn then
            local Character = Player.Character
            if Character and Character:FindFirstChild("HumanoidRootPart") then
                local MyHRP = Character.HumanoidRootPart
                local EnemiesFolder = workspace:FindFirstChild("Enemies")
                
                if EnemiesFolder then
                    for _, Mob in ipairs(EnemiesFolder:GetChildren()) do
                        local MobHRP = Mob:FindFirstChild("HumanoidRootPart")
                        if MobHRP then
                            local Distance = (MobHRP.Position - MyHRP.Position).Magnitude
                            if Distance <= BringRadius then
                                local torso1 = Mob:FindFirstChild("Upper Torso")
                                local torso2 = Mob:FindFirstChild("UpperTorso")
                                if torso1 then torso1:Destroy() end
                                if torso2 then torso2:Destroy() end
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- Logic Fake Off (Chống kẹt quái)
task.spawn(function()
    while task.wait(1) do
        if isBringOn then
            isFakeOff = true
            task.wait(0.1)
            isFakeOff = false
        end
    end
end)

-- Logic Gom Quái & Vòng Bo
RunService.Heartbeat:Connect(function()
    local Character = Player.Character
    if not Character or not Character:FindFirstChild("HumanoidRootPart") then return end
    
    local MyHRP = Character.HumanoidRootPart
    
    if VisualRing.Visible then
        VisualRing.Adornee = MyHRP
    end

    if not isBringOn or isFakeOff then return end
    if Character.Humanoid.Health <= 0 then return end

    local TargetPosition = MyHRP.CFrame * CFrame.new(0, YOffset, 0)
    local EnemiesFolder = workspace:FindFirstChild("Enemies")
    
    if EnemiesFolder then
        for _, Mob in ipairs(EnemiesFolder:GetChildren()) do
            local MobHRP = Mob:FindFirstChild("HumanoidRootPart")
            local MobHumanoid = Mob:FindFirstChild("Humanoid")
            
            if MobHRP and MobHumanoid and MobHumanoid.Health > 0 then
                local Distance = (MobHRP.Position - MyHRP.Position).Magnitude
                if Distance <= BringRadius then
                    MobHRP.CFrame = TargetPosition
                    MobHRP.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    MobHRP.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                    MobHRP.CanCollide = false
                end
            end
        end
    end
end)