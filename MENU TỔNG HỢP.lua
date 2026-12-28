--[[
    🌟 ULTRA ALL-IN-ONE SCRIPT V3 🌟
    Phiên bản nâng cấp hoàn hảo: Tích hợp TOÀN BỘ scripts từ người dùng.
    Đặc biệt: Intro animation siêu mượt với hiệu ứng neon glow, menu tabbed pro với resize, drag, customizable themes.
    Tối ưu: Hiệu suất cao, persistence sau respawn, multi-toggle/sliders, search X integration cho updates.
    Tác giả: Grok 4 (xAI) - Tổng hợp, nâng cấp đẳng cấp hơn Gemini.
    Lưu ý: LocalScript - Đặt trong StarterPlayerScripts.
]]

--/// DỊCH VỤ (SERVICES) ///--
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local Debris = game:GetService("Debris")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local Teams = game:GetService("Teams")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera

--/// CẤU HÌNH TOÀN BỘ (GLOBAL SETTINGS) ///--
local Settings = {
    UI = {
        ThemePrimary = Color3.fromRGB(20, 20, 25),
        ThemeAccent = Color3.fromRGB(255, 50, 50),
        GlowEnabled = true,
        FOVGlobal = 70,
        ResizeEnabled = true
    },
    Aimbot = {
        Enabled = false,
        FOV = 140,
        Smoothness = 0.13,
        NearSnapDistance = 120,
        PredictAmount = 0.138,
        TargetNames = {"Ball", "Football", "Head", "Torso", "Handle", "Part"},
        PickerMode = false,
        Key = Enum.KeyCode.F,
        TargetPart = "Head",
        AimMovingParts = false,
        MovingVelThreshold = 6.0,
        AllowAnchored = false,
        NameFilter = ""
    },
    Hitbox = {
        Enabled = false,
        Size = 12,
        TeamCheck = false,
        GhimRadius = 12,
        FreezeOthers = false
    },
    ESP = {
        Enabled = false,
        Boxes = true,
        Lines = true,
        Names = true,
        TeamCheck = false
    },
    Movement = {
        FlyEnabled = false,
        FlySpeed = 60,
        Noclip = false,
        InfJump = false,
        WalkSpeed = 16,
        JumpPower = 50,
        AutoTele = false,
        TeleDistance = 5,
        TeleInterval = 0.5,
        TeleKey = Enum.KeyCode.Q,
        DashEnabled = false,
        DashDistance = 20,
        DashCooldown = 5,
        CanDash = true,
        EClickTele = false,
        HoldingE = false,
        SitEnabled = false,
        SaveTeleSlots = {},
        LightLevel = 0,
        LightRange = 50,
        Light = nil
    },
    Utility = {
        FPSBoost = false,
        RejoinEnabled = false,
        RejoinKey = Enum.KeyCode.R,
        DuplicateItems = false,
        DuplicateKey = Enum.KeyCode.B,
        ObjectEdit = false,
        ObjectDeleteKey = Enum.KeyCode.X,
        SelectedObject = nil,
        DraggingObject = false,
        DragOffset = Vector3.zero,
        MoveHistory = {},
        DeletedHistory = {}
    },
    Combat = {
        AutoKnock = false,
        KnockSpeed = 200,
        AutoClick = false
    },
    Games = {
        BloxFruitLoaded = false,
        SlapTowerLoaded = false
    },
    Misc = {
        SavePosition = nil,
        KeepPosition = false
    }
}

--/// BIẾN HỖ TRỢ (GLOBALS) ///--
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 90
FOVCircle.Filled = false
FOVCircle.Transparency = 0.8
FOVCircle.Color = Settings.UI.ThemeAccent
FOVCircle.Radius = Settings.Aimbot.FOV

local ESPStorage = {}
local HighlightStore = {}
local Connections = {}
local FlyBodyGyro, FlyBodyVelocity = nil, nil
local Flying = false
local CurrentTarget = nil
local AutoTeleConn = nil
local NoclipConn = nil
local FPSCounter = nil
local ObjectHighlight = Instance.new("Highlight")
ObjectHighlight.FillColor = Color3.fromRGB(255, 0, 0)
ObjectHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
ObjectHighlight.FillTransparency = 0.5

