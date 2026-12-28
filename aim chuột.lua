-- GHIM SIÊU CHẮC ULTIMATE 2025 - ĐÃ FIX 100% LỖI - CHẠY NGAY!
-- Có thanh điều chỉnh độ mượt + Nút chọn vật thể bằng chuột

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = Workspace.CurrentCamera

-- CẤU HÌNH
local Aimbot = {
    Enabled = false,
    FOV = 140,
    Smooth = 0.13,              -- 0.05 = snap gần instant, 0.35 = mượt
    NearSnapDistance = 120,
    PredictAmount = 0.138,
    TargetNames = {"Ball","Football","Head","Torso","Handle","Part"},
    PickerMode = false
}

local ToggleKey = Enum.KeyCode.F
local CurrentTarget = nil

-- GUI
local sg = Instance.new("ScreenGui")
sg.Name = "UltimateAimbotFixed"
sg.ResetOnSpawn = false
sg.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 380, 0, 430)
main.Position = UDim2.new(0.5, -190, 0.5, -215)
main.BackgroundColor3 = Color3.fromRGB(12, 12, 22)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = sg

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(0, 255, 255)
mainStroke.Thickness = 3
mainStroke.Transparency = 0.3

-- Tiêu đề
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1,0,0,50)
title.BackgroundTransparency = 1
title.Text = "GHIM SIÊU CHẮC ULTIMATE"
title.TextColor3 = Color3.fromRGB(0, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 24

-- Trạng thái
local status = Instance.new("TextLabel", main)
status.Size = UDim2.new(0.9,0,0,45)
status.Position = UDim2.new(0.05,0,0,55)
status.BackgroundColor3 = Color3.fromRGB(200,50,50)
status.Text = "Aimbot: OFF"
status.TextColor3 = Color3.new(1,1,1)
status.Font = Enum.Font.GothamBold
status.TextSize = 20
status.Parent = main
Instance.new("UICorner", status).CornerRadius = UDim.new(0,10)

-- Phím bật/tắt
local keyLabel = Instance.new("TextLabel", main)
keyLabel.Size = UDim2.new(0,80,0,35)
keyLabel.Position = UDim2.new(0.05,0,0,110)
keyLabel.BackgroundTransparency = 1
keyLabel.Text = "Phím bật:"
keyLabel.TextColor3 = Color3.fromRGB(200,255,255)
keyLabel.Parent = main

local keyBox = Instance.new("TextBox", main)
keyBox.Size = UDim2.new(0,100,0,35)
keyBox.Position = UDim2.new(0.32,0,0,110)
keyBox.BackgroundColor3 = Color3.fromRGB(30,30,50)
keyBox.Text = "F"
keyBox.TextColor3 = Color3.new(1,1,1)
keyBox.Parent = main
Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0,8)

local applyBtn = Instance.new("TextButton", main)
applyBtn.Size = UDim2.new(0,90,0,35)
applyBtn.Position = UDim2.new(0.65,0,0,110)
applyBtn.BackgroundColor3 = Color3.fromRGB(0,170,255)
applyBtn.Text = "Áp dụng"
applyBtn.TextColor3 = Color3.new(1,1,1)
applyBtn.Parent = main
Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0,8)

-- Nút chọn vật thể bằng chuột
local pickerBtn = Instance.new("TextButton", main)
pickerBtn.Size = UDim2.new(0.9,0,0,40)
pickerBtn.Position = UDim2.new(0.05,0,0,155)
pickerBtn.BackgroundColor3 = Color3.fromRGB(80,50,200)
pickerBtn.Text = "Chọn vật thể bằng chuột: OFF"
pickerBtn.TextColor3 = Color3.new(1,1,1)
pickerBtn.Font = Enum.Font.GothamBold
pickerBtn.Parent = main
Instance.new("UICorner", pickerBtn).CornerRadius = UDim.new(0,10)

-- Ô nhập tên
local targetBox = Instance.new("TextBox", main)
targetBox.Size = UDim2.new(0.9,0,0,50)
targetBox.Position = UDim2.new(0.05,0,0,205)
targetBox.BackgroundColor3 = Color3.fromRGB(30,30,50)
targetBox.PlaceholderText = "Ball, Head, Football..."
targetBox.Text = table.concat(Aimbot.TargetNames, ", ")
targetBox.TextColor3 = Color3.new(1,1,1)
targetBox.MultiLine = true
targetBox.Parent = main
Instance.new("UICorner", targetBox).CornerRadius = UDim.new(0,10)
Instance.new("UIStroke", targetBox).Color = Color3.fromRGB(100,200,255)

-- Thanh độ mượt
local smoothLabel = Instance.new("TextLabel", main)
smoothLabel.Size = UDim2.new(0.9,0,0,25)
smoothLabel.Position = UDim2.new(0.05,0,0,265)
smoothLabel.BackgroundTransparency = 1
smoothLabel.Text = "Độ mượt: 0.130"
smoothLabel.TextColor3 = Color3.fromRGB(255,150,150)
smoothLabel.Parent = main

