local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local guiName = "GemEdgeAutoFarm_GUI"

-- ==========================================
-- 1. TỰ ĐỘNG XÓA GUI CŨ NẾU UPDATE/CHẠY LẠI
-- ==========================================
local guiParent
local success = pcall(function()
    guiParent = CoreGui
end)

if not success or not guiParent then
    guiParent = player:WaitForChild("PlayerGui")
end

if guiParent:FindFirstChild(guiName) then
    guiParent[guiName]:Destroy()
    print("Đã xóa GUI cũ và cập nhật bản mới!")
end

-- ==========================================
-- 2. TẠO GIAO DIỆN (GUI)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = guiName
screenGui.ResetOnSpawn = false 
screenGui.Parent = guiParent

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 200, 0, 50)
toggleButton.Position = UDim2.new(0.5, -100, 0.8, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(255, 75, 75) -- Đỏ
toggleButton.Text = "Bring GemEdge: OFF"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 16
toggleButton.Active = true

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = toggleButton

toggleButton.Parent = screenGui

-- ==========================================
-- 3. TÍNH NĂNG KÉO THẢ (DRAGGABLE)
-- ==========================================
local dragging = false
local dragInput, mousePos, framePos

toggleButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        mousePos = input.Position
        framePos = toggleButton.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

toggleButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - mousePos
        toggleButton.Position = UDim2.new(framePos.X.Scale, framePos.X.Offset + delta.X, framePos.Y.Scale, framePos.Y.Offset + delta.Y)
    end
end)

-- ==========================================
-- 4. LOGIC HÚT VẬT THỂ VÀO NGƯỜI
-- ==========================================
local isAutoBringing = false

local function bringGemEdge()
    local character = player.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "GemEdge" and obj:IsA("BasePart") then
            obj.CanCollide = false
            obj.CFrame = rootPart.CFrame
        end
    end
end

-- ==========================================
-- 5. NÚT BẬT / TẮT
-- ==========================================
toggleButton.MouseButton1Click:Connect(function()
    isAutoBringing = not isAutoBringing 
    
    if isAutoBringing then
        toggleButton.Text = "Bring GemEdge: ON"
        toggleButton.BackgroundColor3 = Color3.fromRGB(75, 255, 75) -- Xanh
    else
        toggleButton.Text = "Bring GemEdge: OFF"
        toggleButton.BackgroundColor3 = Color3.fromRGB(255, 75, 75) -- Đỏ
    end
end)

-- ==========================================
-- 6. VÒNG LẶP LIÊN TỤC (1 GIÂY / LẦN)
-- ==========================================
task.spawn(function()
    while true do
        if isAutoBringing then
            bringGemEdge()
        end
        task.wait(1) -- Đã chỉnh thành 1 giây
    end
end)