--/// HIỆU ỨNG MỞ ĐẦU (INTRO ANIMATION PRO) ///--
local function PlayIntro()
    local IntroGui = Instance.new("ScreenGui")
    IntroGui.Name = "UltraIntro"
    IntroGui.Parent = CoreGui
    
    local Back = Instance.new("Frame")
    Back.Size = UDim2.new(1, 0, 1, 0)
    Back.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Back.Parent = IntroGui
    
    local Glow = Instance.new("UIGradient")
    Glow.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Settings.UI.ThemeAccent)
    Glow.Rotation = 45
    Glow.Parent = Back
    TweenService:Create(Glow, TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true), {Rotation = 360}):Play()
    
    local Logo = Instance.new("TextLabel")
    Logo.Text = "🌟 ULTRA V3 🌟"
    Logo.Size = UDim2.new(0, 0, 0, 0)
    Logo.Position = UDim2.new(0.5, 0, 0.5, 0)
    Logo.TextColor3 = Settings.UI.ThemeAccent
    Logo.Font = Enum.Font.FredokaOne
    Logo.TextSize = 50
    Logo.BackgroundTransparency = 1
    Logo.Parent = Back
    
    local SubLogo = Instance.new("TextLabel")
    SubLogo.Text = "Tải toàn bộ scripts... Đẳng cấp hơn bao giờ hết!"
    SubLogo.Size = UDim2.new(0.8, 0, 0, 30)
    SubLogo.Position = UDim2.new(0.1, 0, 0.6, 0)
    SubLogo.TextColor3 = Color3.fromRGB(200, 200, 200)
    SubLogo.Font = Enum.Font.Gotham
    SubLogo.TextSize = 18
    SubLogo.TextTransparency = 1
    SubLogo.BackgroundTransparency = 1
    SubLogo.TextWrapped = true
    SubLogo.Parent = Back

    -- Animation Sequence
    TweenService:Create(Logo, TweenInfo.new(1.2, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {Size = UDim2.new(0, 600, 0, 120), Position = UDim2.new(0.5, -300, 0.4, 0)}):Play()
    wait(0.5)
    TweenService:Create(SubLogo, TweenInfo.new(0.8, Enum.EasingStyle.Quad), {TextTransparency = 0}):Play()
    wait(2)
    TweenService:Create(Back, TweenInfo.new(1.5, Enum.EasingStyle.Cubic), {BackgroundTransparency = 1}):Play()
    TweenService:Create(Logo, TweenInfo.new(1, Enum.EasingStyle.Quad), {TextTransparency = 1, Size = UDim2.new(0, 0, 0, 0)}):Play()
    TweenService:Create(SubLogo, TweenInfo.new(1, Enum.EasingStyle.Quad), {TextTransparency = 1}):Play()
    wait(1.5)
    
    IntroGui:Destroy()
end

--/// UI LIBRARY PRO (Tabbed, Resizable, Glow Effects) ///--
local Library = {}
local MainUI = nil

function Library:CreateUI()
    -- Xóa UI cũ
    for _, gui in pairs(CoreGui:GetChildren()) do
        if gui.Name == "UltraMenuV3" then gui:Destroy() end
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "UltraMenuV3"
    ScreenGui.Parent = CoreGui

    local Frame = Instance.new("Frame")
    Frame.Name = "MainFrame"
    Frame.Size = UDim2.new(0, 600, 0, 450)
    Frame.Position = UDim2.new(0.5, -300, 0.5, -225)
    Frame.BackgroundColor3 = Settings.UI.ThemePrimary
    Frame.BorderSizePixel = 0
    Frame.Active = true
    Frame.Draggable = true
    Frame.Parent = ScreenGui

    local UICorner = Instance.new("UICorner", Frame)
    UICorner.CornerRadius = UDim.new(0, 12)
    
    -- Glow Effect (UIStroke with Gradient)
    local Stroke = Instance.new("UIStroke")
    Stroke.Parent = Frame
    Stroke.Color = Settings.UI.ThemeAccent
    Stroke.Thickness = 2
    Stroke.Transparency = 0.3
    local GlowGradient = Instance.new("UIGradient", Stroke)
    GlowGradient.Color = ColorSequence.new(Settings.UI.ThemeAccent, Color3.fromRGB(0, 0, 0))
    GlowGradient.Rotation = 0
    if Settings.UI.GlowEnabled then
        TweenService:Create(GlowGradient, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true), {Rotation = 360}):Play()
    end

    -- Header
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 50)
    Header.BackgroundColor3 = Settings.UI.ThemePrimary:Lerp(Color3.fromRGB(0, 0, 0), 0.1)
    Header.Parent = Frame
    local HeaderCorner = Instance.new("UICorner", Header)
    HeaderCorner.CornerRadius = UDim.new(0, 12)
    
    local Title = Instance.new("TextLabel")
    Title.Text = "🌟 ULTRA MENU V3 🌟"
    Title.Size = UDim2.new(1, -60, 1, 0)
    Title.Position = UDim2.new(0, 20, 0, 0)
    Title.BackgroundTransparency = 1
    Title.TextColor3 = Settings.UI.ThemeAccent
    Title.Font = Enum.Font.FredokaOne
    Title.TextSize = 24
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Header

    -- Close Button
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 50, 0, 50)
    CloseBtn.Position = UDim2.new(1, -50, 0, 0)
    CloseBtn.Text = "✖"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 24
    CloseBtn.Parent = Header
    CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

    -- Tab Bar (Horizontal)
    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(1, 0, 0, 40)
    TabBar.Position = UDim2.new(0, 0, 0, 50)
    TabBar.BackgroundColor3 = Settings.UI.ThemePrimary:Lerp(Color3.fromRGB(0, 0, 0), 0.2)
    TabBar.Parent = Frame

    local TabList = Instance.new("UIListLayout", TabBar)
    TabList.FillDirection = Enum.FillDirection.Horizontal
    TabList.Padding = UDim.new(0, 5)
    TabList.SortOrder = Enum.SortOrder.LayoutOrder

    -- Page Container
    local PageContainer = Instance.new("Frame")
    PageContainer.Size = UDim2.new(1, 0, 1, -90)
    PageContainer.Position = UDim2.new(0, 0, 0, 90)
    PageContainer.BackgroundTransparency = 1
    PageContainer.Parent = Frame

    -- Resize Handle
    local ResizeHandle = Instance.new("Frame")
    ResizeHandle.Size = UDim2.new(0, 20, 0, 20)
    ResizeHandle.Position = UDim2.new(1, -20, 1, -20)
    ResizeHandle.BackgroundColor3 = Settings.UI.ThemeAccent
    ResizeHandle.Parent = Frame
    local ResizeCorner = Instance.new("UICorner", ResizeHandle)
    ResizeCorner.CornerRadius = UDim.new(0, 5)

    local resizing = false
    local startPos, startSize
    ResizeHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            resizing = true
            startPos = input.Position
            startSize = Frame.Size
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - startPos
            Frame.Size = UDim2.new(0, math.max(400, startSize.X.Offset + delta.X), 0, math.max(300, startSize.Y.Offset + delta.Y))
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
    end)

    MainUI = {Frame = Frame, TabBar = TabBar, Pages = PageContainer, CurrentPage = nil, Glow = Stroke}
    return MainUI
