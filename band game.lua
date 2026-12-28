--[[
    Hệ thống Teleport liên tục qua danh sách tọa độ
    Tích hợp GUI Bật/Tắt, Anti-AFK và Chat Troll (Spam 5 lần, nghỉ 10 giây)
    Đối tượng: Roblox LocalScript (Đặt trong StarterPlayerScripts hoặc StarterGui)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- Danh sách tọa độ cần di chuyển qua
local coordinates = {
    Vector3.new(-3.44, 2069.76, -100.64),
    Vector3.new(217.72, 157.29, 126.11),
    Vector3.new(-85.23, 360.69, 800.89),
    Vector3.new(2.29, 10.70, 333.33),
    Vector3.new(-136.78, 397.59, 128.35),
    Vector3.new(-159.89, 26.42, -49.34)
}

-- Trạng thái hệ thống
local isTeleporting = false
local waitTime = 1 -- Thời gian chờ giữa các điểm (giây)

-- Biến phục vụ Chat Troll
local spamMessage = "BOBO HACKER AXE"
local punctuationList = {"!", "?", ".", "*", "#", "~", "@", "$", "^"}
local spamCounter = 0      -- Đếm để đổi dấu câu (mỗi 2 lần)
local totalSpamCount = 0   -- Đếm tổng số lần đã spam trong 1 chu kỳ (để nghỉ 10s)
local currentPuncIndex = 1
local isChatCooldown = false -- Trạng thái nghỉ 10 giây

-- --- TẠO GIAO DIỆN (GUI) ---
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TeleportGui"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 200, 0, 100)
mainFrame.Position = UDim2.new(0.5, -100, 0.1, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "TELE/TROLL SYSTEM"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.8, 0, 0, 40)
toggleBtn.Position = UDim2.new(0.1, 0, 0.45, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
toggleBtn.Text = "OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamSemibold
toggleBtn.Parent = mainFrame

local btnCorner = Instance.new("UICorner")
btnCorner.Parent = toggleBtn

-- --- HÀM GỬI TIN NHẮN (CHAT TROLL) ---
local function sendSpamChat()
    if isChatCooldown then return end -- Nếu đang trong thời gian nghỉ 10s thì không chat

    spamCounter = spamCounter + 1
    totalSpamCount = totalSpamCount + 1
    
    -- Sau mỗi 2 lần spam, đổi dấu câu
    if spamCounter > 2 then
        spamCounter = 1
        currentPuncIndex = currentPuncIndex + 1
        if currentPuncIndex > #punctuationList then
            currentPuncIndex = 1
        end
    end
    
    local punc = punctuationList[currentPuncIndex]
    local finalMessage = punc .. " " .. spamMessage .. " " .. punc
    
    -- Gửi tin nhắn
    local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    if chatEvents then
        chatEvents.SayMessageRequest:FireServer(finalMessage, "All")
    else
        local textChatService = game:GetService("TextChatService")
        if textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local channel = textChatService.TextChannels.RBXGeneral
            if channel then
                channel:SendAsync(finalMessage)
            end
        end
    end

    -- Nếu đã spam đủ 5 lần, kích hoạt nghỉ 10 giây
    if totalSpamCount >= 5 then
        isChatCooldown = true
        totalSpamCount = 0 -- Reset bộ đếm chu kỳ
        task.delay(10, function()
            isChatCooldown = false
        end)
    end
end

-- --- LOGIC ANTI-AFK ---
player.Idled:Connect(function()
    if isTeleporting then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- --- VÒNG LẶP TELEPORT & CHAT ---
task.spawn(function()
    local currentIndex = 1
    while true do
        if isTeleporting then
            character = player.Character or player.CharacterAdded:Wait()
            local rootPart = character:FindFirstChild("HumanoidRootPart")
            
            if rootPart then
                -- Di chuyển (Vẫn di chuyển bình thường kể cả khi đang nghỉ chat)
                rootPart.CFrame = CFrame.new(coordinates[currentIndex])
                
                -- Gọi hàm chat (Hàm này tự xử lý cooldown)
                sendSpamChat()
                
                -- Chuyển sang tọa độ tiếp theo
                currentIndex = currentIndex + 1
                if currentIndex > #coordinates then
                    currentIndex = 1
                end
            end
        end
        task.wait(waitTime)
    end
end)

-- --- SỰ KIỆN NÚT BẤM ---
toggleBtn.MouseButton1Click:Connect(function()
    isTeleporting = not isTeleporting
    
    if isTeleporting then
        toggleBtn.Text = "ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
    else
        toggleBtn.Text = "OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        spamCounter = 0
        totalSpamCount = 0
        isChatCooldown = false
    end
end)

-- Đảm bảo Character luôn cập nhật
player.CharacterAdded:Connect(function(newChar)
    character = newChar
end)