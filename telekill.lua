-- ⚙️ Global Auto Tele Follow V5 (Priority < 50% HP & Fast Target Switch)
-- Place in StarterPlayerScripts (LocalScript)

local player = game.Players.LocalPlayer
local runService = game:GetService("RunService")
local camera = workspace.CurrentCamera

-- Biến trạng thái ban đầu
local autoFollowEnabled = true
local scanInterval = 5.0 -- Mặc định quét mỗi 5 giây
local forceRescan = false -- Biến tín hiệu quét lập tức khi mục tiêu chết

-- 🧠 Hàm lấy nhân vật
local function getChar()
	local char = player.Character or player.CharacterAdded:Wait()
	return char, char:WaitForChild("HumanoidRootPart")
end

-- 🧭 UI setup (menu)
local gui = Instance.new("ScreenGui")
gui.Name = "GlobalTeleFollowUI_V5"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- 🔴 Nút Bật/Tắt hiển thị MENU (GUI ON/OFF)
local toggleGuiBtn = Instance.new("TextButton", gui)
toggleGuiBtn.Size = UDim2.new(0, 100, 0, 30)
toggleGuiBtn.Position = UDim2.new(0, 10, 0, 10)
toggleGuiBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
toggleGuiBtn.TextColor3 = Color3.new(1, 1, 1)
toggleGuiBtn.Text = "Ẩn Menu"
toggleGuiBtn.Font = Enum.Font.SourceSansBold
toggleGuiBtn.TextSize = 14

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 240, 0, 150) 
frame.Position = UDim2.new(0.7, 0, 0.6, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

-- Lắng nghe sự kiện bấm nút Ẩn/Hiện GUI
toggleGuiBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
	toggleGuiBtn.Text = frame.Visible and "Ẩn Menu" or "Hiện Menu"
end)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "⚡ Priority Tele Config"
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true

-- 1. TextBox Khoảng cách (Distance)
local distLabel = Instance.new("TextLabel", frame)
distLabel.Text = "Distance:"
distLabel.Position = UDim2.new(0, 10, 0, 40)
distLabel.Size = UDim2.new(0, 80, 0, 25)
distLabel.BackgroundTransparency = 1
distLabel.TextColor3 = Color3.new(1,1,1)
distLabel.TextScaled = true

local distBox = Instance.new("TextBox", frame)
distBox.Text = "5"
distBox.Position = UDim2.new(0, 110, 0, 40)
distBox.Size = UDim2.new(0, 120, 0, 25)
distBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
distBox.TextColor3 = Color3.new(1,1,1)
distBox.TextScaled = true

-- 2. TextBox Thời gian (Scan Interval) kèm nút + / -
local timeLabel = Instance.new("TextLabel", frame)
timeLabel.Text = "Interval (s):"
timeLabel.Position = UDim2.new(0, 10, 0, 75)
timeLabel.Size = UDim2.new(0, 80, 0, 25)
timeLabel.BackgroundTransparency = 1
timeLabel.TextColor3 = Color3.new(1,1,1)
timeLabel.TextScaled = true

local minusBtn = Instance.new("TextButton", frame)
minusBtn.Text = "-"
minusBtn.Position = UDim2.new(0, 110, 0, 75)
minusBtn.Size = UDim2.new(0, 25, 0, 25)
minusBtn.BackgroundColor3 = Color3.fromRGB(70, 30, 30)
minusBtn.TextColor3 = Color3.new(1,1,1)
minusBtn.Font = Enum.Font.SourceSansBold
minusBtn.TextSize = 18

local timeBox = Instance.new("TextBox", frame)
timeBox.Text = tostring(scanInterval)
timeBox.Position = UDim2.new(0, 140, 0, 75)
timeBox.Size = UDim2.new(0, 60, 0, 25)
timeBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
timeBox.TextColor3 = Color3.new(1,1,1)
timeBox.TextScaled = true

local plusBtn = Instance.new("TextButton", frame)
plusBtn.Text = "+"
plusBtn.Position = UDim2.new(0, 205, 0, 75)
plusBtn.Size = UDim2.new(0, 25, 0, 25)
plusBtn.BackgroundColor3 = Color3.fromRGB(30, 70, 30)
plusBtn.TextColor3 = Color3.new(1,1,1)
plusBtn.Font = Enum.Font.SourceSansBold
plusBtn.TextSize = 18

-- Cập nhật giá trị thời gian khi nhập trực tiếp
timeBox.FocusLost:Connect(function()
	local val = tonumber(timeBox.Text)
	if val and val > 0.1 then
		scanInterval = val
	else
		timeBox.Text = tostring(scanInterval)
	end
end)

-- Sự kiện nút Trừ mili giây (-100ms)
minusBtn.MouseButton1Click:Connect(function()
	if scanInterval > 0.2 then
		scanInterval = math.round((scanInterval - 0.1) * 10) / 10
		timeBox.Text = tostring(scanInterval)
	end
end)

-- Sự kiện nút Cộng mili giây (+100ms)
plusBtn.MouseButton1Click:Connect(function()
	scanInterval = math.round((scanInterval + 0.1) * 10) / 10
	timeBox.Text = tostring(scanInterval)
end)

