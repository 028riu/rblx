-- =======================================================
-- BACKPACK ITEM VIEWER & COPY TOOL (ROBLOX LOCALSCRIPT)
-- =======================================================
-- Bấm F9 trong game để xem Console Log nếu có lỗi
print("[Backpack Viewer] Đang khởi chạy script...")

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
LocalPlayer = Players:GetPropertyChangedSignal("LocalPlayer"):Wait() or Players.LocalPlayer
end

-- Hàm sao chép vào Clipboard (Tương thích hầu hết Executor)
local function copyToClipboard(text)
local success = false
pcall(function()
if setclipboard then
setclipboard(text)
success = true
elseif toclipboard then
toclipboard(text)
success = true
elseif set_clipboard then
set_clipboard(text)
success = true
elseif Synapse and Synapse.SetClipboard then
Synapse.SetClipboard(text)
success = true
end
end)
return success
end

-- TẠO SCREENGUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BackpackViewerGUI_V2"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Enabled = true

-- Thử Parent vào CoreGui, nếu không được thì Parent vào PlayerGui
local parented = false
pcall(function()
screenGui.Parent = CoreGui
parented = true
end)

if not parented or not screenGui.Parent then
local playerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
if playerGui then
screenGui.Parent = playerGui
parented = true
end
end

if not parented then
warn("[Backpack Viewer] Không thể tìm thấy nơi gắn ScreenGui!")
end

-- KHUNG CHÍNH (MAIN FRAME)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 340, 0, 420)
mainFrame.Position = UDim2.new(0.5, -170, 0.3, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(0, 170, 255)
mainStroke.Thickness = 1.5
mainStroke.Parent = mainFrame

-- THANH TIÊU ĐỀ (TITLE BAR)
local titleFrame = Instance.new("Frame")
titleFrame.Size = UDim2.new(1, 0, 0, 40)
titleFrame.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
titleFrame.BorderSizePixel = 0
titleFrame.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = titleFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -50, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🎒 QUẢN LÝ ITEM BALO"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleFrame

-- NÚT ĐÓNG / MỞ
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = titleFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
mainFrame.Visible = not mainFrame.Visible
end)

-- NÚT BẬT/TẮT NHỎ KHI ẨN MENU (GÓC TRÊN BÊN TRÁI)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleMenuButton"
toggleBtn.Size = UDim2.new(0, 110, 0, 32)
toggleBtn.Position = UDim2.new(0, 15, 0, 15)
toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
toggleBtn.Text = "🎒 Menu Balo"
toggleBtn.TextColor3 = Color3.fromRGB(0, 170, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 12
toggleBtn.Visible = true
toggleBtn.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleBtn

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(0, 170, 255)
toggleStroke.Thickness = 1
toggleStroke.Parent = toggleBtn

toggleBtn.MouseButton1Click:Connect(function()
mainFrame.Visible = not mainFrame.Visible
end)

-- Ô TÌM KIẾM
local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -24, 0, 32)
searchBox.Position = UDim2.new(0, 12, 0, 48)
searchBox.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
searchBox.BorderSizePixel = 0
searchBox.PlaceholderText = "🔍 Tìm kiếm tên item..."
searchBox.PlaceholderColor3 = Color3.fromRGB(140, 140, 160)
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.Font = Enum.Font.GothamMedium
searchBox.TextSize = 12
searchBox.Parent = mainFrame

local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 6)
searchCorner.Parent = searchBox

-- HIỂN THỊ TỔNG SỐ ITEM
local countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(1, -24, 0, 20)
countLabel.Position = UDim2.new(0, 12, 0, 84)
countLabel.BackgroundTransparency = 1
countLabel.Text = "Tổng số item: 0"
countLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
countLabel.Font = Enum.Font.GothamSemibold
countLabel.TextSize = 12
countLabel.TextXAlignment = Enum.TextXAlignment.Left
countLabel.Parent = mainFrame

-- SCROLLING FRAME HIỂN THỊ DANH SÁCH
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -24, 1, -118)
scrollFrame.Position = UDim2.new(0, 12, 0, 108)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 4
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 6)
listLayout.Parent = scrollFrame

local listPadding = Instance.new("UIPadding")
listPadding.PaddingRight = UDim.new(0, 4)
listPadding.Parent = scrollFrame