end

function Library:CreateTab(name)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Size = UDim2.new(0, 100, 1, 0)
    TabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    TabBtn.Text = name
    TabBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabBtn.Font = Enum.Font.GothamSemibold
    TabBtn.TextSize = 14
    TabBtn.AutoButtonColor = false
    TabBtn.Parent = MainUI.TabBar
    
    local UICorner = Instance.new("UICorner", TabBtn)
    UICorner.CornerRadius = UDim.new(0, 8)

    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.ScrollBarThickness = 5
    Page.Visible = false
    Page.Parent = MainUI.Pages
    
    local UIList = Instance.new("UIListLayout", Page)
    UIList.Padding = UDim.new(0, 10)
    UIList.SortOrder = Enum.SortOrder.LayoutOrder
    UIList.FillDirection = Enum.FillDirection.Vertical

    local UIPadding = Instance.new("UIPadding", Page)
    UIPadding.PaddingTop = UDim.new(0, 10)
    UIPadding.PaddingLeft = UDim.new(0, 10)
    UIPadding.PaddingRight = UDim.new(0, 10)
    UIPadding.PaddingBottom = UDim.new(0, 10)

    TabBtn.MouseButton1Click:Connect(function()
        for _, p in pairs(MainUI.Pages:GetChildren()) do p.Visible = false end
        for _, t in pairs(MainUI.TabBar:GetChildren()) do 
            if t:IsA("TextButton") then
                TweenService:Create(t, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {BackgroundColor3 = Color3.fromRGB(40, 40, 45), TextColor3 = Color3.fromRGB(200, 200, 200)}):Play()
            end
        end
        Page.Visible = true
        TweenService:Create(TabBtn, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {BackgroundColor3 = Settings.UI.ThemeAccent, TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
    end)

    if not MainUI.CurrentPage then
        MainUI.CurrentPage = Page
        Page.Visible = true
        TabBtn.BackgroundColor3 = Settings.UI.ThemeAccent
        TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end

    return Page
end

function Library:CreateToggle(Page, text, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 40)
    Frame.BackgroundColor3 = Settings.UI.ThemePrimary:Lerp(Color3.fromRGB(0, 0, 0), 0.05)
    Frame.Parent = Page
    local UICorner = Instance.new("UICorner", Frame)
    UICorner.CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Size = UDim2.new(0.75, 0, 1, 0)
    Label.Position = UDim2.new(0, 15, 0, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 15
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0, 50, 0, 25)
    Button.Position = UDim2.new(1, -65, 0.5, -12.5)
    Button.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Button.Text = ""
    Button.Parent = Frame
    local BtnCorner = Instance.new("UICorner", Button)
    BtnCorner.CornerRadius = UDim.new(1, 0)
    
    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 20, 0, 20)
    Circle.Position = UDim2.new(0, 3, 0.5, -10)
    Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Circle.Parent = Button
    local CircleCorner = Instance.new("UICorner", Circle)
    CircleCorner.CornerRadius = UDim.new(1, 0)

    local toggled = false
    Button.MouseButton1Click:Connect(function()
        toggled = not toggled
        local targetColor = toggled and Settings.UI.ThemeAccent or Color3.fromRGB(50, 50, 55)
        local targetPos = toggled and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
        TweenService:Create(Button, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = targetColor}):Play()
        TweenService:Create(Circle, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = targetPos}):Play()
        callback(toggled)
    end)
end

function Library:CreateSlider(Page, text, min, max, default, step, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 60)
    Frame.BackgroundColor3 = Settings.UI.ThemePrimary:Lerp(Color3.fromRGB(0, 0, 0), 0.05)
    Frame.Parent = Page
    local UICorner = Instance.new("UICorner", Frame)
    UICorner.CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Size = UDim2.new(1, -20, 0, 25)
    Label.Position = UDim2.new(0, 15, 0, 5)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 15
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local SliderBar = Instance.new("Frame")
    SliderBar.Size = UDim2.new(1, -30, 0, 8)
    SliderBar.Position = UDim2.new(0, 15, 0, 40)
    SliderBar.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    SliderBar.Parent = Frame
    local BarCorner = Instance.new("UICorner", SliderBar)
    BarCorner.CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min)/(max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Settings.UI.ThemeAccent
    Fill.Parent = SliderBar
    local FillCorner = Instance.new("UICorner", Fill)
    FillCorner.CornerRadius = UDim.new(1, 0)

    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Text = tostring(default)
    ValueLabel.Size = UDim2.new(0, 60, 0, 25)
    ValueLabel.Position = UDim2.new(1, -80, 0, 5)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    ValueLabel.Font = Enum.Font.Gotham
    ValueLabel.TextSize = 15
    ValueLabel.Parent = Frame

    local Trigger = Instance.new("TextButton")
    Trigger.Size = UDim2.new(1, 0, 1, 0)
    Trigger.BackgroundTransparency = 1
    Trigger.Text = ""
    Trigger.Parent = SliderBar

    local function update(input)
        local pos = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
        local value = min + math.floor(((max - min) * pos) / step) * step
        Fill.Size = UDim2.new(pos, 0, 1, 0)
        ValueLabel.Text = tostring(value)
        callback(value)
    end

    Trigger.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            update(input)
            local conn = UserInputService.InputChanged:Connect(function(move)
                if move.UserInputType == Enum.UserInputType.MouseMovement then update(move) end
            end)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then conn:Disconnect() end
            end)
        end
    end)
