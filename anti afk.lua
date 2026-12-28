-- =======================================================
-- BẢN ANTI AFK VIP PRO - SIÊU NHIỀU HIỆU ỨNG (RGB, PARTICLES)
-- =======================================================

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

-- Chống chạy đè Script nhiều lần
if getgenv().AntiAfk_VipGui then
    pcall(function() getgenv().AntiAfk_VipGui:Destroy() end)
end
if getgenv().AntiAfk_Connection then
    pcall(function() getgenv().AntiAfk_Connection:Disconnect() end)
end

-- Biến hệ thống
local isAntiAfkOn = false
local afkConnection = nil
local particles = {}

-- ================= 1. KHỞI TẠO GIAO DIỆN =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AntiAfkVipPro"
ScreenGui.ResetOnSpawn = false
getgenv().AntiAfk_VipGui = ScreenGui

local success, _ = pcall(function() ScreenGui.Parent = CoreGui end)
if not success then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Frame Chính
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 220)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -110)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true -- Để chứa các hạt particle không bay ra ngoài
MainFrame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = MainFrame

-- Viền RGB bao quanh Frame
local RGBStroke = Instance.new("UIStroke")
RGBStroke.Thickness = 2.5
RGBStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
RGBStroke.Parent = MainFrame

-- Tiêu đề
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Position = UDim2.new(0, 0, 0, 5)
Title.BackgroundTransparency = 1
Title.Text = "⚡ ANTI AFK VIP PRO ⚡"
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 18
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Parent = MainFrame

-- Trạng thái
local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, 0, 0, 30)
StatusText.Position = UDim2.new(0, 0, 0, 45)
StatusText.BackgroundTransparency = 1
StatusText.Text = "Trạng thái: ĐANG TẮT"
StatusText.Font = Enum.Font.GothamBold
StatusText.TextSize = 14
StatusText.TextColor3 = Color3.fromRGB(255, 80, 80)
StatusText.Parent = MainFrame

-- Nút Bật/Tắt
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 200, 0, 50)
ToggleBtn.Position = UDim2.new(0.5, -100, 0, 95)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
ToggleBtn.Text = "BẬT ANTI AFK"
ToggleBtn.Font = Enum.Font.GothamBlack
ToggleBtn.TextSize = 16
ToggleBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
ToggleBtn.Parent = MainFrame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 8)
BtnCorner.Parent = ToggleBtn

local BtnStroke = Instance.new("UIStroke")
BtnStroke.Thickness = 2
BtnStroke.Color = Color3.fromRGB(255, 80, 80)
BtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BtnStroke.Parent = ToggleBtn

-- Credit mờ ở dưới
local Credit = Instance.new("TextLabel")
Credit.Size = UDim2.new(1, 0, 0, 20)
Credit.Position = UDim2.new(0, 0, 1, -25)
Credit.BackgroundTransparency = 1
Credit.Text = "Bản quyền: Trợ lý siêu cấp VIP"
Credit.Font = Enum.Font.Gotham
Credit.TextSize = 11
Credit.TextColor3 = Color3.fromRGB(100, 100, 100)
Credit.Parent = MainFrame

-- Nút Tắt GUI (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -35, 0, 0)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
CloseBtn.Parent = MainFrame

-- ================= 2. HIỆU ỨNG VFX (SIÊU NHIỀU HIỆU ỨNG) =================

-- A. Hiệu ứng Particles bay lơ lửng trong GUI
local ParticleContainer = Instance.new("Frame")
ParticleContainer.Size = UDim2.new(1, 0, 1, 0)
ParticleContainer.BackgroundTransparency = 1
ParticleContainer.ZIndex = 0
ParticleContainer.Parent = MainFrame

local function createParticle()
    local p = Instance.new("Frame")
    local size = math.random(2, 6)
    p.Size = UDim2.new(0, size, 0, size)
    p.Position = UDim2.new(math.random(), 0, 1.1, 0) -- Bắt đầu từ dưới đáy
    p.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    p.BackgroundTransparency = math.random(40, 80) / 100
    p.BorderSizePixel = 0
    p.ZIndex = 0
    Instance.new("UICorner", p).CornerRadius = UDim.new(1, 0)
    p.Parent = ParticleContainer

    local speed = math.random(3, 7)
    local targetPos = UDim2.new(p.Position.X.Scale + (math.random(-10, 10)/100), 0, -0.2, 0) -- Bay chéo lên trên

    local tween = TweenService:Create(p, TweenInfo.new(speed, Enum.EasingStyle.Linear), {
        Position = targetPos,
        BackgroundTransparency = 1
    })
    
    tween:Play()
    tween.Completed:Connect(function() p:Destroy() end)