-- HÀM LÀM MỚI DANH SÁCH ITEM
local function refreshItemList()
pcall(function()
-- Xóa danh sách cũ
for _, child in ipairs(scrollFrame:GetChildren()) do
if child:IsA("Frame") then
child:Destroy()
end
end

    local items = {}
    local filterText = string.lower(searchBox.Text)

    -- 1. Quét trong Balo (Backpack)
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") or item:IsA("HopperBin") then
                table.insert(items, {instance = item, name = item.Name, location = "Balo", equipped = false})
            end
        end
    end

    -- 2. Quét đồ đang cầm trên tay (Character)
    local character = LocalPlayer.Character
    if character then
        for _, item in ipairs(character:GetChildren()) do
            if item:IsA("Tool") or item:IsA("HopperBin") then
                table.insert(items, {instance = item, name = item.Name, location = "Đang cầm", equipped = true})
            end
        end
    end

    countLabel.Text = "Tổng số item: " .. tostring(#items)

    -- 3. Tạo dòng UI cho từng Item
    for index, itemData in ipairs(items) do
        if filterText == "" or string.find(string.lower(itemData.name), filterText, 1, true) then
            local itemRow = Instance.new("Frame")
            itemRow.Size = UDim2.new(1, 0, 0, 36)
            itemRow.BackgroundColor3 = itemData.equipped and Color3.fromRGB(35, 48, 35) or Color3.fromRGB(32, 32, 40)
            itemRow.BorderSizePixel = 0
            itemRow.LayoutOrder = index
            itemRow.Parent = scrollFrame

            local rowCorner = Instance.new("UICorner")
            rowCorner.CornerRadius = UDim.new(0, 6)
            rowCorner.Parent = itemRow

            local rowStroke = Instance.new("UIStroke")
            rowStroke.Color = itemData.equipped and Color3.fromRGB(60, 180, 60) or Color3.fromRGB(55, 55, 70)
            rowStroke.Thickness = 1
            rowStroke.Parent = itemRow

            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(1, -85, 1, 0)
            nameLabel.Position = UDim2.new(0, 10, 0, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = itemData.name .. " <font color=\"" .. (itemData.equipped and "#55FF55" or "#888888") .. "\">[" .. itemData.location .. "]</font>"
            nameLabel.RichText = true
            nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLabel.Font = Enum.Font.GothamMedium
            nameLabel.TextSize = 12
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
            nameLabel.Parent = itemRow

            local copyBtn = Instance.new("TextButton")
            copyBtn.Size = UDim2.new(0, 68, 0, 24)
            copyBtn.Position = UDim2.new(1, -74, 0.5, -12)
            copyBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
            copyBtn.Text = "📋 Copy"
            copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            copyBtn.Font = Enum.Font.GothamBold
            copyBtn.TextSize = 11
            copyBtn.Parent = itemRow

            local copyCorner = Instance.new("UICorner")
            copyCorner.CornerRadius = UDim.new(0, 5)
            copyCorner.Parent = copyBtn

            copyBtn.MouseButton1Click:Connect(function()
                local copied = copyToClipboard(itemData.name)
                if copied then
                    copyBtn.Text = "✓ Đã copy"
                    copyBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 80)
                else
                    copyBtn.Text = "⚠ Lỗi Copy"
                    copyBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
                end

                task.delay(1.2, function()
                    if copyBtn and copyBtn.Parent then
                        copyBtn.Text = "📋 Copy"
                        copyBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
                    end
                end)
            end)
        end
    end
end)


end

-- TỰ ĐỘNG CẬP NHẬT KHI BALO THAY ĐỔI
local activeConnections = {}

local function setupInventoryListeners()
for _, conn in ipairs(activeConnections) do
conn:Disconnect()
end
table.clear(activeConnections)

local backpack = LocalPlayer:WaitForChild("Backpack", 5)
if backpack then
    table.insert(activeConnections, backpack.ChildAdded:Connect(function()
        task.defer(refreshItemList)
    end))
    table.insert(activeConnections, backpack.ChildRemoved:Connect(function()
        task.defer(refreshItemList)
    end))
end

local function bindCharacter(char)
    if not char then return end
    table.insert(activeConnections, char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") or child:IsA("HopperBin") then
            task.defer(refreshItemList)
        end
    end))
    table.insert(activeConnections, char.ChildRemoved:Connect(function(child)
        if child:IsA("Tool") or child:IsA("HopperBin") then
            task.defer(refreshItemList)
        end
    end))
end

if LocalPlayer.Character then
    bindCharacter(LocalPlayer.Character)
end

table.insert(activeConnections, LocalPlayer.CharacterAdded:Connect(function(char)
    bindCharacter(char)
    task.wait(0.5)
    refreshItemList()
end))


end

searchBox:GetPropertyChangedSignal("Text"):Connect(refreshItemList)

-- KHỞI CHẠY LẦN ĐẦU
setupInventoryListeners()
refreshItemList()

print("[Backpack Viewer] Đã tải giao diện thành công!")