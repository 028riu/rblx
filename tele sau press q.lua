-- ⚙️ Global Auto Tele Follow V16 (Screen Flash Effects, Dynamic UI & Target HealthBar)
-- Place in StarterPlayerScripts (LocalScript)

local player = game.Players.LocalPlayer
local runService = game:GetService("RunService")
local starterGui = game:GetService("StarterGui")
local tweenService = game:GetService("TweenService")

-- Biến trạng thái ban đầu
local autoFollowEnabled = true
local autoClickEnabled = false 
local scanInterval = 2.0 
local forceRescan = false 

-- Cấu hình hệ thống An toàn (200, 1000, 200)
local safeCoords = Vector3.new(200, 1000, 200) 
local isRetreating = false 
local lastMyHealth = 100 
local damageCount = 0 
local safeCage = {} 

-- 🚫 Hệ thống Danh sách đen tạm thời (Time Out 7 giây)
local blacklistedTargets = {}

local function addToBlacklist(targetHRP)
	blacklistedTargets[targetHRP] = os.clock() + 8.0
end

local function isBlacklisted(targetHRP)
	if blacklistedTargets[targetHRP] then
		if os.clock() < blacklistedTargets[targetHRP] then
			return true
		else
			blacklistedTargets[targetHRP] = nil 
		end
	end
	return false
end

-- 🧠 Hàm lấy nhân vật của chính mình bảo đảm chính xác
local function getChar()
	local char = player.Character or player.CharacterAdded:Wait()
	return char, char:WaitForChild("HumanoidRootPart", 5)
end

-- 📢 Hàm gửi thông báo hệ thống mượt mà
local function sendNotify(title, text, duration)
	pcall(function()
		starterGui:SetCore("SendNotification", {
			Title = title,
			Text = text,
			Duration = duration or 1.5
		})
	end)
end

-- 📺 TẠO HIỆU ỨNG VIỀN MÀN HÌNH (VIGNETTE EFFECTS)
local screenGuiFX = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGuiFX.Name = "TeleFollowFX_V16"
screenGuiFX.IgnoreGuiInset = true

local flashFrame = Instance.new("ImageLabel", screenGuiFX)
flashFrame.Size = UDim2.new(1, 0, 1, 0)
flashFrame.BackgroundTransparency = 1
flashFrame.Image = "rbxassetid://13470248234" -- Texture Vignette mờ viền màn hình
flashFrame.ImageColor3 = Color3.fromRGB(0, 0, 0)
flashFrame.ImageTransparency = 1

local function flashScreen(color)
	flashFrame.ImageColor3 = color
	flashFrame.ImageTransparency = 0.3
	tweenService:Create(flashFrame, TweenInfo.new(0.5), {ImageTransparency = 1}):Play()
end

-- 🧭 UI SETUP (MENU CHÍNH)
local gui = Instance.new("ScreenGui")
gui.Name = "GlobalTeleFollowUI_V16"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 240, 0, 190) 
frame.Position = UDim2.new(0.7, 0, 0.6, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

local uiStroke = Instance.new("UIStroke", frame)
uiStroke.Thickness = 2
uiStroke.Color = Color3.fromRGB(60, 60, 60)

local toggleGuiBtn = Instance.new("TextButton", gui)
toggleGuiBtn.Size = UDim2.new(0, 100, 0, 30)
toggleGuiBtn.Position = UDim2.new(0, 10, 0, 10)
toggleGuiBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
toggleGuiBtn.TextColor3 = Color3.new(1, 1, 1)
toggleGuiBtn.Text = "Ẩn Menu"
toggleGuiBtn.Font = Enum.Font.SourceSansBold
toggleGuiBtn.TextSize = 14
toggleGuiBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
	toggleGuiBtn.Text = frame.Visible and "Ẩn Menu" or "Hiện Menu"
end)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "🛡️ Safe Box Tele V16"
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true

-- Các UI Component con bên trong Menu
local distBox = Instance.new("TextBox", frame)
distBox.Text = "5"
distBox.Position = UDim2.new(0, 110, 0, 40)
distBox.Size = UDim2.new(0, 120, 0, 25)
distBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
distBox.TextColor3 = Color3.new(1,1,1)
distBox.TextScaled = true

local distLabel = Instance.new("TextLabel", frame)
distLabel.Text = "Distance:"
distLabel.Position = UDim2.new(0, 10, 0, 40)
distLabel.Size = UDim2.new(0, 80, 0, 25)
distLabel.BackgroundTransparency = 1
distLabel.TextColor3 = Color3.new(1,1,1)
distLabel.TextScaled = true

