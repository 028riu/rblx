local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local APP_VERSION = "1.0.1"
local APP_TITLE = "Kiều Hub Showcase"
local APP_SUBTITLE = "GUI Only - Safe Mock Version"

local function Notify(title, content, duration)
    Rayfield:Notify({
        Title = title or "Thông báo",
        Content = content or "",
        Duration = duration or 4
    })
end

local function Placeholder(featureName)
    Notify("Coming Soon", featureName .. " hiện chỉ là nút demo GUI, chưa có logic chức năng.", 4)
end

local function SectionInfo(tab, title, content)
    tab:CreateParagraph({
        Title = title,
        Content = content
    })
end

local function AddPlaceholderButton(tab, name)
    tab:CreateButton({
        Name = name,
        Callback = function()
            Placeholder(name)
        end
    })
end

local function AddPlaceholderToggle(tab, name, defaultValue)
    tab:CreateToggle({
        Name = name,
        CurrentValue = defaultValue or false,
        Flag = name:gsub("%s+", "_"),
        Callback = function(value)
            Notify("Toggle", name .. ": " .. tostring(value), 3)
        end
    })
end

local function AddPlaceholderSlider(tab, name, minValue, maxValue, currentValue, suffix)
    tab:CreateSlider({
        Name = name,
        Range = {minValue, maxValue},
        Increment = 1,
        Suffix = suffix or "",
        CurrentValue = currentValue,
        Flag = name:gsub("%s+", "_"),
        Callback = function(value)
            Notify("Slider", name .. " = " .. tostring(value) .. (suffix and (" " .. suffix) or ""), 3)
        end
    })
end

local function AddPlaceholderDropdown(tab, name, options, currentOption)
    tab:CreateDropdown({
        Name = name,
        Options = options,
        CurrentOption = currentOption,
        MultipleOptions = false,
        Flag = name:gsub("%s+", "_"),
        Callback = function(option)
            local selected = option
            if typeof(option) == "table" then
                selected = table.concat(option, ", ")
            end
            Notify("Dropdown", name .. ": " .. tostring(selected), 3)
        end
    })
end

local function AddPlaceholderInput(tab, name, placeholderText)
    tab:CreateInput({
        Name = name,
        PlaceholderText = placeholderText or "Nhập nội dung...",
        RemoveTextAfterFocusLost = false,
        Callback = function(text)
            Notify("Input", name .. ": " .. tostring(text), 3)
        end
    })
end

local function AddPlaceholderKeybind(tab, name, defaultKey)
    tab:CreateKeybind({
        Name = name,
        CurrentKeybind = defaultKey or "K",
        HoldToInteract = false,
        Flag = name:gsub("%s+", "_"),
        Callback = function()
            Notify("Keybind", "Đã kích hoạt: " .. name, 3)
        end
    })
end

-- ================== ESP FULL IMPLEMENTATION ==================
getgenv().ESP_Settings = {
    PlayerESP = false,
    FruitESP = false,
    ChestESP = false,
    BossESP = false,
    NPCESP = false,
    IslandESP = false,
    ESP_Distance = 1500,  -- studs mặc định
    ESP_Theme = "Default"
}

local function GetThemeColor(baseColor)
    if getgenv().ESP_Settings.ESP_Theme == "Neon" then
        return Color3.fromRGB(0, 255, 255)   -- Cyan neon
    elseif getgenv().ESP_Settings.ESP_Theme == "Minimal" then
        return Color3.fromRGB(200, 200, 255) -- Xanh nhạt minimal
    else
        return baseColor                     -- Default
    end
end

local function CreateESP(adornee, displayText, color, offsetY)
    if not adornee or adornee:FindFirstChild("ESP_Billboard") then return end
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Billboard"
    billboard.Adornee = adornee
    billboard.Size = UDim2.new(0, 180, 0, 60)
    billboard.StudsOffset = Vector3.new(0, offsetY or 5, 0)
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.Parent = adornee
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextScaled = true
    textLabel.Text = displayText
    textLabel.TextColor3 = color or Color3.new(1,1,1)
    textLabel.Font = Enum.Font.GothamBold
    textLabel.TextStrokeTransparency = 0.5
    textLabel.TextStrokeColor3 = Color3.new(0,0,0)
    textLabel.Parent = billboard