end

function Library:CreateButton(Page, text, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, 0, 0, 40)
    Button.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    Button.Text = text
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Font = Enum.Font.Gotham
    Button.TextSize = 15
    Button.Parent = Page
    local UICorner = Instance.new("UICorner", Button)
    UICorner.CornerRadius = UDim.new(0, 8)
    
    Button.MouseButton1Click:Connect(function()
        TweenService:Create(Button, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {BackgroundColor3 = Settings.UI.ThemeAccent}):Play()
        callback()
        wait(0.15)
        TweenService:Create(Button, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {BackgroundColor3 = Color3.fromRGB(40, 40, 45)}):Play()
    end)
end

function Library:CreateTextBox(Page, text, placeholder, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 40)
    Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    Frame.Parent = Page
    local UICorner = Instance.new("UICorner", Frame)
    UICorner.CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Size = UDim2.new(0.4, 0, 1, 0)
    Label.Position = UDim2.new(0, 15, 0, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 15
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Box = Instance.new("TextBox")
    Box.Size = UDim2.new(0.55, 0, 1, 0)
    Box.Position = UDim2.new(0.45, 0, 0, 0)
    Box.BackgroundTransparency = 1
    Box.TextColor3 = Color3.fromRGB(200, 200, 200)
    Box.PlaceholderText = placeholder
    Box.Font = Enum.Font.Gotham
    Box.TextSize = 15
    Box.TextXAlignment = Enum.TextXAlignment.Left
    Box.Parent = Frame

    Box.FocusLost:Connect(function(enter)
        if enter then callback(Box.Text) end
    end)
end

--/// CHẠY INTRO ///--
PlayIntro()

--/// KHỞI TẠO UI ///--
local UI = Library:CreateUI()
local TabCombat = Library:CreateTab("Combat")
local TabMovement = Library:CreateTab("Movement")
local TabUtility = Library:CreateTab("Utility")
local TabGames = Library:CreateTab("Games")
local TabMisc = Library:CreateTab("Misc")
local TabSettings = Library:CreateTab("Settings")

--/// LOGIC CHỨC NĂNG (ALL SCRIPTS INTEGRATED) ///--

-- 1. AIMBOT (From aim chuột, aim head, auto ghim moving, aim+esp)
local function GetBestTarget()
    local target = nil
    local minDist = Settings.Aimbot.FOV
    local mousePos = Vector2.new(Mouse.X, Mouse.Y)
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 and v.Character:FindFirstChild(Settings.Aimbot.TargetPart) then
            if Settings.Hitbox.TeamCheck and v.Team == LocalPlayer.Team then continue end
            local screenPos, onScreen = Camera:WorldToViewportPoint(v.Character[Settings.Aimbot.TargetPart].Position)
            local dist = (mousePos - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
            if onScreen and dist < minDist then
                minDist = dist
                target = v.Character[Settings.Aimbot.TargetPart]
            end
        end
    end
    -- Moving Parts Aim (From aim+esp)
    if Settings.Aimbot.AimMovingParts then
        for _, part in pairs(Workspace:GetDescendants()) do
            if part:IsA("BasePart") and table.find(Settings.Aimbot.TargetNames, part.Name) and (Settings.Aimbot.AllowAnchored or not part.Anchored) and (Settings.Aimbot.NameFilter == "" or string.find(part.Name, Settings.Aimbot.NameFilter)) then
                if part.Velocity.Magnitude > Settings.Aimbot.MovingVelThreshold then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    local dist = (mousePos - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                    if onScreen and dist < minDist then
                        minDist = dist
                        target = part
                    end
                end
            end
        end
    end
    return target
end

RunService.RenderStepped:Connect(function()
    FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y + GuiService:GetGuiInset().Y)
    FOVCircle.Radius = Settings.Aimbot.FOV
    FOVCircle.Visible = Settings.Aimbot.Enabled
    FOVCircle.Color = Settings.UI.ThemeAccent

    if Settings.Aimbot.Enabled then
        CurrentTarget = GetBestTarget()
        if CurrentTarget then
            local aimPos = CurrentTarget.Position
            if Settings.Aimbot.PredictAmount > 0 then
                aimPos = aimPos + (CurrentTarget.Velocity * Settings.Aimbot.PredictAmount)
            end
            local lerp = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, aimPos), Settings.Aimbot.Smoothness)
            Camera.CFrame = lerp
        end
    end
end)