local clickBtn = Instance.new("TextButton", frame)
clickBtn.Position = UDim2.new(0, 10, 0, 110)
clickBtn.Size = UDim2.new(0, 220, 0, 30)
clickBtn.Font = Enum.Font.SourceSansBold
clickBtn.TextSize = 15
clickBtn.TextColor3 = Color3.new(1,1,1)

local function updateClickBtn()
	if autoClickEnabled then
		clickBtn.Text = "Auto Click: ON"
		clickBtn.BackgroundColor3 = Color3.fromRGB(140, 20, 180)
	else
		clickBtn.Text = "Auto Click: OFF"
		clickBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	end
end
updateClickBtn()
clickBtn.MouseButton1Click:Connect(function() autoClickEnabled = not autoClickEnabled updateClickBtn() end)

local statusBtn = Instance.new("TextButton", frame)
statusBtn.Position = UDim2.new(0, 10, 0, 145)
statusBtn.Size = UDim2.new(0, 220, 0, 35)
statusBtn.Font = Enum.Font.SourceSansBold
statusBtn.TextSize = 16
statusBtn.TextColor3 = Color3.new(1,1,1)

local function updateStatusBtn()
	if autoFollowEnabled then
		statusBtn.Text = "SYSTEM: ACTIVE"
		statusBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
	else
		statusBtn.Text = "SYSTEM: DISABLED"
		statusBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
	end
end
updateStatusBtn()
statusBtn.MouseButton1Click:Connect(function() autoFollowEnabled = not autoFollowEnabled updateStatusBtn() end)


-- 🎯 THANH MÁU ẢO TRÊN ĐẦU MỤC TIÊU ĐANG TRUY SÁT
local targetHpGui = Instance.new("BillboardGui")
targetHpGui.Name = "HuntingTargetBar"
targetHpGui.Size = UDim2.new(0, 140, 0, 45)
targetHpGui.AlwaysOnTop = true
targetHpGui.ExtentsOffset = Vector3.new(0, 3.5, 0)

local targetNameLabel = Instance.new("TextLabel", targetHpGui)
targetNameLabel.Size = UDim2.new(1, 0, 0, 20)
targetNameLabel.BackgroundTransparency = 1
targetNameLabel.TextColor3 = Color3.fromRGB(255, 0, 0) -- Tên mục tiêu màu ĐỎ rực
targetNameLabel.Font = Enum.Font.SourceSansBold
targetNameLabel.TextSize = 14
targetNameLabel.TextStrokeTransparency = 0

local hpBg = Instance.new("Frame", targetHpGui)
hpBg.Size = UDim2.new(1, 0, 0, 8)
hpBg.Position = UDim2.new(0, 0, 0, 22)
hpBg.BackgroundColor3 = Color3.fromRGB(50, 0, 0)

local hpFill = Instance.new("Frame", hpBg)
hpFill.Size = UDim2.new(1, 0, 1, 0)
hpFill.BackgroundColor3 = Color3.fromRGB(255, 0, 50)
hpFill.BorderSizePixel = 0

local function updateTargetHealthBar(targetHRP, humanoid)
	if humanoid and targetHRP then
		targetNameLabel.Text = "🎯 " .. targetHRP.Parent.Name
		local healthPercent = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
		hpFill.Size = UDim2.new(healthPercent, 0, 1, 0)
		targetHpGui.Adornee = targetHRP
		targetHpGui.Parent = workspace
	else
		targetHpGui.Parent = nil
	end
end


-- 🔍 THUẬT TOÁN QUÉT SÂU BYPASS: Luôn chọn người ít % máu nhất trong server
local function getBestTargetOnMap()
	local lowestHpPercent = math.huge
	local bestTargetHRP = nil

	for _, other in pairs(game.Players:GetPlayers()) do
		if other ~= player then
			local char = other.Character
			if not char and other.CharacterAppearanceLoaded then
				for _, v in pairs(workspace:GetDescendants()) do
					if v:IsA("Model") and v.Name == other.Name and v:FindFirstChild("Humanoid") then
						char = v
						break
					end
				end
			end

			if char then
				local humanoid = char:FindFirstChildOfClass("Humanoid")
				local hrp = char:FindFirstChild("HumanoidRootPart")
				
				if hrp and humanoid and humanoid.Health > 0 and not isBlacklisted(hrp) then
					local currentHpPercent = humanoid.Health / humanoid.MaxHealth
					
					if currentHpPercent < lowestHpPercent then
						lowestHpPercent = currentHpPercent
						bestTargetHRP = hrp
					end
				end
			end
		end
	end
	return bestTargetHRP