end

local function RemoveESP(adornee)
    if adornee and adornee:FindFirstChild("ESP_Billboard") then
        adornee.ESP_Billboard:Destroy()
    end
end

local function CleanAllESP()
    for _, obj in ipairs(workspace:GetDescendants()) do
        RemoveESP(obj)
    end
end

local ESP_Loop_Active = false
local function StartESPLoop()
    if ESP_Loop_Active then return end
    ESP_Loop_Active = true
    
    spawn(function()
        while ESP_Loop_Active do
            task.wait(1.5)  -- Update chậm để tránh lag
            
            local localPlayer = game.Players.LocalPlayer
            if not localPlayer or not localPlayer.Character or not localPlayer.Character:FindFirstChild("HumanoidRootPart") then continue end
            local rootPos = localPlayer.Character.HumanoidRootPart.Position
            
            -- Clean xa
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:FindFirstChild("ESP_Billboard") then
                    local adornee = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj
                    if adornee then
                        local dist = (adornee.Position - rootPos).Magnitude
                        if dist > getgenv().ESP_Settings.ESP_Distance + 200 then
                            RemoveESP(obj)
                        end
                    end
                end
            end
            
            -- Player ESP
            if getgenv().ESP_Settings.PlayerESP then
                for _, plr in ipairs(game.Players:GetPlayers()) do
                    if plr ~= localPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
                        local char = plr.Character
                        local dist = (char.HumanoidRootPart.Position - rootPos).Magnitude
                        if dist <= getgenv().ESP_Settings.ESP_Distance then
                            local text = plr.Name .. "\n[" .. math.floor(dist) .. " studs]\nHP: " .. math.floor(plr.Character.Humanoid.Health) .. "/" .. math.floor(plr.Character.Humanoid.MaxHealth)
                            CreateESP(char.HumanoidRootPart, text, GetThemeColor(Color3.new(1, 0.3, 0.3)), 7)  -- Đỏ nhạt cho player
                        end
                    end
                end
            end
            
            -- Fruit ESP
            if getgenv().ESP_Settings.FruitESP then
                for _, obj in ipairs(workspace:GetChildren()) do
                    if obj:IsA("Model") and (obj.Name:find("Fruit") or obj.Name:find("Respawn") or obj.Name:find("Lemon") or obj.Name:find("Mango")) and obj:FindFirstChildWhichIsA("Part") then
                        local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("Part")
                        local dist = (handle.Position - rootPos).Magnitude
                        if dist <= getgenv().ESP_Settings.ESP_Distance then
                            CreateESP(handle, obj.Name .. "\n[" .. math.floor(dist) .. "]", GetThemeColor(Color3.new(0, 1, 0.3)), 4)  -- Xanh lá
                        end
                    end
                end
            end
            
            -- Chest ESP
            if getgenv().ESP_Settings.ChestESP then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj.Name:lower():find("chest") and (obj:IsA("Part") or obj:IsA("Model")) then
                        local root = obj.PrimaryPart or obj:FindFirstChild("Root") or obj
                        if root:IsA("BasePart") then
                            local dist = (root.Position - rootPos).Magnitude
                            if dist <= getgenv().ESP_Settings.ESP_Distance then
                                CreateESP(root, obj.Name .. "\n[" .. math.floor(dist) .. "]", GetThemeColor(Color3.new(1, 0.84, 0)), 3)  -- Vàng
                            end
                        end
                    end
                end
            end
            
            -- Boss ESP
            if getgenv().ESP_Settings.BossESP then
                for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
                    if enemy.Name:find("Boss") and enemy:FindFirstChild("Humanoid") and enemy:FindFirstChild("HumanoidRootPart") and enemy.Humanoid.Health > 0 then
                        local dist = (enemy.HumanoidRootPart.Position - rootPos).Magnitude
                        if dist <= getgenv().ESP_Settings.ESP_Distance then
                            local text = enemy.Name .. " Boss\n[" .. math.floor(dist) .. "]\nHP: " .. math.floor(enemy.Humanoid.Health)
                            CreateESP(enemy.HumanoidRootPart, text, GetThemeColor(Color3.new(0.8, 0, 1)), 8)  -- Tím
                        end
                    end
                end
            end
            
            -- NPC & Island (placeholder, bạn có thể mở rộng sau)
            -- if getgenv().ESP_Settings.NPCESP then ... end
            -- if getgenv().ESP_Settings.IslandESP then ... end
        end
        ESP_Loop_Active = false
    end)