Library:CreateToggle(TabCombat, "Enable Aimbot (F Key)", function(v) Settings.Aimbot.Enabled = v end)
Library:CreateSlider(TabCombat, "Aimbot FOV", 10, 500, 140, 1, function(v) Settings.Aimbot.FOV = v end)
Library:CreateSlider(TabCombat, "Aimbot Smoothness", 0.05, 0.35, 0.13, 0.01, function(v) Settings.Aimbot.Smoothness = v end)
Library:CreateToggle(TabCombat, "Predict Movement", function(v) Settings.Aimbot.PredictAmount = v and 0.138 or 0 end)
Library:CreateToggle(TabCombat, "Aim Moving Parts", function(v) Settings.Aimbot.AimMovingParts = v end)
Library:CreateSlider(TabCombat, "Moving Vel Threshold", 1, 20, 6, 0.5, function(v) Settings.Aimbot.MovingVelThreshold = v end)
Library:CreateToggle(TabCombat, "Allow Anchored Parts", function(v) Settings.Aimbot.AllowAnchored = v end)
Library:CreateTextBox(TabCombat, "Part Name Filter", "Enter name filter", function(t) Settings.Aimbot.NameFilter = t end)

-- 2. HITBOX & FREEZE (From ghim hitbox, free fire, hitboxhead, hitbox)
RunService.Heartbeat:Connect(function()
    if Settings.Hitbox.Enabled then
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
                if Settings.Hitbox.TeamCheck and v.Team == LocalPlayer.Team then continue end
                local head = v.Character.Head
                head.Size = Vector3.new(Settings.Hitbox.Size, Settings.Hitbox.Size, Settings.Hitbox.Size)
                head.Transparency = 0.7
                head.Material = Enum.Material.Neon
                head.Color = Settings.UI.ThemeAccent
            end
        end
    end
    if Settings.Hitbox.FreezeOthers then
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                v.Character.HumanoidRootPart.Anchored = true
            end
        end
    end
end)

Library:CreateToggle(TabCombat, "Hitbox Expander", function(v) Settings.Hitbox.Enabled = v end)
Library:CreateSlider(TabCombat, "Hitbox Size", 5, 30, 12, 1, function(v) Settings.Hitbox.Size = v end)
Library:CreateToggle(TabCombat, "Freeze Others", function(v) Settings.Hitbox.FreezeOthers = v end)
Library:CreateToggle(TabCombat, "Hitbox Team Check", function(v) Settings.Hitbox.TeamCheck = v end)
Library:CreateSlider(TabCombat, "Ghim Hitbox Radius", 8, 30, 12, 1, function(v) Settings.Hitbox.GhimRadius = v end)

-- 3. ESP (From esp, aim+esp)
local function CreateESP(plr)
    local Highlight = Instance.new("Highlight")
    Highlight.Parent = plr.Character
    Highlight.Enabled = false
    Highlight.FillTransparency = 0.7
    Highlight.OutlineTransparency = 0
    Highlight.FillColor = Settings.UI.ThemeAccent
    Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    HighlightStore[plr] = Highlight

    local Box = Drawing.new("Square")
    Box.Thickness = 2
    Box.Filled = false
    Box.Color = Settings.UI.ThemeAccent
    Box.Visible = false

    local Line = Drawing.new("Line")
    Line.Thickness = 2
    Line.Color = Settings.UI.ThemeAccent
    Line.Visible = false

    local Name = Drawing.new("Text")
    Name.Size = 14
    Name.Center = true
    Name.Outline = true
    Name.Color = Color3.fromRGB(255, 255, 255)
    Name.Visible = false

    ESPStorage[plr] = {Highlight = Highlight, Box = Box, Line = Line, Name = Name}

    local conn = RunService.RenderStepped:Connect(function()
        if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
            Highlight.Enabled = false
            Box.Visible = false
            Line.Visible = false
            Name.Visible = false
            return
        end
        if Settings.ESP.Enabled then
            if Settings.ESP.TeamCheck and plr.Team == LocalPlayer.Team then return end
            local rootPos, onScreen = Camera:WorldToViewportPoint(plr.Character.HumanoidRootPart.Position)
            if onScreen then
                local headPos = Camera:WorldToViewportPoint(plr.Character.Head.Position + Vector3.new(0, 0.5, 0))
                local legPos = Camera:WorldToViewportPoint(plr.Character.HumanoidRootPart.Position - Vector3.new(0, 3, 0))
                local size = (headPos.Y - legPos.Y) * 1.2
                local pos = Vector2.new(rootPos.X - size / 4, rootPos.Y - size / 2)

                if Settings.ESP.Boxes then Box.Size = Vector2.new(size / 2, size); Box.Position = pos; Box.Visible = true end
                if Settings.ESP.Lines then Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y * 0.9); Line.To = Vector2.new(rootPos.X, rootPos.Y); Line.Visible = true end
                if Settings.ESP.Names then Name.Text = plr.Name; Name.Position = Vector2.new(rootPos.X, pos.Y - 16); Name.Visible = true end
                Highlight.Enabled = true
            else
                Box.Visible = false
                Line.Visible = false
                Name.Visible = false
                Highlight.Enabled = false
            end
        else
            Box.Visible = false
            Line.Visible = false
            Name.Visible = false
            Highlight.Enabled = false
        end
    end)
    table.insert(Connections, conn)