local smoothSlider = Instance.new("TextButton", main)
smoothSlider.Size = UDim2.new(0.9,0,0,18)
smoothSlider.Position = UDim2.new(0.05,0,0,290)
smoothSlider.BackgroundColor3 = Color3.fromRGB(50,50,80)
smoothSlider.Text = ""
smoothSlider.Parent = main
Instance.new("UICorner", smoothSlider).CornerRadius = UDim.new(0,9)

local smoothFill = Instance.new("Frame", smoothSlider)
smoothFill.Size = UDim2.new(0.25,0,1,0)
smoothFill.BackgroundColor3 = Color3.fromRGB(255,80,80)
Instance.new("UICorner", smoothFill).CornerRadius = UDim.new(0,9)

local smoothKnob = Instance.new("Frame", smoothSlider)
smoothKnob.Size = UDim2.new(0,28,0,28)
smoothKnob.Position = UDim2.new(0.25,-14,0,-5)
smoothKnob.BackgroundColor3 = Color3.fromRGB(255,80,80)
Instance.new("UICorner", smoothKnob).CornerRadius = UDim.new(1,0)

-- FOV Slider
local fovLabel = Instance.new("TextLabel", main)
fovLabel.Size = UDim2.new(0.9,0,0,25)
fovLabel.Position = UDim2.new(0.05,0,0,320)
fovLabel.BackgroundTransparency = 1
fovLabel.Text = "FOV: 140°"
fovLabel.TextColor3 = Color3.fromRGB(0,255,255)
fovLabel.Parent = main

local fovSlider = Instance.new("TextButton", main)
fovSlider.Size = UDim2.new(0.9,0,0,18)
fovSlider.Position = UDim2.new(0.05,0,0,345)
fovSlider.BackgroundColor3 = Color3.fromRGB(50,50,80)
fovSlider.Text = ""
fovSlider.Parent = main
Instance.new("UICorner", fovSlider).CornerRadius = UDim.new(0,9)

local fovFill = Instance.new("Frame", fovSlider)
fovFill.Size = UDim2.new(0.85,0,1,0)
fovFill.BackgroundColor3 = Color3.fromRGB(0,255,255)
Instance.new("UICorner", fovFill).CornerRadius = UDim.new(0,9)

local fovKnob = Instance.new("Frame", fovSlider)
fovKnob.Size = UDim2.new(0,28,0,28)
fovKnob.Position = UDim2.new(0.85,-14,0,-5)
fovKnob.BackgroundColor3 = Color3.fromRGB(0,255,255)
Instance.new("UICorner", fovKnob).CornerRadius = UDim.new(1,0)

-- Vòng FOV
local fovCircle = Instance.new("Frame", sg)
fovCircle.BackgroundTransparency = 1
fovCircle.Size = UDim2.new(0, Aimbot.FOV*5, 0, Aimbot.FOV*5)
fovCircle.Visible = false
local cstroke = Instance.new("UIStroke", fovCircle)
cstroke.Thickness = 3.5
cstroke.Color = Color3.fromRGB(0,255,255)
cstroke.Transparency = 0.25

-- CẬP NHẬT GUI
local function updateUI()
    status.Text = Aimbot.Enabled and "Aimbot: ON (SIÊU CHẮC)" or "Aimbot: OFF"
    status.BackgroundColor3 = Aimbot.Enabled and Color3.fromRGB(50,220,50) or Color3.fromRGB(200,50,50)
    
    pickerBtn.Text = Aimbot.PickerMode and "Chọn vật thể: ON (Click chuột trái)" or "Chọn vật thể bằng chuột: OFF"
    pickerBtn.BackgroundColor3 = Aimbot.PickerMode and Color3.fromRGB(200,50,100) or Color3.fromRGB(80,50,200)
    
    smoothLabel.Text = "Độ mượt: " .. string.format("%.3f", Aimbot.Smooth)
    fovLabel.Text = "FOV: " .. math.floor(Aimbot.FOV) .. "°"
    
    local sp = (Aimbot.Smooth - 0.05) / 0.35
    smoothFill.Size = UDim2.new(sp, 0, 1, 0)
    smoothKnob.Position = UDim2.new(sp, -14, 0, -5)
    
    local fp = (Aimbot.FOV - 20) / 280
    fovFill.Size = UDim2.new(fp, 0, 1, 0)
    fovKnob.Position = UDim2.new(fp, -14, 0, -5)
    
    local sz = Aimbot.FOV * 5
    fovCircle.Size = UDim2.new(0, sz, 0, sz)
    fovCircle.Position = UDim2.new(0, mouse.X - sz/2, 0, mouse.Y - sz/2)
    fovCircle.Visible = Aimbot.Enabled
end

-- Tìm part dưới chuột
local function getPartUnderMouse()
    local ray = camera:ScreenPointToRay(mouse.X, mouse.Y)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {player.Character}
    params.FilterType = Enum.RaycastFilterType.Blacklist
    local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
    return result and result.Instance