end

-- ================== MAIN MENU ==================
local function CreateMainMenu()
    local Window = Rayfield:CreateWindow({
        Name = APP_TITLE,
        LoadingTitle = "Đang khởi động " .. APP_TITLE,
        LoadingSubtitle = APP_SUBTITLE,
        ConfigurationSaving = {
            Enabled = true,
            FolderName = "KieuHubShowcase",
            FileName = "SafeMockConfig"
        },
        Discord = { Enabled = false },
        KeySystem = false
    })
    
    Notify("Xin chào!", "Chào mừng bạn đến với " .. APP_TITLE .. ".", 5)
    Notify("Lưu ý", "Đây là bản GUI demo an toàn, chỉ có giao diện và placeholder. ESP full visual!", 5)
    
    local HomeTab = Window:CreateTab("Home", 4483362458)
    SectionInfo(HomeTab, "Thông tin Script", "Tên: " .. APP_TITLE .. "\nVersion: " .. APP_VERSION .. "\nLoại: GUI Only / Safe Mock\nMục đích: Demo Rayfield + Full ESP visual.")
    SectionInfo(HomeTab, "Update Log", "- Full ESP implementation (BillboardGui)\n- Theme màu + Distance slider\n- Clean loop tránh lag")
    AddPlaceholderButton(HomeTab, "Load User Greeting")
    AddPlaceholderButton(HomeTab, "Check Session Info")
    AddPlaceholderButton(HomeTab, "Show Safety Notice")
    AddPlaceholderToggle(HomeTab, "Auto Save Config", true)
    
    local PlayerTab = Window:CreateTab("Player Tools", 4483362458)
    SectionInfo(PlayerTab, "Player Tools", "Khu vực demo control người chơi.")
    AddPlaceholderToggle(PlayerTab, "Auto Assist Demo", false)
    AddPlaceholderToggle(PlayerTab, "Quest Tracker Demo", false)
    AddPlaceholderDropdown(PlayerTab, "Select Tool Type", {"Sword", "Fruit", "Gun", "Melee"}, "Sword")
    
    -- ================== VISUAL TAB - FULL ESP ==================
    local VisualTab = Window:CreateTab("Visual", 4483362458)
    SectionInfo(VisualTab, "Visual / ESP Full", "Bật ESP để hiển thị qua tường (visual only). Update tự động mỗi 1.5s.")
    
    VisualTab:CreateToggle({
        Name = "Player ESP",
        CurrentValue = getgenv().ESP_Settings.PlayerESP,
        Callback = function(Value)
            getgenv().ESP_Settings.PlayerESP = Value
            if Value then StartESPLoop() else CleanAllESP() end
            Notify("ESP", "Player ESP: " .. (Value and "Bật" or "Tắt"), 3)
        end
    })
    
    VisualTab:CreateToggle({
        Name = "Fruit ESP",
        CurrentValue = getgenv().ESP_Settings.FruitESP,
        Callback = function(Value)
            getgenv().ESP_Settings.FruitESP = Value
            if Value then StartESPLoop() else CleanAllESP() end
            Notify("ESP", "Fruit ESP: " .. (Value and "Bật" or "Tắt"), 3)
        end
    })
    
    VisualTab:CreateToggle({
        Name = "Chest ESP",
        CurrentValue = getgenv().ESP_Settings.ChestESP,
        Callback = function(Value)
            getgenv().ESP_Settings.ChestESP = Value
            if Value then StartESPLoop() else CleanAllESP() end
            Notify("ESP", "Chest ESP: " .. (Value and "Bật" or "Tắt"), 3)
        end
    })
    
    VisualTab:CreateToggle({
        Name = "Boss ESP",
        CurrentValue = getgenv().ESP_Settings.BossESP,
        Callback = function(Value)
            getgenv().ESP_Settings.BossESP = Value
            if Value then StartESPLoop() else CleanAllESP() end
            Notify("ESP", "Boss ESP: " .. (Value and "Bật" or "Tắt"), 3)
        end
    })
    
    AddPlaceholderToggle(VisualTab, "NPC ESP Demo", false)
    AddPlaceholderToggle(VisualTab, "Island ESP Demo", false)
    
    VisualTab:CreateSlider({
        Name = "ESP Distance (studs)",
        Range = {100, 5000},
        Increment = 100,
        Suffix = "studs",
        CurrentValue = getgenv().ESP_Settings.ESP_Distance,
        Callback = function(Value)
            getgenv().ESP_Settings.ESP_Distance = Value
            Notify("ESP", "Khoảng cách: " .. Value .. " studs (refresh để áp dụng)", 3)
        end
    })
    
    VisualTab:CreateDropdown({
        Name = "ESP Theme",
        Options = {"Default", "Neon", "Minimal"},
        CurrentOption = getgenv().ESP_Settings.ESP_Theme,
        Callback = function(Option)
            getgenv().ESP_Settings.ESP_Theme = Option
            CleanAllESP()
            StartESPLoop()
            Notify("ESP", "Theme: " .. Option, 3)
        end
    })
    
    VisualTab:CreateButton({
        Name = "Refresh ESP Now",
        Callback = function()
            CleanAllESP()
            StartESPLoop()
            Notify("ESP", "Đã refresh tất cả ESP markers!", 4)
        end
    })
    
    local MovementTab = Window:CreateTab("Movement", 4483362458)
    SectionInfo(MovementTab, "Movement Demo", "Điều chỉnh giao diện liên quan di chuyển, chỉ mock.")
    AddPlaceholderToggle(MovementTab, "Speed Mode Demo", false)
    
    local UtilityTab = Window:CreateTab("Utilities", 4483362458)
    SectionInfo(UtilityTab, "Utilities Demo", "Tiện ích phụ trợ.")
    AddPlaceholderToggle(UtilityTab, "Performance Mode", false)
    
    local SettingsTab = Window:CreateTab("Settings", 4483362458)
    SectionInfo(SettingsTab, "Settings", "Tùy chỉnh giao diện.")
    AddPlaceholderKeybind(SettingsTab, "Open / Close GUI", "RightControl")
    AddPlaceholderButton(SettingsTab, "Destroy GUI")
    
    local CreditsTab = Window:CreateTab("Credits", 4483362458)
    SectionInfo(CreditsTab, "Credits", "GUI Name: " .. APP_TITLE .. "\nFramework: Rayfield\nPurpose: Showcase / Mock + Full ESP visual.\nNote: Không exploit thật.")
    
    Notify("Loaded", APP_TITLE .. " đã sẵn sàng với ESP full! Bật ở tab Visual nhé.", 6)