end

-- Vòng lặp RenderStepped cho các hiệu ứng RGB và nhịp thở
local hue = 0
local tickCount = 0
RunService.RenderStepped:Connect(function(dt)
    if not MainFrame.Parent then return end -- Dừng nếu GUI đã bị xóa
    
    -- 1. Viền RGB và Chữ RGB (Đổi màu liên tục)
    hue = hue + (dt * 0.2)
    if hue > 1 then hue = 0 end
    local rgbColor = Color3.fromHSV(hue, 0.8, 1)
    
    RGBStroke.Color = rgbColor
    Title.TextColor3 = rgbColor

    -- 2. Chữ "Breathing" (Phóng to thu nhỏ nhẹ)
    tickCount = tickCount + dt
    local scale = 1 + math.sin(tickCount * 3) * 0.05
    Title.UIScale = scale -- Yêu cầu tạo UIScale
    
    -- 3. Spawn Particles liên tục
    if math.random(1, 10) > 8 then
        createParticle()
    end
end)

local titleScale = Instance.new("UIScale")
titleScale.Parent = Title

-- ================= 3. LOGIC ANTI AFK =================

local function toggleAntiAfk()
    isAntiAfkOn = not isAntiAfkOn
    
    local targetColor
    local targetText
    
    if isAntiAfkOn then
        -- KÍCH HOẠT: Đổi sang Xanh lá
        targetColor = Color3.fromRGB(50, 255, 100)
        targetText = "ĐANG BẬT ANTI AFK"
        StatusText.Text = "Trạng thái: BẢO VỆ 24/7"
        StatusText.TextColor3 = targetColor
        
        -- Logic chống AFK xịn (Dùng Idled của LocalPlayer)
        getgenv().AntiAfk_Connection = LocalPlayer.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new()) -- Click chuột phải ảo để game nhận diện đang chơi
            -- Hoặc dùng cách spam phím di chuyển ngắn nếu ClickButton2 bị lỗi trên 1 số game
            -- VirtualUser:SetKeyDown("w") task.wait(0.1) VirtualUser:SetKeyUp("w")
        end)
    else
        -- TẮT: Đổi sang Đỏ
        targetColor = Color3.fromRGB(255, 80, 80)
        targetText = "BẬT ANTI AFK"
        StatusText.Text = "Trạng thái: ĐANG TẮT"
        StatusText.TextColor3 = targetColor
        
        -- Hủy kết nối chống AFK
        if getgenv().AntiAfk_Connection then
            getgenv().AntiAfk_Connection:Disconnect()
            getgenv().AntiAfk_Connection = nil
        end
    end
    
    -- Tween Animation cho nút (Làm mượt quá trình đổi màu)
    ToggleBtn.Text = targetText
    local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    TweenService:Create(ToggleBtn, tweenInfo, {TextColor3 = targetColor}):Play()
    TweenService:Create(BtnStroke, tweenInfo, {Color = targetColor}):Play()
end

-- ================= 4. SỰ KIỆN NÚT BẤM =================

ToggleBtn.MouseButton1Click:Connect(toggleAntiAfk)

-- Hiệu ứng Hover cho nút Đóng
CloseBtn.MouseEnter:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 50, 50), Rotation = 90}):Play()
end)
CloseBtn.MouseLeave:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(200, 200, 200), Rotation = 0}):Play()
end)

CloseBtn.MouseButton1Click:Connect(function()
    -- Dọn dẹp an toàn trước khi đóng
    if getgenv().AntiAfk_Connection then getgenv().AntiAfk_Connection:Disconnect() end
    ScreenGui:Destroy()
end)

-- Thông báo khi load xong
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "VIP PRO SCRIPT",
    Text = "Đã load thành công bản Anti AFK VIP!",
    Duration = 5,
})