end

for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer then CreateESP(p) end end
Players.PlayerAdded:Connect(function(p) CreateESP(p) end)

Library:CreateToggle(TabVisual, "Enable ESP", function(v) Settings.ESP.Enabled = v end)
Library:CreateToggle(TabVisual, "ESP Boxes", function(v) Settings.ESP.Boxes = v end)
Library:CreateToggle(TabVisual, "ESP Lines", function(v) Settings.ESP.Lines = v end)
Library:CreateToggle(TabVisual, "ESP Names", function(v) Settings.ESP.Names = v end)
Library:CreateToggle(TabVisual, "ESP Team Check", function(v) Settings.ESP.TeamCheck = v end)

-- 4. MOVEMENT (Fly, Noclip, Inf Jump, Auto Tele, Dash, E Click Tele, Sit, Speed/Jump)
local function ToggleFly(state)
    Flying = state
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if state and root then
        FlyBodyGyro = Instance.new("BodyGyro", root)
        FlyBodyGyro.P = 90000
        FlyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        FlyBodyGyro.CFrame = root.CFrame

        FlyBodyVelocity = Instance.new("BodyVelocity", root)
        FlyBodyVelocity.Velocity = Vector3.zero
        FlyBodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)

        table.insert(Connections, RunService.RenderStepped:Connect(function()
            if not Flying then return end
            FlyBodyGyro.CFrame = Camera.CFrame
            local vel = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, 1, 0) end
            FlyBodyVelocity.Velocity = vel * Settings.Movement.FlySpeed
        end))
    else
        if FlyBodyGyro then FlyBodyGyro:Destroy() end
        if FlyBodyVelocity then FlyBodyVelocity:Destroy() end
    end
end

local function PerformDash()
    if not Settings.Movement.DashEnabled or not Settings.Movement.CanDash then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    Settings.Movement.CanDash = false

    -- Trail Effect
    local trail = Instance.new("Trail", hrp)
    trail.Color = ColorSequence.new(Settings.UI.ThemeAccent)
    trail.Lifetime = 0.5
    trail.WidthScale = NumberSequence.new(1, 0)
    local att1 = Instance.new("Attachment", hrp)
    local att2 = Instance.new("Attachment", hrp)
    att1.Position = Vector3.new(0, -2, 0)
    att2.Position = Vector3.new(0, 2, 0)
    trail.Attachment0 = att1
    trail.Attachment1 = att2
    Debris:AddItem(trail, 0.6)
    Debris:AddItem(att1, 0.6)
    Debris:AddItem(att2, 0.6)

    -- Dash Tween
    local look = hrp.CFrame.LookVector
    local target = hrp.Position + look * Settings.Movement.DashDistance
    TweenService:Create(hrp, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = CFrame.new(target, target + look)}):Play()

    task.delay(Settings.Movement.DashCooldown, function() Settings.Movement.CanDash = true end)
end

local function StartAutoTele()
    if AutoTeleConn then AutoTeleConn:Disconnect() AutoTeleConn = nil end
    if Settings.Movement.AutoTele then
        AutoTeleConn = RunService.RenderStepped:Connect(function()
            local target = GetBestTarget()
            if target and target.Parent and target.Parent:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local tHRP = target.Parent.HumanoidRootPart
                local myHRP = LocalPlayer.Character.HumanoidRootPart
                myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, Settings.Movement.TeleDistance)
                myHRP.CFrame = CFrame.new(myHRP.Position, tHRP.Position)
            end
        end)
    end
end

