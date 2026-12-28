local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- ==========================================
-- 1. XÁC ĐỊNH NƠI CHỨA GUI 
-- ==========================================
local guiParent
local success = pcall(function()
    guiParent = CoreGui
end)

if not success or not guiParent then
    guiParent = player:WaitForChild("PlayerGui")
end

if guiParent:FindFirstChild("AutoDropGui") then
    guiParent.AutoDropGui:Destroy()
end

-- ==========================================
-- 2. TẠO GUI
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoDropGui"
screenGui.ResetOnSpawn = false 
screenGui.Parent = guiParent

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 200, 0, 50)
toggleButton.Position = UDim2.new(0.5, -100, 0.85, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(255, 75, 75)
toggleButton.Text = "Auto Drop: OFF"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 18

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = toggleButton

toggleButton.Parent = screenGui

-- ==========================================
-- 3. LOGIC HÚT VÀ THẢ VẬT THỂ
-- ==========================================
local isAutoDropping = false

local function dropPrimaryObjectsOnHead()
    local character = player.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    -- Quét tất cả vật thể
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "Primary" and obj:IsA("BasePart") then
            -- Tắt neo để vật thể có thể rớt xuống (chịu tác động của trọng lực)
            obj.Anchored = false 
            
            -- Tạo một độ lệch ngẫu nhiên để các vật thể không bị dính chặt vào chung 1 tọa độ
            local randomX = math.random(-3, 3)
            local randomZ = math.random(-3, 3)
            local heightY = math.random(15, 25) -- Chiều cao rơi (từ 15 đến 25 stud trên đầu)
            
            -- Dịch chuyển vật thể lên trên đầu nhân vật
            obj.CFrame = rootPart.CFrame + Vector3.new(randomX, heightY, randomZ)
        end
    end
end

-- ==========================================
-- 4. BẤM NÚT BẬT/TẮT
-- ==========================================
toggleButton.MouseButton1Click:Connect(function()
    isAutoDropping = not isAutoDropping 
    
    if isAutoDropping then
        toggleButton.Text = "Auto Drop: ON"
        toggleButton.BackgroundColor3 = Color3.fromRGB(75, 255, 75) -- Xanh
    else
        toggleButton.Text = "Auto Drop: OFF"
        toggleButton.BackgroundColor3 = Color3.fromRGB(255, 75, 75) -- Đỏ
    end
end)

-- ==========================================
-- 5. VÒNG LẶP TỰ ĐỘNG
-- ==========================================
task.spawn(function()
    while true do
        if isAutoDropping then
            dropPrimaryObjectsOnHead()
        end
        -- Dừng 1 giây để có thời gian nhìn thấy vật thể rơi xuống
        task.wait(1)
    end
end)