end

-- ⚙️ Hệ thống bám đuôi bằng RenderStepped
local currentTarget = nil
local isFollowing = false
local followConn = nil
local followStartTime = 0 
local nextGreenFlash = 0

local function stopFollow()
	isFollowing = false
	currentTarget = nil
	targetHpGui.Parent = nil -- Ẩn thanh máu ảo khi dừng theo dõi
	if followConn then followConn:Disconnect() followConn = nil end
end

-- 📦 Hộp vuông bảo vệ màu XANH LÁ CÂY tại (200, 1000, 200)
local function createSafeBox()
	if #safeCage == 0 then
		local boxSize = 12
		local thick = 1
		local wallData = {
			{Size = Vector3.new(boxSize, thick, boxSize), Pos = Vector3.new(0, -3, 0)}, -- Sàn
			{Size = Vector3.new(boxSize, thick, boxSize), Pos = Vector3.new(0, boxSize - 3, 0)}, -- Trần
			{Size = Vector3.new(thick, boxSize, boxSize), Pos = Vector3.new(boxSize/2, boxSize/2 - 3, 0)}, 
			{Size = Vector3.new(thick, boxSize, boxSize), Pos = Vector3.new(-boxSize/2, boxSize/2 - 3, 0)}, 
			{Size = Vector3.new(boxSize, boxSize, thick), Pos = Vector3.new(0, boxSize/2 - 3, boxSize/2)}, 
			{Size = Vector3.new(boxSize, boxSize, thick), Pos = Vector3.new(0, boxSize/2 - 3, -boxSize/2)}, 
		}
		
		for _, data in pairs(wallData) do
			local wall = Instance.new("Part")
			wall.Size = data.Size
			wall.Position = safeCoords + data.Pos
			wall.Anchored = true
			wall.Transparency = 0.5 
			wall.Color = Color3.fromRGB(0, 255, 0) -- ĐỔI THÀNH MÀU XANH LÁ CÂY THEO YÊU CẦU
			wall.Material = Enum.Material.Neon
			wall.Parent = workspace
			table.insert(safeCage, wall)
		end
	end
end

local function removeSafeBox()
	for _, wall in pairs(safeCage) do if wall then wall:Destroy() end end
	safeCage = {}
end