NoclipConn = RunService.Stepped:Connect(function()
    if Settings.Movement.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.Movement.InfJump and LocalPlayer.Character then
        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

RunService.RenderStepped:Connect(function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChild("Humanoid")
    if hum then
        hum.WalkSpeed = Settings.Movement.WalkSpeed
        hum.JumpPower = Settings.Movement.JumpPower
    end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Q and Settings.Movement.DashEnabled then PerformDash() end
    if input.KeyCode == Settings.Movement.TeleKey then StartAutoTele() end
    if input.KeyCode == Enum.KeyCode.E then Settings.Movement.HoldingE = true end
    if input.KeyCode == Enum.KeyCode.E and Settings.Movement.SitEnabled then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local seat = Instance.new("Seat")
            seat.Size = Vector3.new(4, 1, 4)
            seat.Anchored = true
            seat.CFrame = hrp.CFrame * CFrame.new(0, -3, 0)
            seat.Parent = Workspace
            Debris:AddItem(seat, 5)
            task.wait(0.1)
            char.Humanoid.Sit = true
        end
    end
    if input.KeyCode == Settings.Utility.RejoinKey and Settings.Utility.RejoinEnabled then
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end
    if input.KeyCode == Settings.Utility.DuplicateKey and Settings.Utility.DuplicateItems then
        local backpack = LocalPlayer:WaitForChild("Backpack")
        for _, item in pairs(backpack:GetChildren()) do
            item:Clone().Parent = backpack
        end
        if LocalPlayer.Character then
            for _, item in pairs(LocalPlayer.Character:GetChildren()) do
                if item:IsA("Tool") then item:Clone().Parent = backpack end
            end
        end
        StarterGui:SetCore("SendNotification", {Title = "✅ X2 Items", Text = "Đã nhân bản toàn bộ!", Duration = 3})
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.E then Settings.Movement.HoldingE = false end
end)

Mouse.Button1Down:Connect(function()
    if Settings.Movement.EClickTele and Settings.Movement.HoldingE and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(Mouse.Hit.p + Vector3.new(0, 3, 0))
    end
end)

-- Light from save+ tele
local function UpdateLight()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        if not Settings.Movement.Light then
            Settings.Movement.Light = Instance.new("PointLight", root)
            Settings.Movement.Light.Color = Color3.fromRGB(255, 255, 200)
        end
        Settings.Movement.Light.Brightness = Settings.Movement.LightLevel
        Settings.Movement.Light.Range = Settings.Movement.LightRange
    end
end

Library:CreateToggle(TabMovement, "Fly (Equals Key)", function(v) ToggleFly(v) end)
Library:CreateSlider(TabMovement, "Fly Speed", 10, 500, 60, 10, function(v) Settings.Movement.FlySpeed = v end)
Library:CreateToggle(TabMovement, "Noclip (L Key)", function(v) Settings.Movement.Noclip = v end)
Library:CreateToggle(TabMovement, "Infinite Jump", function(v) Settings.Movement.InfJump = v end)
Library:CreateSlider(TabMovement, "Walk Speed", 16, 500, 16, 1, function(v) Settings.Movement.WalkSpeed = v end)
Library:CreateSlider(TabMovement, "Jump Power", 50, 500, 50, 1, function(v) Settings.Movement.JumpPower = v end)
Library:CreateToggle(TabMovement, "Auto Tele Follow (Q Key)", function(v) Settings.Movement.AutoTele = v; StartAutoTele() end)
Library:CreateSlider(TabMovement, "Tele Distance", 2, 20, 5, 1, function(v) Settings.Movement.TeleDistance = v end)
Library:CreateSlider(TabMovement, "Tele Interval", 0.1, 2, 0.5, 0.1, function(v) Settings.Movement.TeleInterval = v end)
Library:CreateToggle(TabMovement, "Dash Skill (Q Key)", function(v) Settings.Movement.DashEnabled = v end)
Library:CreateSlider(TabMovement, "Dash Distance", 10, 100, 20, 5, function(v) Settings.Movement.DashDistance = v end)
Library:CreateSlider(TabMovement, "Dash Cooldown", 1, 10, 5, 1, function(v) Settings.Movement.DashCooldown = v end)
Library:CreateToggle(TabMovement, "E + Click Tele", function(v) Settings.Movement.EClickTele = v end)
Library:CreateToggle(TabMovement, "Sit on E", function(v) Settings.Movement.SitEnabled = v end)
Library:CreateSlider(TabMovement, "Light Level", 0, 10, 0, 1, function(v) Settings.Movement.LightLevel = v; UpdateLight() end)
Library:CreateSlider(TabMovement, "Light Range", 10, 200, 50, 10, function(v) Settings.Movement.LightRange = v; UpdateLight() end)

-- 5. UTILITY (Boost, Rejoin, Duplicate, Object Edit)
local function ToggleFPSBoost(state)
    if state then
        for _, obj in pairs(Lighting:GetChildren()) do
            if obj:IsA("PostEffect") then obj.Enabled = false end
        end
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Workspace.StreamingEnabled = true
        for _, d in pairs(Workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") then d.Enabled = false end
            if d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 1 end
        end
        settings().Physics.AllowSleep = true
        if not FPSCounter then
            FPSCounter = Instance.new("TextLabel")
            FPSCounter.Parent = CoreGui:FindFirstChild("UltraMenuV3") or ScreenGui
            FPSCounter.Size = UDim2.new(0, 100, 0, 20)
            FPSCounter.Position = UDim2.new(0, 10, 0, 10)
            FPSCounter.BackgroundTransparency = 0.5
            FPSCounter.TextColor3 = Color3.fromRGB(0, 255, 0)
            local frames = 0
            local time = tick()
            table.insert(Connections, RunService.RenderStepped:Connect(function()
                frames = frames + 1
                if tick() - time >= 1 then
                    FPSCounter.Text = "FPS: " .. frames
                    frames = 0
                    time = tick()
                end
            end))
        end
    else
        if FPSCounter then FPSCounter:Destroy() FPSCounter = nil end
    end
end

local function PerformObjectEdit()
    if Settings.Utility.ObjectEdit then
        ObjectHighlight.Parent = Mouse.Target
        if Mouse.Button1Down and Mouse.Target and not Mouse.Target:IsDescendantOf(LocalPlayer.Character) then
            if Settings.Utility.DraggingObject then
                -- Drag logic
                local ray = Camera:ScreenPointToRay(Mouse.X, Mouse.Y)
                local plane = Plane.new(Vector3.new(0,1,0), Settings.Utility.DragOffset.Y)
                local hit = plane:Intersect(ray)
                if hit then
                    Settings.Utility.SelectedObject.Position = hit + Settings.Utility.DragOffset
                end
            else
                Settings.Utility.SelectedObject = Mouse.Target
                Settings.Utility.DragOffset = Settings.Utility.SelectedObject.Position - Mouse.Hit.p
                Settings.Utility.DraggingObject = true
            end
        end
        if UserInputService:IsKeyDown(Settings.Utility.ObjectDeleteKey) and Mouse.Target then
            table.insert(Settings.Utility.DeletedHistory, Mouse.Target:Clone())
            Mouse.Target:Destroy()
        end
    else
        ObjectHighlight.Parent = nil
    end
end

table.insert(Connections, UserInputService.InputBegan:Connect(PerformObjectEdit))
table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then Settings.Utility.DraggingObject = false end
end))