-- 3. Nút On/Off trạng thái hack
local statusBtn = Instance.new("TextButton", frame)
statusBtn.Position = UDim2.new(0, 10, 0, 110)
statusBtn.Size = UDim2.new(0, 220, 0, 30)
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

statusBtn.MouseButton1Click:Connect(function()
	autoFollowEnabled = not autoFollowEnabled
	updateStatusBtn()
end)

-- 🧍‍♂️ Check model có phải nhân vật thật
local function isCharacterModel(model)
	if not model or not model:IsA("Model") then return false end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp then return false end
	local hasBody = model:FindFirstChild("Head") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	if not hasBody then return false end
	for _, p in pairs(game.Players:GetPlayers()) do
		if p.Character == model then return true end
	end
	return false
end

-- 🔍 Quét TOÀN BỘ MAP - Ưu tiên người di chuyển dưới < 50% HP
local function getBestTargetOnMap()
	local _, myHRP = getChar()
	
	local lowHpClosest, lowHpDist = nil, math.huge
	local normalClosest, normalDist = nil, math.huge

	for _, other in pairs(game.Players:GetPlayers()) do
		if other ~= player and other.Character and isCharacterModel(other.Character) then
			local humanoid = other.Character:FindFirstChildOfClass("Humanoid")
			local hrp = other.Character:FindFirstChild("HumanoidRootPart")
			
			if hrp and humanoid and humanoid.Health > 0 then
				-- Chỉ quét người đang di chuyển (Vận tốc > 1)
				local velocity = hrp.AssemblyLinearVelocity.Magnitude
				if velocity > 1 then 
					local dist = (hrp.Position - myHRP.Position).Magnitude
					local isLowHp = (humanoid.Health / humanoid.MaxHealth) < 0.5

					if isLowHp then
						-- Nhóm ưu tiên thấp máu (< 50% HP)
						if dist < lowHpDist then
							lowHpDist = dist
							lowHpClosest = hrp
						end
					else
						-- Nhóm máu bình thường
						if dist < normalDist then
							normalDist = dist
							normalClosest = hrp
						end
					end
				end
			end
		end
	end
	
	-- Trả về mục tiêu ít máu trước, nếu không có ai mới trả về mục tiêu bình thường
	return lowHpClosest or normalClosest
end

-- ⚙️ Hệ thống bám đuôi bằng RenderStepped
local currentTarget = nil
local isFollowing = false
local followConn = nil

local function stopFollow()
	isFollowing = false
	currentTarget = nil
	if followConn then followConn:Disconnect() followConn = nil end
end

local function startFollow(target)
	local _, myHRP = getChar()
	isFollowing = true
	currentTarget = target
	if followConn then followConn:Disconnect() end

	followConn = runService.RenderStepped:Connect(function()
		-- Kiểm tra xem mục tiêu có còn hợp lệ và CÒN SỐNG hay không
		local targetModel = currentTarget and currentTarget.Parent
		local humanoid = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
		
		if not isFollowing or not targetModel or not isCharacterModel(targetModel) or not humanoid or humanoid.Health <= 0 then
			-- Nếu chết hoặc không hợp lệ -> Ngắt follow ngay lập tức và phát tín hiệu quét mới
			stopFollow()
			forceRescan = true 
			return
		end
		
		local offset = tonumber(distBox.Text) or 5
		local t = currentTarget
		local backVec = t.CFrame.LookVector * -offset
		local targetPos = t.Position + backVec
		
		-- Tele ra sau mục tiêu và xoay mặt theo hướng họ đi
		myHRP.CFrame = CFrame.new(targetPos, targetPos + t.CFrame.LookVector)
	end)
end

-- 🕒 Vòng lặp quét linh hoạt kết hợp cơ chế kích hoạt quét lập tức khi mục tiêu chết
task.spawn(function()
	while true do
		local timer = 0
		-- Vòng lặp nhỏ này giúp chúng ta có thể bẻ gãy thời gian chờ (wait) nếu có tín hiệu forceRescan
		while timer < scanInterval and not forceRescan do
			task.wait(0.1)
			timer = timer + 0.1
		end
		forceRescan = false -- Reset trạng thái kích hoạt nhanh
		
		if autoFollowEnabled then
			local target = getBestTargetOnMap()
			if target then
				-- Kiểm tra xem đây là mục tiêu mới hay cũ
				if currentTarget ~= target then
					startFollow(target)
					local hp = target.Parent:FindFirstChildOfClass("Humanoid").Health
					local maxHp = target.Parent:FindFirstChildOfClass("Humanoid").MaxHealth
					local hpPercent = math.round((hp / maxHp) * 100)
					
					game.StarterGui:SetCore("SendNotification", {
						Title = hpPercent < 50 and "🚨 Priority Target!" or "🎯 Target Locked",
						Text = target.Parent.Name .. " (" .. hpPercent .. "% HP)",
						Duration = 1.5
					})
				end
			else
				stopFollow()
			end
		else
			stopFollow()
		end
	end
end)