local function startFollow(target)
	isFollowing = true
	currentTarget = target
	followStartTime = os.clock() 
	if followConn then followConn:Disconnect() end

	followConn = runService.RenderStepped:Connect(function()
		local myChar, myRoot = getChar()
		local myHumanoid = myChar:FindFirstChildOfClass("Humanoid")
		
		if myHumanoid and myRoot then
			local myHpPercent = myHumanoid.Health / myHumanoid.MaxHealth
			
			-- 🛡️ CHẾ ĐỘ HỒI MÁU KHẨN CẤP (<45% HP)
			if myHpPercent < 0.45 or isRetreating then
				if not isRetreating then
					sendNotify("🚨 LOW HEALTH", "Đang rút lui về Hộp an toàn...", 2.0)
				end
				stopFollow()
				isRetreating = true
				createSafeBox() 
				
				-- 🟢 BIẾN ĐỔI GUI UI THÀNH MÀU XANH LÁ CÂY / VIỀN XANH LÁ / TEXT "ĐANG HỒI MÁU"
				frame.BackgroundColor3 = Color3.fromRGB(20, 60, 20)
				uiStroke.Color = Color3.fromRGB(0, 255, 100)
				title.Text = "🟢 ĐANG HỒI MÁU..."
				title.TextColor3 = Color3.fromRGB(0, 255, 150)
				
				-- 🟢 LIÊN TỤC CHỚP NHÁY VIỀN XANH LÁ TRÊN MÀN HÌNH KHI TRONG HỘP
				if os.clock() > nextGreenFlash then
					flashScreen(Color3.fromRGB(0, 255, 50))
					nextGreenFlash = os.clock() + 0.8
				end

				myRoot.AssemblyLinearVelocity = Vector3.new(0,0,0) 
				myRoot.CFrame = CFrame.new(safeCoords) 
				
				-- Hồi đủ >=75% máu thì trả lại trạng thái cũ và đi săn tiếp
				if myHpPercent >= 0.75 then
					removeSafeBox() 
					isRetreating = false
					forceRescan = true 
					
					-- Trả UI Menu về màu gốc ban đầu
					frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
					uiStroke.Color = Color3.fromRGB(60, 60, 60)
					title.Text = "🛡️ Safe Box Tele V16"
					title.TextColor3 = Color3.new(1, 1, 1)
					
					sendNotify("⚔️ READY", "Hồi phục hoàn tất! Tiếp tục đi săn...", 2.0)
				end
				return
			end

			-- 🛡️ NHẬN SÁT THƯƠNG: Chớp màn hình ĐỎ và tự động đổi mục tiêu
			if myHumanoid.Health < lastMyHealth then
				flashScreen(Color3.fromRGB(255, 0, 0)) -- Viền màn hình hiện MÀU ĐỎ khi dính đòn
				damageCount = damageCount + 1
				lastMyHealth = myHumanoid.Health
				if damageCount >= 2 then
					damageCount = 0 
					stopFollow()
					forceRescan = true 
					sendNotify("⚠️ WARNING", "Nhận sát thương liên tiếp! Đổi mục tiêu...", 1.5)
					return
				end
			elseif myHumanoid.Health > lastMyHealth then
				lastMyHealth = myHumanoid.Health
				damageCount = 0
			end
		end

		-- Giữ liên kết và cập nhật thanh máu lơ lửng trên đầu kẻ truy sát
		local targetModel = currentTarget and currentTarget.Parent
		local humanoid = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
		
		if not isFollowing or not targetModel or not humanoid or humanoid.Health <= 0 then
			stopFollow()
			forceRescan = true 
			return
		end
		
		-- Đồng bộ thanh máu đỏ lơ lửng bám đuôi theo kẻ địch
		updateTargetHealthBar(currentTarget, humanoid)
		
		if os.clock() - followStartTime >= 7.0 then
			addToBlacklist(currentTarget) 
			stopFollow()
			forceRescan = true
			sendNotify("⏱️ TIME OUT", "Mục tiêu quá dai máu, đang đổi người...", 1.5)
			return
		end
		
		local offset = tonumber(distBox.Text) or 5
		local t = currentTarget
		local backVec = t.CFrame.LookVector * -offset
		local targetPos = t.Position + backVec
		
		if myRoot then
			myRoot.CFrame = CFrame.new(targetPos, targetPos + t.CFrame.LookVector)
		end
	end)
end

-- 🖱️ Cơ chế Auto Click mượt bằng Heartbeat
runService.Heartbeat:Connect(function()
	if autoClickEnabled and autoFollowEnabled and isFollowing and currentTarget and not isRetreating then
		local currentTool = player.Character and player.Character:FindFirstChildOfClass("Tool")
		if currentTool then
			currentTool:Activate()
		else
			if mouse1click then mouse1click() end
		end
	end
end)

-- 🕒 Vòng lặp chính quản lý quét map liên tục 
task.spawn(function()
	while true do
		local timer = 0
		while timer < scanInterval and not forceRescan do
			task.wait(0.1)
			timer = timer + 0.1
			
			local myChar, _ = getChar()
			local myHumanoid = myChar and myChar:FindFirstChildOfClass("Humanoid")
			if myHumanoid and isRetreating then
				if (myHumanoid.Health / myHumanoid.MaxHealth) >= 0.75 then
					removeSafeBox()
					isRetreating = false
					forceRescan = true
					
					frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
					uiStroke.Color = Color3.fromRGB(60, 60, 60)
					title.Text = "🛡️ Safe Box Tele V16"
					title.TextColor3 = Color3.new(1, 1, 1)
				end
			end
		end
		forceRescan = false 
		
		if autoFollowEnabled and not isRetreating then
			local target = getBestTargetOnMap()
			if target then
				if currentTarget ~= target then
					startFollow(target)
					
					local hp = target.Parent:FindFirstChildOfClass("Humanoid").Health
					local maxHp = target.Parent:FindFirstChildOfClass("Humanoid").MaxHealth
					local hpPercent = math.round((hp / maxHp) * 100)
					sendNotify("🎯 TARGET LOCKED", target.Parent.Name .. " (" .. hpPercent .. "% HP)", 1.5)
				end
			else
				stopFollow()
			end
		else
			if not isRetreating then stopFollow() end
		end
	end
end)