end

-- ================== KEY SYSTEM ==================
local KeyWindow = Rayfield:CreateWindow({
    Name = "Kiều Hub Key System",
    LoadingTitle = "Nhập Key",
    LoadingSubtitle = "Key là 0028",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

local KeyTab = KeyWindow:CreateTab("Key Verification", 4483362458)
KeyTab:CreateParagraph({
    Title = "Hướng dẫn",
    Content = "Key là 0028\nNhập đúng rồi bấm Submit để mở menu chính (có full ESP demo)."
})

local KeyInput = KeyTab:CreateInput({
    Name = "Nhập Key",
    PlaceholderText = "0028",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text) end
})

KeyTab:CreateButton({
    Name = "Submit Key",
    Callback = function()
        local entered = tostring(KeyInput.CurrentValue or "")
        if entered == "0028" then
            Notify("✅ Key đúng!", "Đang chuyển sang menu chính...", 4)
            task.wait(0.5)
            pcall(function() KeyWindow:Destroy() end)
            task.wait(0.3)
            CreateMainMenu()
        else
            Notify("❌ Sai key!", "Key phải là 0028. Thử lại nhé!", 4)
        end
    end
})

KeyTab:CreateButton({
    Name = "Paste Hint",
    Callback = function()
        Notify("Hint", "Key hiện tại là: 0028", 3)
    end
})

print("Kiều Hub Showcase ready với full ESP! Nhập key 0028 để mở.")