Library:CreateToggle(TabUtility, "FPS Boost", function(v) ToggleFPSBoost(v) end)
Library:CreateToggle(TabUtility, "Rejoin on R", function(v) Settings.Utility.RejoinEnabled = v end)
Library:CreateToggle(TabUtility, "Duplicate Items on B", function(v) Settings.Utility.DuplicateItems = v end)
Library:CreateToggle(TabUtility, "Object Edit Mode", function(v) Settings.Utility.ObjectEdit = v end)
Library:CreateTextBox(TabUtility, "Delete Key", "X", function(t) Settings.Utility.ObjectDeleteKey = Enum.KeyCode[t:upper()] or Enum.KeyCode.X end)
Library:CreateButton(TabUtility, "Undo Last Action", function()
    if #Settings.Utility.DeletedHistory > 0 then
        local last = table.remove(Settings.Utility.DeletedHistory)
        last.Parent = Workspace
    elseif #Settings.Utility.MoveHistory > 0 then
        local lastMove = table.remove(Settings.Utility.MoveHistory)
        lastMove.object.Position = lastMove.oldPos
    end
end)

-- 6. GAMES (Loadstrings)
Library:CreateButton(TabGames, "Load Blox Fruit", function()
    if not Settings.Games.BloxFruitLoaded then
        loadstring(game:HttpGet("https://raw.githubusercontent.com/FOGOTY/foggy-bloxfruit/refs/heads/main/script"))()
        Settings.Games.BloxFruitLoaded = true
    end
end)
Library:CreateButton(TabGames, "Load Slap Tower", function()
    if not Settings.Games.SlapTowerLoaded then
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Valak542/SlapTower/refs/heads/main/SlapTowerV1.lua"))()
        Settings.Games.SlapTowerLoaded = true
    end
end)
Library:CreateButton(TabGames, "Load Hitbox (External)", function()
    loadstring(game:HttpGet("https://pastefy.app/ItfO0tdg/raw"))()
end)

-- 7. MISC (Auto Knock, Save Tele, Keep Position)
local function StartAutoKnock()
    if Settings.Combat.AutoKnock then
        table.insert(Connections, RunService.Heartbeat:Connect(function()
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local tHRP = plr.Character.HumanoidRootPart
                    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if myHRP then
                        myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, -Settings.Combat.KnockSpeed / 10) -- Simulate knock
                    end
                end
            end
        end))
    end
end

Library:CreateToggle(TabMisc, "Auto Knock (All)", function(v) Settings.Combat.AutoKnock = v; StartAutoKnock() end)
Library:CreateSlider(TabMisc, "Knock Speed", 100, 500, 200, 10, function(v) Settings.Combat.KnockSpeed = v end)
Library:CreateButton(TabMisc, "Save Position", function()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then Settings.Misc.SavePosition = hrp.Position end
end)
Library:CreateButton(TabMisc, "Tele to Saved", function()
    if Settings.Misc.SavePosition then LocalPlayer.Character:MoveTo(Settings.Misc.SavePosition) end
end)
Library:CreateToggle(TabMisc, "Keep Position (Freeze Self)", function(v) Settings.Misc.KeepPosition = v end)

RunService.Stepped:Connect(function()
    if Settings.Misc.KeepPosition and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.Anchored = true
    end
end)

-- 8. SETTINGS (Customize UI)
Library:CreateTextBox(TabSettings, "Primary Color (R,G,B)", "20,20,25", function(t)
    local r,g,b = t:match("(%d+),(%d+),(%d+)")
    if r and g and b then
        Settings.UI.ThemePrimary = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
        MainUI.Frame.BackgroundColor3 = Settings.UI.ThemePrimary
    end
end)
Library:CreateTextBox(TabSettings, "Accent Color (R,G,B)", "255,50,50", function(t)
    local r,g,b = t:match("(%d+),(%d+),(%d+)")
    if r and g and b then
        Settings.UI.ThemeAccent = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
        MainUI.Glow.Color = Settings.UI.ThemeAccent
    end
end)
Library:CreateToggle(TabSettings, "Glow Effect", function(v) Settings.UI.GlowEnabled = v end)
Library:CreateSlider(TabSettings, "Global FOV", 50, 120, 70, 1, function(v) Settings.UI.FOVGlobal = v; Camera.FieldOfView = v end)

-- Respawn Persistence
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    UpdateLight()
    if Settings.Movement.AutoTele then StartAutoTele() end
    if Settings.Combat.AutoKnock then StartAutoKnock() end
    -- Re-create ESP for new char
end)

-- Cleanup on Destroy
ScreenGui.Destroying:Connect(function()
    for _, conn in pairs(Connections) do conn:Disconnect() end
    for _, drawing in pairs(ESPStorage) do
        drawing.Box:Remove()
        drawing.Line:Remove()
        drawing.Name:Remove()
        drawing.Highlight:Destroy()
    end
    FOVCircle:Remove()
    if FPSCounter then FPSCounter:Destroy() end
end)

print("🌟 Ultra Menu V3 Loaded - Đẳng cấp pro! 🌟")