end

-- Tìm target
local function getBestTarget()
    local best = nil
    local bestScore = math.huge
    local mouse2D = Vector2.new(mouse.X, mouse.Y)
    
    for _, part in ipairs(Workspace:GetPartBoundsInRadius(camera.CFrame.Position, 400)) do
        if part:IsA("BasePart") and part.Parent and not part:IsDescendantOf(player.Character) then
            for _, name in ipairs(Aimbot.TargetNames) do
                if part.Name:lower():find(name:lower()) then
                    local scr, onScreen = camera:WorldToViewportPoint(part.Position)
                    if onScreen and scr.Z > 0 then
                        local dist = (Vector2.new(scr.X, scr.Y) - mouse2D).Magnitude
                        if dist < Aimbot.FOV * 4 then
                            local score = dist + part.Size.Magnitude * 8
                            if score < bestScore then
                                bestScore = score
                                best = part
                            end
                        end
                    end
                    break
                end
            end
        end
    end
    return best
end

-- Aim
local function aimAt(part)
    if not part then return end
    local pos = part.Position + part.Velocity * Aimbot.PredictAmount
    local scr = camera:WorldToScreenPoint(pos)
    if scr.Z > 0 then
        local diff = Vector2.new(scr.X, scr.Y) - Vector2.new(mouse.X, mouse.Y)
        local dist = diff.Magnitude
        local smooth = Aimbot.Smooth
        if dist < Aimbot.NearSnapDistance then smooth = smooth * 0.25 end
        mousemoverel(diff.X * smooth, diff.Y * smooth)
    end
end

-- EVENT
pickerBtn.MouseButton1Click:Connect(function()
    Aimbot.PickerMode = not Aimbot.PickerMode
    updateUI()
end)

applyBtn.MouseButton1Click:Connect(function()
    local k = keyBox.Text:upper()
    local success, key = pcall(function() return Enum.KeyCode[k] end)
    if success and key then
        ToggleKey = key
        applyBtn.Text = "Đã lưu!"
        applyBtn.BackgroundColor3 = Color3.fromRGB(50,200,50)
        task.wait(1)
        applyBtn.Text = "Áp dụng"
        applyBtn.BackgroundColor3 = Color3.fromRGB(0,170,255)
    end
end)

targetBox.FocusLost:Connect(function()
    Aimbot.TargetNames = {}
    for word in string.gmatch(targetBox.Text, "[^,%s]+") do
        table.insert(Aimbot.TargetNames, word)
    end
end)

-- Slider mượt
local draggingSmooth = false
smoothSlider.MouseButton1Down:Connect(function() draggingSmooth = true end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingSmooth = false end end)
UserInputService.InputChanged:Connect(function(i)
    if draggingSmooth and i.UserInputType == Enum.UserInputType.MouseMovement then
        local p = math.clamp((i.Position.X - smoothSlider.AbsolutePosition.X) / smoothSlider.AbsoluteSize.X, 0, 1)
        Aimbot.Smooth = 0.05 + p * 0.35
        updateUI()
    end
end)

-- Slider FOV
local draggingFOV = false
fovSlider.MouseButton1Down:Connect(function() draggingFOV = true end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingFOV = false end end)
UserInputService.InputChanged:Connect(function(i)
    if draggingFOV and i.UserInputType == Enum.UserInputType.MouseMovement then
        local p = math.clamp((i.Position.X - fovSlider.AbsolutePosition.X) / fovSlider.AbsoluteSize.X, 0, 1)
        Aimbot.FOV = 20 + p * 280
        updateUI()
    end
end)

-- Chọn vật thể khi bật picker
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if Aimbot.PickerMode and input.UserInputType == Enum.UserInputType.MouseButton1 then
        local part = getPartUnderMouse()
        if part and part.Name then
            table.insert(Aimbot.TargetNames, part.Name)
            targetBox.Text = table.concat(Aimbot.TargetNames, ", ")
            Aimbot.PickerMode = false
            pickerBtn.Text = "ĐÃ THÊM: " .. part.Name
            task.wait(1.5)
            updateUI()
        end
    elseif input.KeyCode == ToggleKey then
        Aimbot.Enabled = not Aimbot.Enabled
        updateUI()
    end
end)

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
    if not Aimbot.Enabled then return end
    updateUI()
    
    if CurrentTarget and CurrentTarget.Parent then
        local scr, on = camera:WorldToViewportPoint(CurrentTarget.Position)
        if on and (Vector2.new(scr.X, scr.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude < Aimbot.FOV * 4 then
            aimAt(CurrentTarget)
            return
        end
    end
    
    CurrentTarget = getBestTarget()
    if CurrentTarget then aimAt(CurrentTarget) end
end)

updateUI()
print("GHIM SIÊU CHẮC ULTIMATE - ĐÃ FIX 100% LỖI - CHẠY NGAY!")