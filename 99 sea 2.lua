local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Danh sách tên các vật phẩm cần tìm và dịch chuyển
local targetItems = {
    ["BrokenCrate2"] = true,
    ["Stool"] = true,
    ["CarBattery"] = true,
    ["ScrapMetal"] = true,
    ["Metal"] = true,
    ["Biscuits"] = true,
    ["GasCan2"] = true,
    ["GasCan1"] = true,
    ["Propellor"] = true,
    ["Potato2"] = true,
    ["Root"] = true
}

-- ==========================================
-- TẠO GIAO DIỆN (GUI)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoTeleportGUI"
screenGui.ResetOnSpawn = false

-- Cố gắng đưa GUI vào CoreGui (tránh bị xóa), nếu không thì cho vào PlayerGui
local success, err = pcall(function()
    screenGui.Parent = game:GetService("CoreGui")
end)
if not success then
    screenGui.Parent = player:WaitForChild("PlayerGui")
end

-- Khung chính
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 200, 0, 100)
mainFrame.Position = UDim2.new(0.5, -100, 0.8, -50) -- Đặt ở cạnh dưới màn hình
mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true -- Cho phép kéo thả khung
mainFrame.Parent = screenGui

-- Tiêu đề
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 16
title.Text = "Auto Teleport Items"
title.BorderSizePixel = 0
title.Parent = mainFrame

-- Nút Bật/Tắt
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 120, 0, 40)
toggleBtn.Position = UDim2.new(0.5, -60, 0.5, 5)
toggleBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0) -- Màu đỏ (OFF)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.SourceSansBold
toggleBtn.TextSize = 20
toggleBtn.Text = "OFF"
toggleBtn.Parent = mainFrame

-- ==========================================
-- HÀM DỊCH CHUYỂN
-- ==========================================
local function teleportItemsToMe()
    local character = player.Character or player.CharacterAdded:Wait()
    local rootPart = character:FindFirstChild("HumanoidRootPart")

    if not rootPart then return end

    local itemsFound = 0

    for _, obj in pairs(workspace:GetDescendants()) do
        if targetItems[obj.Name] then
            local randomOffset = CFrame.new(
                math.random(-5, 5), 
                math.random(0, 3), 
                math.random(-5, 5)
            )
            local targetCFrame = rootPart.CFrame * randomOffset

            if obj:IsA("BasePart") then
                obj.CFrame = targetCFrame
                itemsFound = itemsFound + 1
            elseif obj:IsA("Model") then
                if obj.PrimaryPart then
                    obj:SetPrimaryPartCFrame(targetCFrame)
                    itemsFound = itemsFound + 1
                else
                    local firstPart = obj:FindFirstChildWhichIsA("BasePart")
                    if firstPart then
                        obj:MoveTo(targetCFrame.Position)
                        itemsFound = itemsFound + 1
                    end
                end
            end
        end
    end
    
    if itemsFound > 0 then
        print("Đã gom " .. itemsFound .. " vật phẩm.")
    end
end

-- ==========================================
-- LOGIC BẬT/TẮT NÚT
-- ==========================================
local isAutoOn = false

toggleBtn.MouseButton1Click:Connect(function()
    isAutoOn = not isAutoOn
    
    if isAutoOn then
        -- Chuyển trạng thái sang ON
        toggleBtn.Text = "ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0) -- Màu xanh lá
        
        -- Chạy vòng lặp tự động thu thập
        task.spawn(function()
            while isAutoOn do
                teleportItemsToMe()
                task.wait(1.5) -- Đợi 1.5 giây giữa mỗi lần quét để tránh giật lag
            end
        end)
    else
        -- Chuyển trạng thái sang OFF
        toggleBtn.Text = "OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0) -- Màu đỏ
    end
end)