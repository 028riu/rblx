-- Xoá GUI cũ nếu đã chạy trước đó để tránh trùng lặp
local CoreGui = game:GetService("CoreGui")
if CoreGui:FindFirstChild("GetObjectNameUI") then
    CoreGui.GetObjectNameUI:Destroy()
end

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Biến trạng thái
local isSelecting = false

-- ================= CẤU TRÚC GUI ================= --
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GetObjectNameUI"
ScreenGui.Parent = CoreGui

-- Frame chính
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 400)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- Cho phép kéo thả GUI
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Tiêu đề
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Title.Text = "Lấy Tên Vật Thể"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

-- Nút Bật/Tắt chế độ click
local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0.9, 0, 0, 35)
ToggleButton.Position = UDim2.new(0.05, 0, 0, 50)
ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
ToggleButton.Text = "Chế độ Click: TẮT"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 14
ToggleButton.Parent = MainFrame

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 6)
ToggleCorner.Parent = ToggleButton

-- Nút xoá danh sách
local ClearButton = Instance.new("TextButton")
ClearButton.Size = UDim2.new(0.9, 0, 0, 30)
ClearButton.Position = UDim2.new(0.05, 0, 0, 95)
ClearButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
ClearButton.Text = "Xoá danh sách"
ClearButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ClearButton.Font = Enum.Font.Gotham
ClearButton.TextSize = 14
ClearButton.Parent = MainFrame

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 6)
ClearCorner.Parent = ClearButton

-- Thanh cuộn (Nơi chứa danh sách tên)
local ScrollingFrame = Instance.new("ScrollingFrame")
ScrollingFrame.Size = UDim2.new(0.9, 0, 1, -145)
ScrollingFrame.Position = UDim2.new(0.05, 0, 0, 135)
ScrollingFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
ScrollingFrame.BorderSizePixel = 0
ScrollingFrame.ScrollBarThickness = 6
ScrollingFrame.Parent = MainFrame

local ScrollCorner = Instance.new("UICorner")
ScrollCorner.CornerRadius = UDim.new(0, 6)
ScrollCorner.Parent = ScrollingFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = ScrollingFrame
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Tự động cập nhật kích thước thanh cuộn
UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
end)

local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingTop = UDim.new(0, 5)
UIPadding.PaddingLeft = UDim.new(0, 5)
UIPadding.PaddingRight = UDim.new(0, 5)
UIPadding.Parent = ScrollingFrame

-- ================= CHỨC NĂNG ================= --

-- Hàm thêm tên vào danh sách
local function AddItemToList(itemName)
    local ItemFrame = Instance.new("Frame")
    ItemFrame.Size = UDim2.new(1, -10, 0, 40)
    ItemFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    ItemFrame.Parent = ScrollingFrame

    local ItemCorner = Instance.new("UICorner")
    ItemCorner.CornerRadius = UDim.new(0, 6)
    ItemCorner.Parent = ItemFrame

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(0.7, 0, 1, 0)
    NameLabel.Position = UDim2.new(0.05, 0, 0, 0)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = itemName
    NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    NameLabel.Font = Enum.Font.Gotham
    NameLabel.TextSize = 14
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    NameLabel.Parent = ItemFrame

    local CopyButton = Instance.new("TextButton")
    CopyButton.Size = UDim2.new(0.2, 0, 0.7, 0)
    CopyButton.Position = UDim2.new(0.75, 0, 0.15, 0)
    CopyButton.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
    CopyButton.Text = "Copy"
    CopyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CopyButton.Font = Enum.Font.GothamBold
    CopyButton.TextSize = 12
    CopyButton.Parent = ItemFrame

    local CopyCorner = Instance.new("UICorner")
    CopyCorner.CornerRadius = UDim.new(0, 4)
    CopyCorner.Parent = CopyButton

    -- Xử lý nút Copy
    CopyButton.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(itemName)
            CopyButton.Text = "Copied!"
            CopyButton.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
            task.wait(1)
            CopyButton.Text = "Copy"
            CopyButton.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
        else
            CopyButton.Text = "Lỗi!"
            warn("Trình thực thi của bạn không hỗ trợ setclipboard!")
            task.wait(1)
            CopyButton.Text = "Copy"
        end
    end)
end

-- Xử lý bật tắt chế độ
ToggleButton.MouseButton1Click:Connect(function()
    isSelecting = not isSelecting
    if isSelecting then
        ToggleButton.Text = "Chế độ Click: BẬT"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
    else
        ToggleButton.Text = "Chế độ Click: TẮT"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end)

-- Xử lý làm sạch danh sách
ClearButton.MouseButton1Click:Connect(function()
    for _, child in pairs(ScrollingFrame:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
end)

-- Xử lý khi click chuột vào màn hình
mouse.Button1Down:Connect(function()
    if isSelecting and mouse.Target then
        -- Lấy tên vật thể chuột đang chỉ vào
        local targetName = mouse.Target.Name
        AddItemToList(targetName)
    end
end)