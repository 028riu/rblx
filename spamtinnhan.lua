-- Khởi tạo Giao diện (GUI)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local TextBox = Instance.new("TextBox")
local ToggleButton = Instance.new("TextButton")
local UICorner_Frame = Instance.new("UICorner")
local UICorner_Button = Instance.new("UICorner")
local UICorner_TextBox = Instance.new("UICorner")

-- Cấu hình thuộc tính GUI
ScreenGui.Name = "XenoSpammerGUI"
ScreenGui.Parent = game:GetService("CoreGui") -- Lưu vào CoreGui để không bị mất khi hồi sinh
ScreenGui.ResetOnSpawn = false

MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MainFrame.Position = UDim2.new(0.4, 0, 0.4, 0)
MainFrame.Size = UDim2.new(0, 300, 0, 180)
MainFrame.Active = true
MainFrame.Draggable = true -- Cho phép kéo giữ giao diện di chuyển trên màn hình

UICorner_Frame.CornerRadius = UDim.new(0, 10)
UICorner_Frame.Parent = MainFrame

Title.Name = "Title"
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 0, 0, 10)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Font = Enum.Font.SourceSansBold
Title.Text = "XENO SPAMMER (5s)"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 20

TextBox.Name = "MessageInput"
TextBox.Parent = MainFrame
TextBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
TextBox.Position = UDim2.new(0.05, 0, 0.3, 0)
TextBox.Size = UDim2.new(0.9, 0, 0, 40)
TextBox.Font = Enum.Font.SourceSans
TextBox.PlaceholderText = "Nhập tin nhắn tại đây..."
TextBox.Text = ""
TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TextBox.TextSize = 16

UICorner_TextBox.CornerRadius = UDim.new(0, 5)
UICorner_TextBox.Parent = TextBox

ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = MainFrame
ToggleButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
ToggleButton.Position = UDim2.new(0.2, 0, 0.65, 0)
ToggleButton.Size = UDim2.new(0.6, 0, 0, 40)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "BẮT ĐẦU"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 18

UICorner_Button.CornerRadius = UDim.new(0, 5)
UICorner_Button.Parent = ToggleButton

-- Logic xử lý Spam tin nhắn
local isSpamming = false
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Hàm gửi tin nhắn (Hỗ trợ cả hệ thống Chat cũ và Chat mới của Roblox)
local function sendMessage(text)
    if text == "" then return end
    
    -- Kiểm tra hệ thống TextChatService mới (2024-2026)
    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        local generalChannel = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
        if generalChannel then
            generalChannel:SendAsync(text)
        end
    else
        -- Hệ thống LegacyChatService cũ
        local sayMessageRequest = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents") 
            and ReplicatedStorage.DefaultChatSystemChatEvents:FindFirstChild("SayMessageRequest")
        if sayMessageRequest then
            sayMessageRequest:FireServer(text, "All")
        end
    end
end

-- Vòng lặp Spam chạy ngầm
task.spawn(function()
    while true do
        if isSpamming then
            local msg = TextBox.Text
            sendMessage(msg)
            task.wait(5) -- Chờ đúng 5 giây theo yêu cầu
        else
            task.wait(0.5) -- Chờ kiểm tra lại nếu đang tắt
        end
    end
end)

-- Sự kiện click nút Bật/Tắt
ToggleButton.MouseButton1Click:Connect(function()
    isSpamming = not isSpamming
    if isSpamming then
        ToggleButton.Text = "ĐANG CHẠY (BẤM ĐỂ DỪNG)"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 180, 50) -- Màu xanh lá
    else
        ToggleButton.Text = "BẮT ĐẦU"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50) -- Màu đỏ
    end
end)