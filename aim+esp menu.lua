--!strict
--[[
	VORTEX STUDIO SUITE — Modular Pro UI + Tactical Systems
	Place inside: StarterPlayer > StarterPlayerScripts (LocalScript)
]]

--------------------------------------------------------------------------------
-- SERVICES
--------------------------------------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui

--------------------------------------------------------------------------------
-- TYPES & CONFIGURATION
--------------------------------------------------------------------------------
type TriggerSource = "RMB" | "LMB" | "Key"
type ActivationBehavior = "Toggle" | "Hold"

local Config = {
	-- Aim Assist
	AimAssistEnabled = true,
	SupportScriptableCam = true,
	RotateCharacter = true,
	TargetNPCs = true,
	AimAssistStrength = 10,
	AimAssistFOV = 140,
	AimAssistMaxDistance = 300,
	RequireLineOfSight = true,
	ShowFOVCircle = true,
	ShowAimLine = true, -- Đường line từ tâm ngắm tới mục tiêu đang ghim

	-- Activation Settings
	SimulateADS = false,
	TriggerSource = "RMB" :: TriggerSource,
	TriggerKeyCode = Enum.KeyCode.E,
	ActivationBehavior = "Toggle" :: ActivationBehavior,

	-- Target Body Part
	SelectedAimPart = "SmartHead",

	-- Visuals / Radar
	VisualsEnabled = true,
	AutoRefreshESP = true,
	ShowAllies = true,
	ShowEnemies = true,
	BoxEnabled = true,
	NameEnabled = true,
	DistanceEnabled = true,
	HealthBarEnabled = true,
	ChamsEnabled = true,
	TracersEnabled = true, -- Mặc định BẬT đường kẻ line ESP
	VisualsMaxDistance = 500,

	-- Movement & Player Stats
	FlyEnabled = false,
	FlySpeed = 60,
	NoClipEnabled = false,
	LoopSpeedEnabled = false,
	WalkSpeedValue = 16,
	LoopJumpEnabled = false,
	JumpPowerValue = 50,

	-- Appearance & UI
	ThemeColor = Color3.fromRGB(0, 195, 255),
	ChromaEnabled = false,
	DefaultAllyColor = Color3.fromRGB(0, 195, 255),
	EnemyColor = Color3.fromRGB(255, 75, 85),
	JoinNotifications = true,
	PanelVisible = true,
}

type EntityVisuals = {
	model: Model,
	player: Player?,
	displayName: string,
	isAlly: boolean,
	accentColor: Color3,
	topBillboard: BillboardGui,
	bottomBillboard: BillboardGui,
	boxBillboard: BillboardGui,
	boxFrame: Frame,
	boxStroke: UIStroke,
	nameLabel: TextLabel,
	distanceLabel: TextLabel,
	healthBg: Frame,
	healthFill: Frame,
	highlight: Highlight?,
	tracerLine: Frame?,
	lastRoundedDist: number,
	isFarCompact: boolean?,
	connections: { RBXScriptConnection },
}

type NpcEntry = {
	model: Model,
	humanoid: Humanoid,
	connections: { RBXScriptConnection },
}

type AimPartCacheEntry = {
	part: BasePart?,
	partLabel: string,
	nextRefresh: number,
}

local State = {
	isToggleAimActive = false,
	isHoldAimActive = false,
	isHoldingL2 = false,
	isListeningForKeybind = false,
	savedMouseBehavior = Enum.MouseBehavior.Default,
	chromaHue = 0.54,

	scriptableAimDir = nil :: Vector3?,
	lastRawScriptableLook = nil :: Vector3?,
	lastWrittenScriptableLook = nil :: Vector3?,
	activeAimedDir = nil :: Vector3?,
	activeAimTargetPart = nil :: BasePart?,
	activeAimWorldDist = 50,
	savedAutoRotate = nil :: boolean?,
	savedWaistMotor = nil :: Motor6D?,
	savedWaistC0 = nil :: CFrame?,

	flyBodyGyro = nil :: BodyGyro?,
	flyBodyVelocity = nil :: BodyVelocity?,

	currentAimTargetName = "None",
	currentAimTargetPartName = "",
	currentAimTargetDist = 0,
}

local entityVisualsMap: { [Model]: EntityVisuals } = {}
local playerConnections: { [Player]: { RBXScriptConnection } } = {}
local npcRegistry: { [Model]: NpcEntry } = {}
local aimPartCache: { [Model]: AimPartCacheEntry } = {}

local losRaycastParams = RaycastParams.new()
losRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
losRaycastParams.RespectCanCollide = true

local HEAD_EXACT_NAMES: { [string]: boolean } = {
	["head"] = true, ["skull"] = true, ["face"] = true,
	["đầu"] = true, ["Đầu"] = true, ["ĐẦU"] = true, ["đầu"] = true, ["dau"] = true,
}

local HEAD_PARTIAL_KEYWORDS: { string } = {
	"head", "skull", "face", "đầu", "Đầu", "ĐẦU", "đầu", "dau",
}

local HEAD_ATTACHMENT_NAMES: { [string]: boolean } = {
	["HatAttachment"] = true, ["FaceFrontAttachment"] = true,
	["FaceCenterAttachment"] = true, ["HairAttachment"] = true,
}

local STANDARD_PART_PRESETS: { { id: string, label: string } } = {
	{ id = "SmartHead", label = "Smart Head (Tự tìm đầu)" },
	{ id = "SmartBody", label = "Body / Torso (Cơ thể)" },
	{ id = "Head", label = "Head" },
	{ id = "UpperTorso", label = "UpperTorso (R15)" },
	{ id = "Torso", label = "Torso (R6)" },
	{ id = "LowerTorso", label = "LowerTorso (R15)" },
	{ id = "HumanoidRootPart", label = "HumanoidRootPart" },
	{ id = "LeftUpperArm", label = "LeftUpperArm" },
	{ id = "RightUpperArm", label = "RightUpperArm" },
	{ id = "Left Arm", label = "Left Arm (R6)" },
	{ id = "Right Arm", label = "Right Arm (R6)" },
	{ id = "LeftUpperLeg", label = "LeftUpperLeg" },
	{ id = "RightUpperLeg", label = "RightUpperLeg" },
	{ id = "Left Leg", label = "Left Leg (R6)" },
	{ id = "Right Leg", label = "Right Leg (R6)" },
}

local PART_FALLBACK_CHAINS: { [string]: { string } } = {
	UpperTorso = { "Torso", "HumanoidRootPart", "LowerTorso" },
	LowerTorso = { "Torso", "HumanoidRootPart", "UpperTorso" },
	Torso = { "UpperTorso", "HumanoidRootPart", "LowerTorso" },
	HumanoidRootPart = { "Torso", "UpperTorso", "LowerTorso" },
	Head = { "UpperTorso", "Torso", "HumanoidRootPart" },
	LeftUpperArm = { "Left Arm", "LeftLowerArm", "LeftHand", "UpperTorso", "Torso" },
	LeftLowerArm = { "Left Arm", "LeftUpperArm", "LeftHand", "UpperTorso", "Torso" },
	LeftHand = { "Left Arm", "LeftLowerArm", "LeftUpperArm", "UpperTorso", "Torso" },
	["Left Arm"] = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "UpperTorso", "Torso" },
	RightUpperArm = { "Right Arm", "RightLowerArm", "RightHand", "UpperTorso", "Torso" },
	RightLowerArm = { "Right Arm", "RightUpperArm", "RightHand", "UpperTorso", "Torso" },
	RightHand = { "Right Arm", "RightLowerArm", "RightUpperArm", "UpperTorso", "Torso" },
	["Right Arm"] = { "RightUpperArm", "RightLowerArm", "RightHand", "UpperTorso", "Torso" },
	LeftUpperLeg = { "Left Leg", "LeftLowerLeg", "LeftFoot", "LowerTorso", "Torso" },
	LeftLowerLeg = { "Left Leg", "LeftUpperLeg", "LeftFoot", "LowerTorso", "Torso" },
	LeftFoot = { "Left Leg", "LeftLowerLeg", "LeftUpperLeg", "LowerTorso", "Torso" },
	["Left Leg"] = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LowerTorso", "Torso" },
	RightUpperLeg = { "Right Leg", "RightLowerLeg", "RightFoot", "LowerTorso", "Torso" },
	RightLowerLeg = { "Right Leg", "RightUpperLeg", "RightFoot", "LowerTorso", "Torso" },
	RightFoot = { "Right Leg", "RightLowerLeg", "RightUpperLeg", "LowerTorso", "Torso" },
	["Right Leg"] = { "RightUpperLeg", "RightLowerLeg", "RightFoot", "LowerTorso", "Torso" },
}

--------------------------------------------------------------------------------
-- STORAGE FOLDERS & TOP-MOST SCREEN GUI
--------------------------------------------------------------------------------
for _, oldName in ipairs({ "TacticalSystemsDebugUI", "TacticalVisualBillboards" }) do
	local old = PlayerGui:FindFirstChild(oldName)
	if old then
		old:Destroy()
	end
end

local billboardFolder = Instance.new("Folder")
billboardFolder.Name = "TacticalVisualBillboards"
billboardFolder.Parent = PlayerGui

local function getHighlightFolder(): Folder
	local camera = Workspace.CurrentCamera
	local targetParent: Instance = if camera then camera else Workspace
	local existing = targetParent:FindFirstChild("TacticalVisualHighlights")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "TacticalVisualHighlights"
	folder.Parent = targetParent
	return folder
end

local BASE_DISPLAY_ORDER = 10000

local debugScreenGui = Instance.new("ScreenGui")
debugScreenGui.Name = "TacticalSystemsDebugUI"
debugScreenGui.ResetOnSpawn = false
debugScreenGui.IgnoreGuiInset = true
debugScreenGui.DisplayOrder = BASE_DISPLAY_ORDER
debugScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
debugScreenGui.Parent = PlayerGui

local function elevateGuiToTop()
	if debugScreenGui.Parent ~= PlayerGui then
		debugScreenGui.Parent = PlayerGui
	end
	debugScreenGui.Enabled = true

	local highestOther = BASE_DISPLAY_ORDER - 1
	for _, child in ipairs(PlayerGui:GetChildren()) do
		if child ~= debugScreenGui and child:IsA("ScreenGui") and child.Enabled then
			if child.DisplayOrder > highestOther then
				highestOther = child.DisplayOrder
			end
		end
	end

	local nextOrder = math.max(debugScreenGui.DisplayOrder, highestOther) + 1
	if nextOrder > 2147483000 then
		nextOrder = 2147483000
	end
	debugScreenGui.DisplayOrder = nextOrder
end

local tracerContainer = Instance.new("Frame")
tracerContainer.Name = "TracerContainer"
tracerContainer.Size = UDim2.fromScale(1, 1)
tracerContainer.BackgroundTransparency = 1
tracerContainer.ZIndex = 1
tracerContainer.Parent = debugScreenGui

--------------------------------------------------------------------------------
-- SELF-PROTECTION, TEAM & UTILITY HELPERS
--------------------------------------------------------------------------------
local function getCameraSubjectModel(): Model?
	local camera = Workspace.CurrentCamera
	if not camera or not camera.CameraSubject then
		return nil
	end
	local subject = camera.CameraSubject
	if subject:IsA("Model") then
		return subject
	end
	return subject:FindFirstAncestorOfClass("Model")
end

local function getLocalAssemblyRoot(): BasePart?
	local char = LocalPlayer.Character
	if char then
		local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChildOfClass("BasePart")
		if root and root:IsA("BasePart") then
			return root.AssemblyRootPart
		end
	end
	local subjectModel = getCameraSubjectModel()
	if subjectModel then
		local root = subjectModel:FindFirstChild("HumanoidRootPart") or subjectModel.PrimaryPart or subjectModel:FindFirstChildOfClass("BasePart")
		if root and root:IsA("BasePart") then
			return root.AssemblyRootPart
		end
	end
	return nil
end

local function isPartAttachedToLocal(part: BasePart): boolean
	local localAssembly = getLocalAssemblyRoot()
	if localAssembly and part.AssemblyRootPart == localAssembly then
		return true
	end
	local camera = Workspace.CurrentCamera
	if camera and part:IsDescendantOf(camera) then
		return true
	end
	return false
end

local function isLocalControlledModel(model: Model?): boolean
	if not model then
		return true
	end
	local camera = Workspace.CurrentCamera
	if camera and (model == camera or model:IsDescendantOf(camera)) then
		return true
	end
	if LocalPlayer.Character and (model == LocalPlayer.Character or model:IsDescendantOf(LocalPlayer.Character) or LocalPlayer.Character:IsDescendantOf(model)) then
		return true
	end
	if Players:GetPlayerFromCharacter(model) == LocalPlayer then
		return true
	end
	local subjectModel = getCameraSubjectModel()
	if subjectModel and (model == subjectModel or model:IsDescendantOf(subjectModel) or subjectModel:IsDescendantOf(model)) then
		return true
	end
	local localAssembly = getLocalAssemblyRoot()
	if localAssembly then
		local modelPart = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildOfClass("BasePart")
		if modelPart and modelPart:IsA("BasePart") and modelPart.AssemblyRootPart == localAssembly then
			return true
		end
	end
	return false
end

local function isPlayerAlly(player: Player): boolean
	if player == LocalPlayer or LocalPlayer.Neutral or player.Neutral then
		return false
	end
	if LocalPlayer.Team == nil or player.Team == nil then
		return false
	end
	return player.Team == LocalPlayer.Team
end

local function matchesLocalTeamString(value: string): boolean
	local lower = string.lower(value)
	if lower == "ally" or lower == "allies" or lower == "friendly" then
		return true
	end
	if LocalPlayer.Team and not LocalPlayer.Neutral then
		return lower == string.lower(LocalPlayer.Team.Name)
	end
	return false
end

local function isEnemyString(value: string): boolean
	local lower = string.lower(value)
	return lower == "enemy" or lower == "enemies" or lower == "hostile" or lower == "hostiles"
end

local function checkTeamAttributeOrValue(inst: Instance): ("Ally" | "Enemy")?
	for _, attrName in ipairs({ "IsAlly", "Friendly", "Ally" }) do
		local val = inst:GetAttribute(attrName)
		if typeof(val) == "boolean" then
			return if val then "Ally" else "Enemy"
		end
	end
	for _, attrName in ipairs({ "Team", "Faction" }) do
		local val = inst:GetAttribute(attrName)
		if typeof(val) == "string" and val ~= "" then
			return if matchesLocalTeamString(val) then "Ally" else "Enemy"
		elseif typeof(val) == "BrickColor" then
			return if (LocalPlayer.Team and not LocalPlayer.Neutral and val == LocalPlayer.TeamColor) then "Ally" else "Enemy"
		end
	end
	for _, childName in ipairs({ "Team", "Faction" }) do
		local child = inst:FindFirstChild(childName)
		if child then
			if child:IsA("StringValue") and child.Value ~= "" then
				return if matchesLocalTeamString(child.Value) then "Ally" else "Enemy"
			elseif child:IsA("BrickColorValue") then
				return if (LocalPlayer.Team and not LocalPlayer.Neutral and child.Value == LocalPlayer.TeamColor) then "Ally" else "Enemy"
			elseif child:IsA("ObjectValue") and child.Value and child.Value:IsA("Team") then
				return if (LocalPlayer.Team and not LocalPlayer.Neutral and child.Value == LocalPlayer.Team) then "Ally" else "Enemy"
			end
		end
	end
	return nil
end

local function getNpcFactionRelation(npcModel: Model): "Ally" | "Enemy"
	local modelResult = checkTeamAttributeOrValue(npcModel)
	if modelResult then
		return modelResult
	end
	local humanoid = npcModel:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local humResult = checkTeamAttributeOrValue(humanoid)
		if humResult then
			return humResult
		end
	end
	if npcModel:HasTag("Ally") or npcModel:HasTag("Friendly") then
		return "Ally"
	end
	if LocalPlayer.Team and not LocalPlayer.Neutral and npcModel:HasTag(LocalPlayer.Team.Name) then
		return "Ally"
	end
	if npcModel:HasTag("Enemy") or npcModel:HasTag("Hostile") then
		return "Enemy"
	end

	local ancestor = npcModel.Parent
	while ancestor and ancestor ~= Workspace do
		if ancestor:IsA("Folder") or ancestor:IsA("Model") then
			if matchesLocalTeamString(ancestor.Name) then
				return "Ally"
			elseif isEnemyString(ancestor.Name) then
				return "Enemy"
			end
		end
		ancestor = ancestor.Parent
	end
	return "Enemy"
end

local function isAimAssistTriggered(): boolean
	if Config.SimulateADS or State.isHoldingL2 then
		return true
	end
	if Config.ActivationBehavior == "Toggle" then
		return State.isToggleAimActive
	end
	return State.isHoldAimActive
end

local function getHealthColor(ratio: number): Color3
	if ratio > 0.6 then
		return Color3.fromRGB(65, 225, 125)
	elseif ratio > 0.3 then
		return Color3.fromRGB(245, 195, 65)
	end
	return Color3.fromRGB(240, 75, 80)
end

local function getEntityAccentColor(player: Player?, isAlly: boolean): Color3
	if isAlly then
		if player and player.Team and not player.Neutral then
			return player.TeamColor.Color
		elseif not player and LocalPlayer.Team and not LocalPlayer.Neutral then
			return LocalPlayer.TeamColor.Color
		end
		return Config.DefaultAllyColor
	end
	if player and player.Team and not player.Neutral then
		return player.TeamColor.Color
	end
	return Config.EnemyColor
end

--------------------------------------------------------------------------------
-- 1. SMART HEAD / BODY / CUSTOM PART DETECTION (WITH AUTO FALLBACK)
--------------------------------------------------------------------------------
local function isInsideAccessory(instance: Instance): boolean
	return instance:FindFirstAncestorOfClass("Accessory") ~= nil
end

local function collectBodyParts(character: Model): ({ BasePart }, { Instance })
	local descendants = character:GetDescendants()
	local bodyParts: { BasePart } = {}
	for _, desc in ipairs(descendants) do
		if desc:IsA("BasePart") and not isInsideAccessory(desc) then
			table.insert(bodyParts, desc)
		end
	end
	return bodyParts, descendants
end

local function resolveSmartHeadPart(character: Model, bodyParts: { BasePart }, descendants: { Instance }): BasePart?
	local directHead = character:FindFirstChild("Head")
	if directHead and directHead:IsA("BasePart") then
		return directHead
	end
	for _, part in ipairs(bodyParts) do
		if HEAD_EXACT_NAMES[part.Name] or HEAD_EXACT_NAMES[string.lower(part.Name)] then
			return part
		end
	end
	for _, part in ipairs(bodyParts) do
		local lower = string.lower(part.Name)
		for _, keyword in ipairs(HEAD_PARTIAL_KEYWORDS) do
			if string.find(lower, keyword, 1, true) or string.find(part.Name, keyword, 1, true) then
				return part
			end
		end
	end
	local accessoryAttachmentParent: BasePart? = nil
	for _, desc in ipairs(descendants) do
		if desc:IsA("Attachment") and HEAD_ATTACHMENT_NAMES[desc.Name] then
			local parent = desc.Parent
			if parent and parent:IsA("BasePart") then
				if not isInsideAccessory(parent) then
					return parent
				elseif accessoryAttachmentParent == nil then
					accessoryAttachmentParent = parent
				end
			end
		end
	end
	if accessoryAttachmentParent then
		return accessoryAttachmentParent
	end
	local highestPart: BasePart? = nil
	local highestY = -math.huge
	for _, part in ipairs(bodyParts) do
		if part.Position.Y > highestY then
			highestY = part.Position.Y
			highestPart = part
		end
	end
	return highestPart
end

local function findPartByName(character: Model, bodyParts: { BasePart }, partName: string): BasePart?
	local direct = character:FindFirstChild(partName)
	if direct and direct:IsA("BasePart") and not isInsideAccessory(direct) then
		return direct
	end
	for _, part in ipairs(bodyParts) do
		if part.Name == partName then
			return part
		end
	end
	local lowerTarget = string.lower(partName)
	for _, part in ipairs(bodyParts) do
		if string.lower(part.Name) == lowerTarget then
			return part
		end
	end
	for _, part in ipairs(bodyParts) do
		if string.find(string.lower(part.Name), lowerTarget, 1, true) then
			return part
		end
	end
	return nil
end

local function resolveSmartBodyPart(character: Model, bodyParts: { BasePart }): BasePart?
	for _, name in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart", "LowerTorso" }) do
		local found = findPartByName(character, bodyParts, name)
		if found then
			return found
		end
	end
	if character.PrimaryPart then
		return character.PrimaryPart
	end
	local largestPart: BasePart? = nil
	local largestVol = -1
	for _, part in ipairs(bodyParts) do
		local vol = part.Size.X * part.Size.Y * part.Size.Z
		if vol > largestVol then
			largestVol = vol
			largestPart = part
		end
	end
	return largestPart
end

local function resolveAimPart(character: Model): (BasePart?, string)
	local bodyParts, descendants = collectBodyParts(character)
	local selected = Config.SelectedAimPart

	if selected == "SmartHead" then
		local head = resolveSmartHeadPart(character, bodyParts, descendants)
		if head then return head, head.Name end
		local body = resolveSmartBodyPart(character, bodyParts)
		if body then return body, body.Name .. " (Fallback)" end
		return nil, ""
	elseif selected == "SmartBody" then
		local body = resolveSmartBodyPart(character, bodyParts)
		if body then return body, body.Name end
		local head = resolveSmartHeadPart(character, bodyParts, descendants)
		if head then return head, head.Name .. " (Fallback)" end
		return nil, ""
	end

	local exactMatch = findPartByName(character, bodyParts, selected)
	if exactMatch then return exactMatch, exactMatch.Name end

	local chain = PART_FALLBACK_CHAINS[selected]
	if chain then
		for _, altName in ipairs(chain) do
			local alt = findPartByName(character, bodyParts, altName)
			if alt then return alt, alt.Name .. " (Fallback)" end
		end
	end

	local universalBody = resolveSmartBodyPart(character, bodyParts)
	if universalBody then return universalBody, universalBody.Name .. " (Fallback)" end
	local universalHead = resolveSmartHeadPart(character, bodyParts, descendants)
	if universalHead then return universalHead, universalHead.Name .. " (Fallback)" end
	return nil, ""
end

local function getAimPart(character: Model): (BasePart?, string)
	local now = os.clock()
	local cached = aimPartCache[character]
	if cached then
		if cached.part and cached.part:IsDescendantOf(character) and now < cached.nextRefresh then
			return cached.part, cached.partLabel
		elseif cached.part == nil and now < cached.nextRefresh then
			return nil, ""
		end
	end
	local resolved, label = resolveAimPart(character)
	aimPartCache[character] = {
		part = resolved,
		partLabel = label,
		nextRefresh = now + (if resolved then 2.0 else 0.5),
	}
	return resolved, label
end

local function getOverheadAnchorPart(character: Model): BasePart?
	local bodyParts, descendants = collectBodyParts(character)
	return resolveSmartHeadPart(character, bodyParts, descendants)
		or character:FindFirstChild("HumanoidRootPart") :: BasePart?
		or character.PrimaryPart
end

--------------------------------------------------------------------------------
-- 2. AIM ASSIST SYSTEM
--------------------------------------------------------------------------------
local function hasLineOfSight(origin: Vector3, targetPart: BasePart, targetCharacter: Model): boolean
	local filterList: { Instance } = {}
	if LocalPlayer.Character then table.insert(filterList, LocalPlayer.Character) end
	local subjectModel = getCameraSubjectModel()
	if subjectModel and subjectModel ~= LocalPlayer.Character then table.insert(filterList, subjectModel) end
	local camera = Workspace.CurrentCamera
	if camera then table.insert(filterList, camera) end
	losRaycastParams.FilterDescendantsInstances = filterList

	local result = Workspace:Raycast(origin, targetPart.Position - origin, losRaycastParams)
	return not result or result.Instance:IsDescendantOf(targetCharacter)
end

local function getMinSafeDistance(camera: Camera): number
	local camPos = camera.CFrame.Position
	local lookVec = camera.CFrame.LookVector
	local char = LocalPlayer.Character or getCameraSubjectModel()
	local localPart = if char then (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart) else nil
	if localPart and localPart:IsA("BasePart") then
		local distToSelf = (localPart.Position - camPos):Dot(lookVec)
		if distToSelf > 0 then
			return math.max(2.5, distToSelf + 1.0)
		end
	end
	return 2.5
end

local function getBestAimAssistTarget(camera: Camera): (BasePart?, string, string, number)
	local viewportSize = camera.ViewportSize
	local screenCenter = Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.5)
	local camPos = camera.CFrame.Position
	local minSafeDistance = getMinSafeDistance(camera)

	local bestPart: BasePart? = nil
	local bestName = "None"
	local bestPartLabel = ""
	local bestWorldDist = 0
	local closestScreenDist = Config.AimAssistFOV

	local function evaluateCandidate(character: Model, humanoid: Humanoid, displayName: string)
		if isLocalControlledModel(character) or humanoid.Health <= 0 then return end
		local targetPart, partLabel = getAimPart(character)
		if not targetPart or isPartAttachedToLocal(targetPart) then return end

		local worldDist = (targetPart.Position - camPos).Magnitude
		if worldDist > Config.AimAssistMaxDistance or worldDist < minSafeDistance then return end

		local viewportPoint, onScreen = camera:WorldToViewportPoint(targetPart.Position)
		if not onScreen or viewportPoint.Z <= 0 then return end

		local screenDist = (Vector2.new(viewportPoint.X, viewportPoint.Y) - screenCenter).Magnitude
		if screenDist <= closestScreenDist then
			if Config.RequireLineOfSight and not hasLineOfSight(camPos, targetPart, character) then return end
			closestScreenDist = screenDist
			bestPart = targetPart
			bestName = displayName
			bestPartLabel = partLabel
			bestWorldDist = worldDist
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and not isPlayerAlly(player) and player.Character then
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then evaluateCandidate(player.Character, humanoid, player.DisplayName) end
		end
	end

	if Config.TargetNPCs then
		for npcModel, npcData in pairs(npcRegistry) do
			if not isLocalControlledModel(npcModel) and npcModel.Parent and getNpcFactionRelation(npcModel) == "Enemy" then
				evaluateCandidate(npcModel, npcData.humanoid, npcModel.Name)
			end
		end
	end

	return bestPart, bestName, bestPartLabel, bestWorldDist
end

local function clampPitchDirection(dir: Vector3): Vector3
	local unit = dir.Unit
	local flatMag = math.sqrt(unit.X * unit.X + unit.Z * unit.Z)
	local maxTan = math.tan(math.rad(80))
	if flatMag > 1e-4 then
		local clampedY = math.clamp(unit.Y, -flatMag * maxTan, flatMag * maxTan)
		return Vector3.new(unit.X, clampedY, unit.Z).Unit
	end
	return unit
end

local function restoreCharacterAutoRotate()
	if State.savedAutoRotate ~= nil then
		local char = LocalPlayer.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if hum then hum.AutoRotate = State.savedAutoRotate :: boolean end
		State.savedAutoRotate = nil
	end
	if State.savedWaistMotor and State.savedWaistC0 and State.savedWaistMotor.Parent then
		State.savedWaistMotor.C0 = State.savedWaistC0
	end
	State.savedWaistMotor = nil
	State.savedWaistC0 = nil
end

local function resetAimRuntimeState()
	State.scriptableAimDir = nil
	State.lastRawScriptableLook = nil
	State.lastWrittenScriptableLook = nil
	State.activeAimedDir = nil
	State.activeAimTargetPart = nil
	restoreCharacterAutoRotate()
end

local function applyCameraAndFocus(camera: Camera, dir: Vector3, focusDist: number)
	local camPos = camera.CFrame.Position
	camera.CFrame = CFrame.lookAt(camPos, camPos + dir)
	if camera.CameraType == Enum.CameraType.Scriptable then
		camera.Focus = CFrame.new(camPos + dir * focusDist)
	end
end

local function applyCharacterAlignment(camera: Camera, aimedDir: Vector3, dist: number)
	if not Config.RotateCharacter or Config.FlyEnabled then
		restoreCharacterAutoRotate()
		return
	end
	local char = LocalPlayer.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 or hum.Sit or hum.PlatformStand then return end

	if State.savedAutoRotate == nil then
		State.savedAutoRotate = hum.AutoRotate
	end
	hum.AutoRotate = false

	local virtualAimPoint = camera.CFrame.Position + aimedDir * dist
	local flatDelta = Vector3.new(virtualAimPoint.X - root.Position.X, 0, virtualAimPoint.Z - root.Position.Z)
	if flatDelta.Magnitude > 0.1 then
		local targetRootCFrame = CFrame.lookAt(root.Position, root.Position + flatDelta.Unit)
		root.CFrame = targetRootCFrame
		for _, child in ipairs(root:GetChildren()) do
			if child:IsA("AlignOrientation") and child.Mode == Enum.AlignOrientationMode.OneAttachment then
				child.CFrame = targetRootCFrame
			elseif child:IsA("BodyGyro") then
				child.CFrame = targetRootCFrame
			end
		end
	end

	-- Xoay nhẹ Pitch thân trên (R15 Waist) để tay/súng hướng lên/xuống theo mục tiêu
	local upperTorso = char:FindFirstChild("UpperTorso")
	local waist = if upperTorso then upperTorso:FindFirstChild("Waist") else nil
	if waist and waist:IsA("Motor6D") then
		if State.savedWaistMotor ~= waist then
			State.savedWaistMotor = waist
			State.savedWaistC0 = waist.C0
		end
		if State.savedWaistC0 then
			local aimVec = (virtualAimPoint - root.Position)
			if aimVec.Magnitude > 0.5 then
				local pitchAngle = math.clamp(math.asin(math.clamp(aimVec.Unit.Y, -0.95, 0.95)), -math.rad(55), math.rad(55))
				waist.C0 = (State.savedWaistC0 :: CFrame) * CFrame.Angles(pitchAngle, 0, 0)
			end
		end
	end
end

local function updateAimAssist(dt: number)
	if not Config.AimAssistEnabled or not isAimAssistTriggered() then
		State.currentAimTargetName = "None"
		State.currentAimTargetPartName = ""
		State.currentAimTargetDist = 0
		resetAimRuntimeState()
		return
	end

	local camera = Workspace.CurrentCamera
	if not camera or (camera.CameraType == Enum.CameraType.Scriptable and not Config.SupportScriptableCam) then
		State.currentAimTargetName = "None"
		State.currentAimTargetPartName = ""
		State.currentAimTargetDist = 0
		resetAimRuntimeState()
		return
	end

	local targetPart, targetName, partLabel, worldDist = getBestAimAssistTarget(camera)
	if not targetPart then
		State.currentAimTargetName = "None"
		State.currentAimTargetPartName = ""
		State.currentAimTargetDist = 0
		resetAimRuntimeState()
		return
	end

	State.currentAimTargetName = targetName
	State.currentAimTargetPartName = partLabel
	State.currentAimTargetDist = math.round(worldDist)
	State.activeAimTargetPart = targetPart
	State.activeAimWorldDist = worldDist

	local camPos = camera.CFrame.Position
	local offset = targetPart.Position - camPos
	if offset.Magnitude < 0.05 then return end

	local desiredDir = clampPitchDirection(offset.Unit)
	local alpha = if Config.AimAssistStrength >= 100 then 1 else 1 - math.exp(-Config.AimAssistStrength * dt)
	local finalDir: Vector3

	if camera.CameraType == Enum.CameraType.Scriptable then
		local gameLook = camera.CFrame.LookVector
		local currentDir = State.scriptableAimDir
		if not currentDir or not State.lastRawScriptableLook then
			currentDir = gameLook
		elseif State.lastWrittenScriptableLook and (gameLook - State.lastWrittenScriptableLook).Magnitude < (gameLook - State.lastRawScriptableLook).Magnitude * 0.5 then
			currentDir = gameLook
		else
			currentDir = (currentDir + (gameLook - State.lastRawScriptableLook)).Unit
		end

		State.lastRawScriptableLook = gameLook
		finalDir = clampPitchDirection((currentDir :: Vector3):Lerp(desiredDir, alpha))
		State.scriptableAimDir = finalDir
		State.activeAimedDir = finalDir
		applyCameraAndFocus(camera, finalDir, worldDist)
		State.lastWrittenScriptableLook = camera.CFrame.LookVector
	else
		State.scriptableAimDir = nil
		State.lastRawScriptableLook = nil
		State.lastWrittenScriptableLook = nil
		local lerpedCFrame = camera.CFrame:Lerp(CFrame.lookAt(camPos, camPos + desiredDir), alpha)
		camera.CFrame = lerpedCFrame
		finalDir = lerpedCFrame.LookVector
		State.activeAimedDir = finalDir
	end

	applyCharacterAlignment(camera, finalDir, worldDist)
end

local function enforceAimPostStep()
	if not State.activeAimedDir or not State.activeAimTargetPart or not State.activeAimTargetPart.Parent then return end
	if not Config.AimAssistEnabled or not isAimAssistTriggered() then return end

	local camera = Workspace.CurrentCamera
	if not camera then return end
	local aimedDir = State.activeAimedDir :: Vector3
	if (camera.CFrame.LookVector - aimedDir).Magnitude > 0.002 then
		if camera.CameraType == Enum.CameraType.Scriptable then
			State.lastRawScriptableLook = camera.CFrame.LookVector
		end
		applyCameraAndFocus(camera, aimedDir, State.activeAimWorldDist)
		if camera.CameraType == Enum.CameraType.Scriptable then
			State.lastWrittenScriptableLook = camera.CFrame.LookVector
		end
	end
	applyCharacterAlignment(camera, aimedDir, State.activeAimWorldDist)
end

--------------------------------------------------------------------------------
-- 3. UNIFIED COMPACT VISUALS & RADAR SYSTEM (TOP NAME + BOTTOM MICRO HP/DIST)
--------------------------------------------------------------------------------
local function removeEntityVisuals(model: Model)
	local visuals = entityVisualsMap[model]
	if not visuals then return end
	for _, conn in ipairs(visuals.connections) do conn:Disconnect() end
	visuals.topBillboard:Destroy()
	visuals.bottomBillboard:Destroy()
	visuals.boxBillboard:Destroy()
	if visuals.highlight then visuals.highlight:Destroy() end
	if visuals.tracerLine then visuals.tracerLine:Destroy() end
	entityVisualsMap[model] = nil
end

local function applyVisualSettingsToEntity(visuals: EntityVisuals)
	local showFaction = (visuals.isAlly and Config.ShowAllies) or (not visuals.isAlly and Config.ShowEnemies)
	local active = Config.VisualsEnabled and showFaction

	visuals.topBillboard.Enabled = active and Config.NameEnabled
	visuals.topBillboard.MaxDistance = Config.VisualsMaxDistance

	visuals.bottomBillboard.Enabled = active and (Config.DistanceEnabled or Config.HealthBarEnabled)
	visuals.bottomBillboard.MaxDistance = Config.VisualsMaxDistance

	visuals.boxBillboard.Enabled = active and Config.BoxEnabled
	visuals.boxBillboard.MaxDistance = Config.VisualsMaxDistance

	visuals.nameLabel.Visible = Config.NameEnabled
	visuals.healthBg.Visible = Config.HealthBarEnabled
	visuals.distanceLabel.Visible = Config.DistanceEnabled
	visuals.distanceLabel.Position = if Config.HealthBarEnabled then UDim2.fromOffset(0, 5) else UDim2.fromOffset(0, 1)

	if active and Config.ChamsEnabled then
		if not visuals.highlight then
			local highlight = Instance.new("Highlight")
			highlight.Name = "VisualHighlight_" .. visuals.model.Name
			highlight.Adornee = visuals.model
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			highlight.FillColor = visuals.accentColor
			highlight.FillTransparency = 0.78
			highlight.OutlineColor = visuals.accentColor
			highlight.OutlineTransparency = 0.15
			highlight.Parent = getHighlightFolder()
			visuals.highlight = highlight
		end
	elseif visuals.highlight then
		visuals.highlight:Destroy()
		visuals.highlight = nil
	end

	if active and Config.TracersEnabled then
		if not visuals.tracerLine then
			local line = Instance.new("Frame")
			line.Name = "Tracer_" .. visuals.model.Name
			line.AnchorPoint = Vector2.new(0.5, 0.5)
			line.BackgroundColor3 = visuals.accentColor
			line.BackgroundTransparency = 0.3
			line.BorderSizePixel = 0
			line.Visible = false
			line.Parent = tracerContainer
			visuals.tracerLine = line
		end
	elseif visuals.tracerLine then
		visuals.tracerLine:Destroy()
		visuals.tracerLine = nil
	end
end

local function createEntityVisuals(character: Model, player: Player?, displayName: string, isAlly: boolean)
	removeEntityVisuals(character)
	if isLocalControlledModel(character) then return end

	local showFaction = (isAlly and Config.ShowAllies) or (not isAlly and Config.ShowEnemies)
	if not Config.VisualsEnabled or not showFaction then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
	local headPart = getOverheadAnchorPart(character)
	if not humanoid or humanoid.Health <= 0 or not headPart or not headPart:IsA("BasePart") or not rootPart or not rootPart:IsA("BasePart") then
		return
	end

	local accentColor = getEntityAccentColor(player, isAlly)

	local boxBillboard = Instance.new("BillboardGui")
	boxBillboard.Name = "VisualBox_" .. character.Name
	boxBillboard.Adornee = rootPart
	boxBillboard.Size = UDim2.fromScale(4.2, 5.8)
	boxBillboard.AlwaysOnTop = true
	boxBillboard.MaxDistance = Config.VisualsMaxDistance
	boxBillboard.LightInfluence = 0
	boxBillboard.Parent = billboardFolder

	local boxFrame = Instance.new("Frame")
	boxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	boxFrame.Position = UDim2.fromScale(0.5, 0.5)
	boxFrame.Size = UDim2.new(1, -4, 1, -4)
	boxFrame.BackgroundTransparency = 1
	boxFrame.BorderSizePixel = 0
	boxFrame.Parent = boxBillboard

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = accentColor
	boxStroke.Thickness = 1.15
	boxStroke.Transparency = 0.15
	boxStroke.Parent = boxFrame

	local topBillboard = Instance.new("BillboardGui")
	topBillboard.Name = "VisualTop_" .. character.Name
	topBillboard.Adornee = headPart
	topBillboard.Size = UDim2.fromOffset(110, 16)
	topBillboard.StudsOffset = Vector3.new(0, 1.75, 0)
	topBillboard.AlwaysOnTop = true
	topBillboard.MaxDistance = Config.VisualsMaxDistance
	topBillboard.LightInfluence = 0
	topBillboard.Parent = billboardFolder

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.fromScale(1, 1)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Text = displayName
	nameLabel.TextColor3 = Color3.fromRGB(246, 249, 255)
	nameLabel.TextStrokeColor3 = Color3.fromRGB(8, 10, 14)
	nameLabel.TextStrokeTransparency = 0.18
	nameLabel.TextSize = 10
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	nameLabel.Parent = topBillboard

	local bottomBillboard = Instance.new("BillboardGui")
	bottomBillboard.Name = "VisualBottom_" .. character.Name
	bottomBillboard.Adornee = rootPart
	bottomBillboard.Size = UDim2.fromOffset(70, 18)
	bottomBillboard.StudsOffset = Vector3.new(0, -3.25, 0)
	bottomBillboard.AlwaysOnTop = true
	bottomBillboard.MaxDistance = Config.VisualsMaxDistance
	bottomBillboard.LightInfluence = 0
	bottomBillboard.Parent = billboardFolder

	local healthBg = Instance.new("Frame")
	healthBg.AnchorPoint = Vector2.new(0.5, 0)
	healthBg.Position = UDim2.new(0.5, 0, 0, 1)
	healthBg.Size = UDim2.fromOffset(46, 3)
	healthBg.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
	healthBg.BackgroundTransparency = 0.15
	healthBg.BorderSizePixel = 0
	healthBg.Parent = bottomBillboard

	local hbgStroke = Instance.new("UIStroke")
	hbgStroke.Color = Color3.fromRGB(6, 8, 10)
	hbgStroke.Thickness = 1
	hbgStroke.Transparency = 0.25
	hbgStroke.Parent = healthBg

	local healthFill = Instance.new("Frame")
	healthFill.Size = UDim2.fromScale(1, 1)
	healthFill.BackgroundColor3 = getHealthColor(1)
	healthFill.BorderSizePixel = 0
	healthFill.Parent = healthBg

	local distanceLabel = Instance.new("TextLabel")
	distanceLabel.Size = UDim2.new(1, 0, 0, 12)
	distanceLabel.Position = UDim2.fromOffset(0, 5)
	distanceLabel.BackgroundTransparency = 1
	distanceLabel.Font = Enum.Font.Code
	distanceLabel.Text = "0m"
	distanceLabel.TextColor3 = if isAlly then Config.DefaultAllyColor else Color3.fromRGB(235, 240, 250)
	distanceLabel.TextStrokeColor3 = Color3.fromRGB(8, 10, 14)
	distanceLabel.TextStrokeTransparency = 0.15
	distanceLabel.TextSize = 9
	distanceLabel.Parent = bottomBillboard

	local function refreshHealth()
		local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
		healthFill.Size = UDim2.fromScale(ratio, 1)
		healthFill.BackgroundColor3 = getHealthColor(ratio)
	end
	refreshHealth()

	local connections: { RBXScriptConnection } = {}
	table.insert(connections, humanoid.HealthChanged:Connect(refreshHealth))
	table.insert(connections, humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(refreshHealth))
	table.insert(connections, humanoid.Died:Connect(function() removeEntityVisuals(character) end))

	local visuals: EntityVisuals = {
		model = character, player = player, displayName = displayName, isAlly = isAlly, accentColor = accentColor,
		topBillboard = topBillboard, bottomBillboard = bottomBillboard, boxBillboard = boxBillboard,
		boxFrame = boxFrame, boxStroke = boxStroke, nameLabel = nameLabel, distanceLabel = distanceLabel,
		healthBg = healthBg, healthFill = healthFill, highlight = nil, tracerLine = nil,
		lastRoundedDist = -1, isFarCompact = nil, connections = connections,
	}
	applyVisualSettingsToEntity(visuals)
	entityVisualsMap[character] = visuals
end

local function refreshPlayerVisual(player: Player)
	if player == LocalPlayer or not player.Character then return end
	local character = player.Character
	local ally = isPlayerAlly(player)
	if not (Config.VisualsEnabled and ((ally and Config.ShowAllies) or (not ally and Config.ShowEnemies))) then
		removeEntityVisuals(character)
		return
	end
	local existingHum = character:FindFirstChildOfClass("Humanoid")
	local existingRoot = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
	if existingHum and existingRoot then
		createEntityVisuals(character, player, player.DisplayName, ally)
		return
	end
	task.spawn(function()
		local hum = character:WaitForChild("Humanoid", 5)
		local root = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 5)
		if hum and root and player.Parent == Players and player.Character == character then
			createEntityVisuals(character, player, player.DisplayName, isPlayerAlly(player))
		end
	end)
end

local function refreshNpcVisual(npcModel: Model)
	if isLocalControlledModel(npcModel) then removeEntityVisuals(npcModel) return end
	local entry = npcRegistry[npcModel]
	if not entry or entry.humanoid.Health <= 0 then removeEntityVisuals(npcModel) return end
	local ally = (getNpcFactionRelation(npcModel) == "Ally")
	if not (Config.VisualsEnabled and ((ally and Config.ShowAllies) or (not ally and Config.ShowEnemies))) then
		removeEntityVisuals(npcModel)
		return
	end
	createEntityVisuals(npcModel, nil, npcModel.Name, ally)
end

local function refreshAllVisuals()
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then refreshPlayerVisual(player) end
	end
	for npcModel in pairs(npcRegistry) do
		refreshNpcVisual(npcModel)
	end
end

local function updateEntityVisualsFrame()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local camPos = camera.CFrame.Position
	local viewportSize = camera.ViewportSize
	local tracerOrigin = Vector2.new(viewportSize.X * 0.5, viewportSize.Y)

	for model, visuals in pairs(entityVisualsMap) do
		local rootAdornee = visuals.boxBillboard.Adornee
		if not rootAdornee or not rootAdornee:IsA("BasePart") or not model.Parent or isLocalControlledModel(model) then
			removeEntityVisuals(model)
			continue
		end
		local showFaction = (visuals.isAlly and Config.ShowAllies) or (not visuals.isAlly and Config.ShowEnemies)
		local dist = (rootAdornee.Position - camPos).Magnitude
		local active = Config.VisualsEnabled and showFaction and (dist <= Config.VisualsMaxDistance)

		visuals.topBillboard.Enabled = active and Config.NameEnabled
		visuals.bottomBillboard.Enabled = active and (Config.DistanceEnabled or Config.HealthBarEnabled)
		visuals.boxBillboard.Enabled = active and Config.BoxEnabled
		if visuals.highlight then visuals.highlight.Enabled = active and Config.ChamsEnabled end

		if active then
			local isFar = dist > 110
			if isFar ~= visuals.isFarCompact then
				visuals.isFarCompact = isFar
				if isFar then
					visuals.topBillboard.Size = UDim2.fromOffset(86, 13)
					visuals.nameLabel.TextSize = 8
					visuals.bottomBillboard.Size = UDim2.fromOffset(56, 15)
					visuals.healthBg.Size = UDim2.fromOffset(34, 2)
					visuals.distanceLabel.TextSize = 8
					visuals.boxStroke.Thickness = 0.8
				else
					visuals.topBillboard.Size = UDim2.fromOffset(110, 16)
					visuals.nameLabel.TextSize = 10
					visuals.bottomBillboard.Size = UDim2.fromOffset(70, 18)
					visuals.healthBg.Size = UDim2.fromOffset(46, 3)
					visuals.distanceLabel.TextSize = 9
					visuals.boxStroke.Thickness = 1.15
				end
			end
		end

		if active and Config.DistanceEnabled then
			local rounded = math.round(dist)
			if rounded ~= visuals.lastRoundedDist then
				visuals.lastRoundedDist = rounded
				visuals.distanceLabel.Text = tostring(rounded) .. "m"
			end
		end

		if visuals.tracerLine then
			if active and Config.TracersEnabled then
				local screenPos, onScreen = camera:WorldToViewportPoint(rootAdornee.Position)
				if onScreen and screenPos.Z > 0 then
					local targetPoint = Vector2.new(screenPos.X, screenPos.Y)
					local delta = targetPoint - tracerOrigin
					local mid = (tracerOrigin + targetPoint) * 0.5
					visuals.tracerLine.Position = UDim2.fromOffset(mid.X, mid.Y)
					visuals.tracerLine.Size = UDim2.fromOffset(delta.Magnitude, 1.5)
					visuals.tracerLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))
					visuals.tracerLine.Visible = true
				else
					visuals.tracerLine.Visible = false
				end
			else
				visuals.tracerLine.Visible = false
			end
		end
	end
end

local function clearAllEntityVisuals()
	local modelsToClear: { Model } = {}
	for model in pairs(entityVisualsMap) do table.insert(modelsToClear, model) end
	for _, model in ipairs(modelsToClear) do removeEntityVisuals(model) end
end

--------------------------------------------------------------------------------
-- 4. MOVEMENT & PLAYER STATS
--------------------------------------------------------------------------------
local function stopFlying()
	Config.FlyEnabled = false
	if State.flyBodyGyro then State.flyBodyGyro:Destroy(); State.flyBodyGyro = nil end
	if State.flyBodyVelocity then State.flyBodyVelocity:Destroy(); State.flyBodyVelocity = nil end
	local char = LocalPlayer.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if hum then hum.PlatformStand = false end
end

local function startFlying()
	stopFlying()
	local char = LocalPlayer.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then return end

	Config.FlyEnabled = true
	hum.PlatformStand = true

	local gyro = Instance.new("BodyGyro")
	gyro.P = 9e4
	gyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	gyro.CFrame = root.CFrame
	gyro.Parent = root
	State.flyBodyGyro = gyro

	local vel = Instance.new("BodyVelocity")
	vel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	vel.Velocity = Vector3.zero
	vel.Parent = root
	State.flyBodyVelocity = vel
end

local function updateFlyStep()
	if not Config.FlyEnabled then return end
	local char = LocalPlayer.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	local camera = Workspace.CurrentCamera
	if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 or not State.flyBodyGyro or not State.flyBodyVelocity or not State.flyBodyGyro.Parent or not State.flyBodyVelocity.Parent or not camera then
		stopFlying()
		return
	end

	local moveDir = Vector3.zero
	if UserInputService:GetFocusedTextBox() == nil then
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0, 1, 0) end
	end
	if moveDir.Magnitude > 0 then moveDir = moveDir.Unit end
	(State.flyBodyVelocity :: BodyVelocity).Velocity = moveDir * Config.FlySpeed;
	(State.flyBodyGyro :: BodyGyro).CFrame = camera.CFrame
end

local function restoreCollisionOnStop()
	local char = LocalPlayer.Character
	if not char then return end
	for _, partName in ipairs({ "Head", "Torso", "UpperTorso", "LowerTorso" }) do
		local p = char:FindFirstChild(partName)
		if p and p:IsA("BasePart") then p.CanCollide = true end
	end
end

local function updateNoClipStep()
	if not Config.NoClipEnabled or not LocalPlayer.Character then return end
	for _, desc in ipairs(LocalPlayer.Character:GetDescendants()) do
		if desc:IsA("BasePart") and desc.CanCollide then desc.CanCollide = false end
	end
end

local function updateLoopStatsStep()
	local char = LocalPlayer.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not hum then return end
	if Config.LoopSpeedEnabled and hum.WalkSpeed ~= Config.WalkSpeedValue then hum.WalkSpeed = Config.WalkSpeedValue end
	if Config.LoopJumpEnabled then
		hum.UseJumpPower = true
		if hum.JumpPower ~= Config.JumpPowerValue then hum.JumpPower = Config.JumpPowerValue end
	end
end

--------------------------------------------------------------------------------
-- 5. PLAYER & NPC REGISTRY
--------------------------------------------------------------------------------
local function untrackNpc(npcModel: Model)
	removeEntityVisuals(npcModel)
	aimPartCache[npcModel] = nil
	local entry = npcRegistry[npcModel]
	if not entry then return end
	for _, conn in ipairs(entry.connections) do conn:Disconnect() end
	npcRegistry[npcModel] = nil
end

local function purgeSelfFromRegistries()
	if LocalPlayer.Character then untrackNpc(LocalPlayer.Character) end
	local subjectModel = getCameraSubjectModel()
	if subjectModel then untrackNpc(subjectModel) end
	for npcModel in pairs(npcRegistry) do
		if isLocalControlledModel(npcModel) then untrackNpc(npcModel) end
	end
end

local function tryRegisterNpcFromHumanoid(humanoid: Humanoid)
	local model = humanoid.Parent
	if not model or not model:IsA("Model") then return end
	local camera = Workspace.CurrentCamera
	if camera and model:IsDescendantOf(camera) then return end

	task.defer(function()
		if not model.Parent or not humanoid.Parent or humanoid.Parent ~= model then return end
		if isLocalControlledModel(model) or Players:GetPlayerFromCharacter(model) ~= nil or npcRegistry[model] then return end

		local conns: { RBXScriptConnection } = {}
		table.insert(conns, humanoid.Died:Connect(function() removeEntityVisuals(model) end))
		table.insert(conns, humanoid.HealthChanged:Connect(function(hp)
			if hp > 0 and not entityVisualsMap[model] then refreshNpcVisual(model)
			elseif hp <= 0 and entityVisualsMap[model] then removeEntityVisuals(model) end
		end))
		table.insert(conns, model.AncestryChanged:Connect(function(_, newParent)
			if not newParent or not model:IsDescendantOf(Workspace) or isLocalControlledModel(model) then untrackNpc(model) else refreshNpcVisual(model) end
		end))
		table.insert(conns, humanoid.AncestryChanged:Connect(function(_, newParent)
			if newParent ~= model then untrackNpc(model) end
		end))
		table.insert(conns, model.AttributeChanged:Connect(function() refreshNpcVisual(model) end))
		table.insert(conns, humanoid.AttributeChanged:Connect(function() refreshNpcVisual(model) end))

		npcRegistry[model] = { model = model, humanoid = humanoid, connections = conns }
		refreshNpcVisual(model)
	end)
end

local function trackPlayer(player: Player)
	if player == LocalPlayer then return end
	local conns: { RBXScriptConnection } = {}
	table.insert(conns, player.CharacterAdded:Connect(function(char) untrackNpc(char); refreshPlayerVisual(player) end))
	table.insert(conns, player.CharacterRemoving:Connect(function(char) removeEntityVisuals(char); aimPartCache[char] = nil end))
	table.insert(conns, player:GetPropertyChangedSignal("Team"):Connect(function() refreshPlayerVisual(player) end))
	table.insert(conns, player:GetPropertyChangedSignal("Neutral"):Connect(function() refreshPlayerVisual(player) end))
	playerConnections[player] = conns
	refreshPlayerVisual(player)
end

local function untrackPlayer(player: Player)
	if player.Character then removeEntityVisuals(player.Character); aimPartCache[player.Character] = nil end
	local conns = playerConnections[player]
	if conns then
		for _, conn in ipairs(conns) do conn:Disconnect() end
		playerConnections[player] = nil
	end
end

--------------------------------------------------------------------------------
-- 6. VORTEX PRO UI FRAMEWORK
--------------------------------------------------------------------------------
local PALETTE = {
	WindowBg = Color3.fromRGB(10, 12, 17),
	WindowBgAlt = Color3.fromRGB(14, 17, 25),
	SidebarBg = Color3.fromRGB(12, 15, 21),
	GroupBg = Color3.fromRGB(16, 20, 29),
	RowBg = Color3.fromRGB(21, 26, 37),
	InputBg = Color3.fromRGB(11, 14, 20),
	Hairline = Color3.fromRGB(36, 43, 58),
	TextPrimary = Color3.fromRGB(242, 246, 255),
	TextSecondary = Color3.fromRGB(162, 173, 194),
	TextMuted = Color3.fromRGB(108, 119, 140),
	TrackOff = Color3.fromRGB(40, 47, 63),
}

local themeCallbacks: { (Color3) -> () } = {}
local function onThemeChanged(fn: (Color3) -> ())
	table.insert(themeCallbacks, fn)
	fn(Config.ThemeColor)
end

local function setThemeColor(newColor: Color3)
	Config.ThemeColor = newColor
	for _, fn in ipairs(themeCallbacks) do
		fn(newColor)
	end
end

local UI = {
	fovCircle = nil :: Frame?,
	fovStroke = nil :: UIStroke?,
	aimSnapLine = nil :: Frame?,
	miniOrb = nil :: TextButton?,
	orbScale = nil :: UIScale?,
	orbStroke = nil :: UIStroke?,
	mainFrame = nil :: Frame?,
	windowScale = nil :: UIScale?,
	windowShadow = nil :: ImageLabel?,
	modalUnlocker = nil :: TextButton?,
	statusDot = nil :: Frame?,
	statusPillText = nil :: TextLabel?,
	diagLabel = nil :: TextLabel?,
	toastHolder = nil :: Frame?,
	keybindBtn = nil :: TextButton?,
	partSearchBox = nil :: TextBox?,
	rebuildPartList = nil :: (() -> ())?,
	updateSelectedPartHeader = nil :: (() -> ())?,
}

local Setters: { [string]: any } = {}

local function attachRippleAndScale(button: GuiButton, hoverScale: number?, pressScale: number?)
	button.ClipsDescendants = true
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 1
	uiScale.Parent = button

	local hScale = hoverScale or 1.015
	local pScale = pressScale or 0.97

	button.MouseEnter:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = hScale }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			TweenService:Create(uiScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Scale = pScale }):Play()
			local ripple = Instance.new("Frame")
			ripple.AnchorPoint = Vector2.new(0.5, 0.5)
			ripple.Position = UDim2.fromOffset(input.Position.X - button.AbsolutePosition.X, input.Position.Y - button.AbsolutePosition.Y)
			ripple.Size = UDim2.fromOffset(4, 4)
			ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			ripple.BackgroundTransparency = 0.72
			ripple.BorderSizePixel = 0
			ripple.ZIndex = button.ZIndex + 2
			ripple.Parent = button
			local rc = Instance.new("UICorner")
			rc.CornerRadius = UDim.new(1, 0)
			rc.Parent = ripple
			local maxDim = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.4
			local tween = TweenService:Create(ripple, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(maxDim, maxDim),
				BackgroundTransparency = 1,
			})
			tween:Play()
			tween.Completed:Connect(function() ripple:Destroy() end)
		end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			TweenService:Create(uiScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end
	end)
end

local function pushToast(titleTextStr: string, bodyTextStr: string, duration: number?)
	local holder = UI.toastHolder
	if not holder then return end
	local dur = duration or 4.0

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 56)
	card.BackgroundColor3 = PALETTE.WindowBgAlt
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.Parent = holder

	local cardScale = Instance.new("UIScale"); cardScale.Scale = 0.9; cardScale.Parent = card
	local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 8); cc.Parent = card
	local cs = Instance.new("UIStroke"); cs.Color = Config.ThemeColor; cs.Thickness = 1.2; cs.Transparency = 1; cs.Parent = card

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.new(0, 3, 1, -14); accentBar.Position = UDim2.fromOffset(8, 7)
	accentBar.BackgroundColor3 = Config.ThemeColor; accentBar.BorderSizePixel = 0; accentBar.Parent = card
	local abc = Instance.new("UICorner"); abc.CornerRadius = UDim.new(1, 0); abc.Parent = accentBar

	local tTitle = Instance.new("TextLabel")
	tTitle.Size = UDim2.new(1, -28, 0, 18); tTitle.Position = UDim2.fromOffset(19, 8); tTitle.BackgroundTransparency = 1
	tTitle.Font = Enum.Font.GothamBold; tTitle.Text = titleTextStr; tTitle.TextColor3 = PALETTE.TextPrimary
	tTitle.TextSize = 12; tTitle.TextXAlignment = Enum.TextXAlignment.Left; tTitle.TextTransparency = 1; tTitle.Parent = card

	local tBody = Instance.new("TextLabel")
	tBody.Size = UDim2.new(1, -28, 0, 16); tBody.Position = UDim2.fromOffset(19, 27); tBody.BackgroundTransparency = 1
	tBody.Font = Enum.Font.GothamMedium; tBody.Text = bodyTextStr; tBody.TextColor3 = PALETTE.TextSecondary
	tBody.TextSize = 11; tBody.TextXAlignment = Enum.TextXAlignment.Left; tBody.TextTruncate = Enum.TextTruncate.AtEnd
	tBody.TextTransparency = 1; tBody.Parent = card

	local timerTrack = Instance.new("Frame")
	timerTrack.Size = UDim2.new(1, 0, 0, 2); timerTrack.Position = UDim2.new(0, 0, 1, -2)
	timerTrack.BackgroundColor3 = Config.ThemeColor; timerTrack.BackgroundTransparency = 0.25; timerTrack.BorderSizePixel = 0; timerTrack.Parent = card

	TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.06 }):Play()
	TweenService:Create(cardScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(cs, TweenInfo.new(0.25), { Transparency = 0.35 }):Play()
	TweenService:Create(tTitle, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
	TweenService:Create(tBody, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
	TweenService:Create(timerTrack, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()

	task.delay(dur, function()
		if not card.Parent then return end
		local out = TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
		TweenService:Create(cardScale, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.88 }):Play()
		TweenService:Create(cs, TweenInfo.new(0.2), { Transparency = 1 }):Play()
		TweenService:Create(tTitle, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
		TweenService:Create(tBody, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
		out:Play()
		out.Completed:Connect(function() card:Destroy() end)
	end)
end

local function createGroupbox(column: Frame, titleStr: string, order: number): Frame
	local box = Instance.new("Frame")
	box.Name = "Group_" .. titleStr
	box.Size = UDim2.new(1, 0, 0, 0)
	box.AutomaticSize = Enum.AutomaticSize.Y
	box.BackgroundColor3 = PALETTE.GroupBg
	box.BorderSizePixel = 0
	box.LayoutOrder = order
	box.ZIndex = 53
	box.Parent = column

	local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = box
	local bs = Instance.new("UIStroke"); bs.Color = PALETTE.Hairline; bs.Thickness = 1; bs.Transparency = 0.2; bs.Parent = box

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 30); header.BackgroundTransparency = 1; header.ZIndex = 54; header.Parent = box

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(6, 6); dot.Position = UDim2.new(0, 11, 0.5, -3); dot.BorderSizePixel = 0; dot.ZIndex = 55; dot.Parent = header
	local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = dot
	onThemeChanged(function(c) dot.BackgroundColor3 = c end)

	local hTitle = Instance.new("TextLabel")
	hTitle.Size = UDim2.new(1, -28, 1, 0); hTitle.Position = UDim2.fromOffset(23, 0); hTitle.BackgroundTransparency = 1
	hTitle.Font = Enum.Font.GothamBold; hTitle.Text = string.upper(titleStr); hTitle.TextColor3 = PALETTE.TextSecondary
	hTitle.TextSize = 10; hTitle.TextXAlignment = Enum.TextXAlignment.Left; hTitle.ZIndex = 55; hTitle.Parent = header

	local hLine = Instance.new("Frame")
	hLine.Size = UDim2.new(1, -16, 0, 1); hLine.Position = UDim2.new(0, 8, 1, -1)
	hLine.BackgroundColor3 = PALETTE.Hairline; hLine.BackgroundTransparency = 0.45; hLine.BorderSizePixel = 0; hLine.ZIndex = 54; hLine.Parent = header

	local body = Instance.new("Frame")
	body.Position = UDim2.fromOffset(0, 30); body.Size = UDim2.new(1, 0, 0, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y; body.BackgroundTransparency = 1; body.ZIndex = 54; body.Parent = box

	local bp = Instance.new("UIPadding")
	bp.PaddingTop = UDim.new(0, 6); bp.PaddingBottom = UDim.new(0, 8); bp.PaddingLeft = UDim.new(0, 8); bp.PaddingRight = UDim.new(0, 8); bp.Parent = body
	local bl = Instance.new("UIListLayout"); bl.SortOrder = Enum.SortOrder.LayoutOrder; bl.Padding = UDim.new(0, 5); bl.Parent = body
	return body
end

local function createToggle(parentBox: Frame, labelText: string, initialValue: boolean, onChanged: (boolean) -> ()): (boolean) -> ()
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 30); row.BackgroundColor3 = PALETTE.RowBg; row.BackgroundTransparency = 0.35
	row.Text = ""; row.AutoButtonColor = false; row.ZIndex = 55; row.Parent = parentBox
	local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 6); rc.Parent = row

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -54, 1, 0); label.Position = UDim2.fromOffset(9, 0); label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium; label.Text = labelText; label.TextColor3 = PALETTE.TextPrimary
	label.TextSize = 11; label.TextXAlignment = Enum.TextXAlignment.Left; label.TextTruncate = Enum.TextTruncate.AtEnd; label.ZIndex = 56; label.Parent = row

	local track = Instance.new("Frame")
	track.Size = UDim2.fromOffset(34, 18); track.Position = UDim2.new(1, -42, 0.5, -9); track.BorderSizePixel = 0; track.ZIndex = 56; track.Parent = row
	local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track
	local ts = Instance.new("UIStroke"); ts.Thickness = 1; ts.Transparency = 0.45; ts.Parent = track

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0, 0.5); knob.Size = UDim2.fromOffset(12, 12); knob.Position = UDim2.new(0, 3, 0.5, 0)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255); knob.BorderSizePixel = 0; knob.ZIndex = 57; knob.Parent = track
	local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1, 0); kc.Parent = knob

	row.MouseEnter:Connect(function() TweenService:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play() end)
	row.MouseLeave:Connect(function() TweenService:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 0.35 }):Play() end)

	local state = initialValue
	local function applyVisual(instant: boolean)
		local targetPos = if state then UDim2.new(1, -15, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
		local targetColor = if state then Config.ThemeColor else PALETTE.TrackOff
		local strokeColor = if state then Config.ThemeColor else Color3.fromRGB(62, 72, 94)
		if instant then
			knob.Size = UDim2.fromOffset(12, 12); knob.Position = targetPos; track.BackgroundColor3 = targetColor; ts.Color = strokeColor
		else
			TweenService:Create(knob, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(16, 11) }):Play()
			TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = targetPos }):Play()
			TweenService:Create(track, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { BackgroundColor3 = targetColor }):Play()
			TweenService:Create(ts, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Color = strokeColor }):Play()
			task.delay(0.09, function()
				if knob.Parent then TweenService:Create(knob, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(12, 12) }):Play() end
			end)
		end
	end

	applyVisual(true)
	onThemeChanged(function(c)
		if state then track.BackgroundColor3 = c; ts.Color = c end
	end)
	row.Activated:Connect(function()
		state = not state; applyVisual(false); onChanged(state)
	end)
	return function(newState: boolean)
		state = newState; applyVisual(true); onChanged(state)
	end
end

local function createSlider(parentBox: Frame, labelText: string, minVal: number, maxVal: number, initialVal: number, decimals: number, unit: string, onChanged: (number) -> ()): (number) -> ()
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 40); card.BackgroundColor3 = PALETTE.RowBg; card.BackgroundTransparency = 0.35
	card.BorderSizePixel = 0; card.ZIndex = 55; card.Parent = parentBox
	local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 6); cc.Parent = card

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.68, 0, 0, 16); label.Position = UDim2.fromOffset(9, 4); label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium; label.Text = labelText; label.TextColor3 = PALETTE.TextPrimary
	label.TextSize = 11; label.TextXAlignment = Enum.TextXAlignment.Left; label.ZIndex = 56; label.Parent = card

	local valuePill = Instance.new("TextLabel")
	valuePill.Size = UDim2.new(0.32, -9, 0, 16); valuePill.Position = UDim2.new(0.68, 0, 0, 4); valuePill.BackgroundTransparency = 1
	valuePill.Font = Enum.Font.Code; valuePill.TextSize = 11; valuePill.TextXAlignment = Enum.TextXAlignment.Right
	valuePill.ZIndex = 56; valuePill.Parent = card
	onThemeChanged(function(c) valuePill.TextColor3 = c end)

	local track = Instance.new("TextButton")
	track.Size = UDim2.new(1, -18, 0, 6); track.Position = UDim2.fromOffset(9, 26); track.BackgroundColor3 = PALETTE.TrackOff
	track.Text = ""; track.AutoButtonColor = false; track.ZIndex = 56; track.Parent = card
	local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0.5, 1); fill.BorderSizePixel = 0; fill.ZIndex = 57; fill.Parent = track
	local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill
	onThemeChanged(function(c) fill.BackgroundColor3 = c end)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5); knob.Size = UDim2.fromOffset(10, 10); knob.Position = UDim2.fromScale(1, 0.5)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255); knob.BorderSizePixel = 0; knob.ZIndex = 58; knob.Parent = fill
	local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1, 0); kc.Parent = knob

	local mult = 10 ^ decimals
	local function setAlpha(alpha: number)
		local clamped = math.clamp(alpha, 0, 1)
		local rounded = math.round((minVal + (maxVal - minVal) * clamped) * mult) / mult
		fill.Size = UDim2.fromScale(clamped, 1)
		valuePill.Text = string.format("%." .. tostring(decimals) .. "f%s", rounded, unit)
		onChanged(rounded)
	end
	setAlpha((initialVal - minVal) / (maxVal - minVal))

	local dragging = false
	local function updateFromX(inputX: number)
		setAlpha((inputX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1))
	end

	track.MouseEnter:Connect(function()
		TweenService:Create(knob, TweenInfo.new(0.12), { Size = UDim2.fromOffset(13, 13) }):Play()
		TweenService:Create(card, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
	end)
	track.MouseLeave:Connect(function()
		if not dragging then
			TweenService:Create(knob, TweenInfo.new(0.12), { Size = UDim2.fromOffset(10, 10) }):Play()
			TweenService:Create(card, TweenInfo.new(0.12), { BackgroundTransparency = 0.35 }):Play()
		end
	end)
	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			TweenService:Create(knob, TweenInfo.new(0.1), { Size = UDim2.fromOffset(14, 14) }):Play()
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			TweenService:Create(knob, TweenInfo.new(0.14), { Size = UDim2.fromOffset(10, 10) }):Play()
			TweenService:Create(card, TweenInfo.new(0.14), { BackgroundTransparency = 0.35 }):Play()
		end
	end)

	return function(newVal: number)
		setAlpha((math.clamp(newVal, minVal, maxVal) - minVal) / (maxVal - minVal))
	end
end

local function createNumberInput(parentBox: Frame, labelText: string, initialVal: number, minVal: number, maxVal: number, onChanged: (number) -> ()): (number) -> ()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 32); row.BackgroundColor3 = PALETTE.RowBg; row.BackgroundTransparency = 0.35
	row.BorderSizePixel = 0; row.ZIndex = 55; row.Parent = parentBox
	local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 6); rc.Parent = row

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -92, 1, 0); label.Position = UDim2.fromOffset(9, 0); label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium; label.Text = labelText; label.TextColor3 = PALETTE.TextPrimary
	label.TextSize = 11; label.TextXAlignment = Enum.TextXAlignment.Left; label.TextTruncate = Enum.TextTruncate.AtEnd; label.ZIndex = 56; label.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(74, 22); box.Position = UDim2.new(1, -82, 0.5, -11); box.BackgroundColor3 = PALETTE.InputBg
	box.Font = Enum.Font.Code; box.Text = tostring(initialVal); box.PlaceholderText = tostring(initialVal)
	box.TextSize = 11; box.ClearTextOnFocus = false; box.ZIndex = 56; box.Parent = row
	local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 5); bc.Parent = box
	local bs = Instance.new("UIStroke"); bs.Color = PALETTE.Hairline; bs.Thickness = 1; bs.Parent = box
	onThemeChanged(function(c) box.TextColor3 = c end)

	local currentVal = initialVal
	box.FocusLost:Connect(function()
		local parsed = tonumber(box.Text)
		if parsed then currentVal = math.clamp(parsed, minVal, maxVal) end
		box.Text = tostring(currentVal); onChanged(currentVal)
	end)
	return function(newVal: number)
		currentVal = math.clamp(newVal, minVal, maxVal); box.Text = tostring(currentVal); onChanged(currentVal)
	end
end

local function createDropdownList(parentBox: Frame, titlePrefix: string, options: { { id: string, label: string } }, initialId: string, onSelected: (string) -> ()): (string) -> ()
	local wrapper = Instance.new("Frame")
	wrapper.Size = UDim2.new(1, 0, 0, 0); wrapper.AutomaticSize = Enum.AutomaticSize.Y
	wrapper.BackgroundColor3 = PALETTE.RowBg; wrapper.BackgroundTransparency = 0.35; wrapper.BorderSizePixel = 0; wrapper.ZIndex = 55; wrapper.Parent = parentBox
	local wc = Instance.new("UICorner"); wc.CornerRadius = UDim.new(0, 6); wc.Parent = wrapper
	local wl = Instance.new("UIListLayout"); wl.SortOrder = Enum.SortOrder.LayoutOrder; wl.Padding = UDim.new(0, 3); wl.Parent = wrapper

	local headerBtn = Instance.new("TextButton")
	headerBtn.Size = UDim2.new(1, 0, 0, 30); headerBtn.BackgroundTransparency = 1; headerBtn.Font = Enum.Font.GothamMedium
	headerBtn.TextColor3 = PALETTE.TextPrimary; headerBtn.TextSize = 11; headerBtn.TextXAlignment = Enum.TextXAlignment.Left
	headerBtn.LayoutOrder = 1; headerBtn.ZIndex = 56; headerBtn.Parent = wrapper
	local hp = Instance.new("UIPadding"); hp.PaddingLeft = UDim.new(0, 9); hp.PaddingRight = UDim.new(0, 9); hp.Parent = headerBtn

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.fromOffset(16, 30); arrow.Position = UDim2.new(1, -16, 0, 0); arrow.BackgroundTransparency = 1
	arrow.Font = Enum.Font.GothamBold; arrow.Text = "▾"; arrow.TextSize = 12; arrow.ZIndex = 57; arrow.Parent = headerBtn
	onThemeChanged(function(c) arrow.TextColor3 = c end)

	local listHolder = Instance.new("Frame")
	listHolder.Size = UDim2.new(1, 0, 0, 0); listHolder.AutomaticSize = Enum.AutomaticSize.Y; listHolder.BackgroundTransparency = 1
	listHolder.Visible = false; listHolder.LayoutOrder = 2; listHolder.ZIndex = 56; listHolder.Parent = wrapper
	local lp = Instance.new("UIPadding"); lp.PaddingLeft = UDim.new(0, 6); lp.PaddingRight = UDim.new(0, 6); lp.PaddingBottom = UDim.new(0, 6); lp.Parent = listHolder
	local ll = Instance.new("UIListLayout"); ll.SortOrder = Enum.SortOrder.LayoutOrder; ll.Padding = UDim.new(0, 3); ll.Parent = listHolder

	local selectedId = initialId
	local optionButtons: { [string]: TextButton } = {}

	local function refreshHeader()
		local currentLabel = selectedId
		for _, opt in ipairs(options) do
			if opt.id == selectedId then currentLabel = opt.label end
			local btn = optionButtons[opt.id]
			if btn then
				local active = (opt.id == selectedId)
				btn.BackgroundColor3 = if active then Color3.fromRGB(28, 36, 52) else PALETTE.InputBg
				btn.TextColor3 = if active then Config.ThemeColor else PALETTE.TextSecondary
			end
		end
		headerBtn.Text = string.format("%s:  %s", titlePrefix, currentLabel)
	end

	for idx, opt in ipairs(options) do
		local optBtn = Instance.new("TextButton")
		optBtn.Size = UDim2.new(1, 0, 0, 24); optBtn.Font = Enum.Font.GothamMedium; optBtn.Text = "  " .. opt.label
		optBtn.TextSize = 11; optBtn.TextXAlignment = Enum.TextXAlignment.Left; optBtn.AutoButtonColor = false
		optBtn.LayoutOrder = idx; optBtn.ZIndex = 57; optBtn.Parent = listHolder
		local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 4); oc.Parent = optBtn
		optionButtons[opt.id] = optBtn
		optBtn.Activated:Connect(function()
			selectedId = opt.id; listHolder.Visible = false; arrow.Text = "▾"; refreshHeader(); onSelected(selectedId)
		end)
	end

	headerBtn.Activated:Connect(function()
		listHolder.Visible = not listHolder.Visible
		arrow.Text = if listHolder.Visible then "▴" else "▾"
	end)
	refreshHeader()
	onThemeChanged(function() refreshHeader() end)

	return function(newId: string)
		selectedId = newId; refreshHeader(); onSelected(selectedId)
	end
end

local function createActionButton(parentBox: Frame, text: string, onClick: () -> ()): TextButton
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 30); btn.BackgroundColor3 = Color3.fromRGB(24, 30, 43); btn.Font = Enum.Font.GothamBold
	btn.Text = text; btn.TextColor3 = PALETTE.TextPrimary; btn.TextSize = 11; btn.AutoButtonColor = false; btn.ZIndex = 55; btn.Parent = parentBox
	local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 6); corner.Parent = btn
	local stroke = Instance.new("UIStroke"); stroke.Color = PALETTE.Hairline; stroke.Thickness = 1; stroke.Parent = btn
	attachRippleAndScale(btn, 1.015, 0.97)
	btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(31, 39, 56) }):Play() end)
	btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(24, 30, 43) }):Play() end)
	btn.Activated:Connect(onClick)
	return btn
end

--------------------------------------------------------------------------------
-- UI ASSEMBLY FUNCTIONS
--------------------------------------------------------------------------------
local function applyMouseLockForMenu(menuOpen: boolean)
	if UI.modalUnlocker then UI.modalUnlocker.Modal = menuOpen end
	if menuOpen then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	else
		UserInputService.MouseIconEnabled = false
		local camera = Workspace.CurrentCamera
		if camera and (camera.Focus.Position - camera.CFrame.Position).Magnitude < 0.8 then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		else
			UserInputService.MouseBehavior = State.savedMouseBehavior
		end
	end
end

local function setPanelVisible(visible: boolean)
	if visible == Config.PanelVisible then return end
	Config.PanelVisible = visible
	applyMouseLockForMenu(visible)

	local mainFrame = UI.mainFrame
	local windowScale = UI.windowScale
	local windowShadow = UI.windowShadow
	local miniOrb = UI.miniOrb
	local orbScale = UI.orbScale
	if not mainFrame or not windowScale or not windowShadow or not miniOrb or not orbScale then return end

	if visible then
		State.savedMouseBehavior = UserInputService.MouseBehavior
		elevateGuiToTop()
		mainFrame.Visible = true
		miniOrb.Visible = false
		windowScale.Scale = 0.88
		windowShadow.ImageTransparency = 0.85
		TweenService:Create(windowScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(windowShadow, TweenInfo.new(0.22, Enum.EasingStyle.Quad), { ImageTransparency = 0.28 }):Play()
	else
		miniOrb.Visible = true
		orbScale.Scale = 0.7
		TweenService:Create(orbScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(windowShadow, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { ImageTransparency = 1 }):Play()
		local outTween = TweenService:Create(windowScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.9 })
		outTween:Play()
		outTween.Completed:Connect(function()
			if not Config.PanelVisible and mainFrame.Parent then
				mainFrame.Visible = false
			end
		end)
	end
end

local function buildAimTab(leftCol: Frame, rightCol: Frame)
	local targetBox = createGroupbox(leftCol, "Targeting Core", 1)
	Setters.setAimAssist = createToggle(targetBox, "Enable Aim Assist", Config.AimAssistEnabled, function(v)
		Config.AimAssistEnabled = v
		if not v then State.isToggleAimActive = false; State.isHoldAimActive = false; resetAimRuntimeState() end
		if UI.fovCircle then UI.fovCircle.Visible = Config.ShowFOVCircle and Config.AimAssistEnabled end
	end)
	Setters.setScriptableCam = createToggle(targetBox, "Support Scriptable Cam", Config.SupportScriptableCam, function(v)
		Config.SupportScriptableCam = v
		if not v then resetAimRuntimeState() end
	end)
	Setters.setRotateChar = createToggle(targetBox, "Rotate Character", Config.RotateCharacter, function(v)
		Config.RotateCharacter = v
		if not v then restoreCharacterAutoRotate() end
	end)
	Setters.setTargetNpcs = createToggle(targetBox, "Target Workspace NPCs", Config.TargetNPCs, function(v) Config.TargetNPCs = v end)
	Setters.setVisualCheck = createToggle(targetBox, "Visual Check (LOS)", Config.RequireLineOfSight, function(v) Config.RequireLineOfSight = v end)

	local actBox = createGroupbox(leftCol, "Activation Mode", 2)
	local keybindRow = Instance.new("Frame")
	keybindRow.Size = UDim2.new(1, 0, 0, 30); keybindRow.BackgroundColor3 = PALETTE.RowBg; keybindRow.BackgroundTransparency = 0.35
	keybindRow.BorderSizePixel = 0; keybindRow.Visible = (Config.TriggerSource == "Key"); keybindRow.ZIndex = 55
	local kbCorner = Instance.new("UICorner"); kbCorner.CornerRadius = UDim.new(0, 6); kbCorner.Parent = keybindRow

	local kbLabel = Instance.new("TextLabel")
	kbLabel.Size = UDim2.new(0.55, 0, 1, 0); kbLabel.Position = UDim2.fromOffset(9, 0); kbLabel.BackgroundTransparency = 1
	kbLabel.Font = Enum.Font.GothamMedium; kbLabel.Text = "Keybind"; kbLabel.TextColor3 = PALETTE.TextPrimary
	kbLabel.TextSize = 11; kbLabel.TextXAlignment = Enum.TextXAlignment.Left; kbLabel.ZIndex = 56; kbLabel.Parent = keybindRow

	local keybindBtn = Instance.new("TextButton")
	keybindBtn.Size = UDim2.new(0.42, -9, 0, 22); keybindBtn.Position = UDim2.new(0.58, 0, 0.5, -11)
	keybindBtn.BackgroundColor3 = PALETTE.InputBg; keybindBtn.Font = Enum.Font.Code
	keybindBtn.Text = "[ " .. Config.TriggerKeyCode.Name .. " ]"; keybindBtn.TextSize = 11
	keybindBtn.AutoButtonColor = false; keybindBtn.ZIndex = 56; keybindBtn.Parent = keybindRow
	local kbbc = Instance.new("UICorner"); kbbc.CornerRadius = UDim.new(0, 4); kbbc.Parent = keybindBtn
	onThemeChanged(function(c) keybindBtn.TextColor3 = c end)
	keybindBtn.Activated:Connect(function()
		State.isListeningForKeybind = true
		keybindBtn.Text = "Press key..."
	end)
	UI.keybindBtn = keybindBtn

	Setters.setTriggerSource = createDropdownList(actBox, "Trigger", {
		{ id = "RMB", label = "Right Mouse (RMB)" },
		{ id = "LMB", label = "Left Mouse (LMB)" },
		{ id = "Key", label = "Keyboard Key" },
	}, Config.TriggerSource, function(val)
		Config.TriggerSource = val :: TriggerSource
		State.isToggleAimActive = false; State.isHoldAimActive = false
		keybindRow.Visible = (val == "Key")
	end)
	keybindRow.Parent = actBox

	Setters.setActivationBehavior = createDropdownList(actBox, "Mode", {
		{ id = "Toggle", label = "Toggle (Press)" },
		{ id = "Hold", label = "Hold" },
	}, Config.ActivationBehavior, function(val)
		Config.ActivationBehavior = val :: ActivationBehavior
		State.isToggleAimActive = false; State.isHoldAimActive = false
	end)
	Setters.setSimAds = createToggle(actBox, "Simulate ADS (Auto Lock)", Config.SimulateADS, function(v) Config.SimulateADS = v end)

	local tuneBox = createGroupbox(rightCol, "Tuning & FOV", 1)
	Setters.setShowFov = createToggle(tuneBox, "Show FOV Circle", Config.ShowFOVCircle, function(v)
		Config.ShowFOVCircle = v
		if UI.fovCircle then UI.fovCircle.Visible = Config.ShowFOVCircle and Config.AimAssistEnabled end
	end)
	Setters.setShowAimLine = createToggle(tuneBox, "Show Aim Lock Line", Config.ShowAimLine, function(v)
		Config.ShowAimLine = v
	end)
	Setters.setStrength = createSlider(tuneBox, "Smoothing Strength", 1, 100, Config.AimAssistStrength, 0, "", function(v) Config.AimAssistStrength = v end)
	Setters.setFovRadius = createSlider(tuneBox, "FOV Radius", 40, 350, Config.AimAssistFOV, 0, "px", function(v)
		Config.AimAssistFOV = v
		if UI.fovCircle then UI.fovCircle.Size = UDim2.fromOffset(v * 2, v * 2) end
	end)
	Setters.setMaxAimDist = createSlider(tuneBox, "Max Lock Distance", 50, 600, Config.AimAssistMaxDistance, 0, "m", function(v) Config.AimAssistMaxDistance = v end)

	local partBox = createGroupbox(rightCol, "Body Hitbox (Auto Fallback)", 2)
	local selectedPartLabel = Instance.new("TextLabel")
	selectedPartLabel.Size = UDim2.new(1, 0, 0, 16); selectedPartLabel.BackgroundTransparency = 1
	selectedPartLabel.Font = Enum.Font.GothamBold; selectedPartLabel.Text = "Active: Smart Head"
	selectedPartLabel.TextSize = 11; selectedPartLabel.TextXAlignment = Enum.TextXAlignment.Left
	selectedPartLabel.TextTruncate = Enum.TextTruncate.AtEnd; selectedPartLabel.ZIndex = 55; selectedPartLabel.Parent = partBox
	onThemeChanged(function(c) selectedPartLabel.TextColor3 = c end)

	local searchRow = Instance.new("Frame")
	searchRow.Size = UDim2.new(1, 0, 0, 26); searchRow.BackgroundTransparency = 1; searchRow.ZIndex = 55; searchRow.Parent = partBox

	local partSearchBox = Instance.new("TextBox")
	partSearchBox.Size = UDim2.new(1, -48, 1, 0); partSearchBox.BackgroundColor3 = PALETTE.InputBg; partSearchBox.Font = Enum.Font.GothamMedium
	partSearchBox.PlaceholderText = "Search part (Head, Torso...)"; partSearchBox.PlaceholderColor3 = PALETTE.TextMuted
	partSearchBox.Text = ""; partSearchBox.TextColor3 = PALETTE.TextPrimary; partSearchBox.TextSize = 11
	partSearchBox.TextXAlignment = Enum.TextXAlignment.Left; partSearchBox.ClearTextOnFocus = false; partSearchBox.ZIndex = 56; partSearchBox.Parent = searchRow
	local psbc = Instance.new("UICorner"); psbc.CornerRadius = UDim.new(0, 5); psbc.Parent = partSearchBox
	local psbp = Instance.new("UIPadding"); psbp.PaddingLeft = UDim.new(0, 7); psbp.PaddingRight = UDim.new(0, 7); psbp.Parent = partSearchBox
	UI.partSearchBox = partSearchBox

	local scanPartsBtn = Instance.new("TextButton")
	scanPartsBtn.Size = UDim2.new(0, 44, 1, 0); scanPartsBtn.Position = UDim2.new(1, -44, 0, 0)
	scanPartsBtn.BackgroundColor3 = Color3.fromRGB(26, 33, 46); scanPartsBtn.Font = Enum.Font.GothamBold
	scanPartsBtn.Text = "Scan"; scanPartsBtn.TextColor3 = PALETTE.TextPrimary; scanPartsBtn.TextSize = 10
	scanPartsBtn.AutoButtonColor = false; scanPartsBtn.ZIndex = 56; scanPartsBtn.Parent = searchRow
	local spbc = Instance.new("UICorner"); spbc.CornerRadius = UDim.new(0, 5); spbc.Parent = scanPartsBtn
	attachRippleAndScale(scanPartsBtn, 1.03, 0.95)

	local partScroll = Instance.new("ScrollingFrame")
	partScroll.Size = UDim2.new(1, 0, 0, 100); partScroll.BackgroundColor3 = PALETTE.InputBg; partScroll.BorderSizePixel = 0
	partScroll.ScrollBarThickness = 3; partScroll.CanvasSize = UDim2.fromScale(0, 0); partScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	partScroll.ZIndex = 55; partScroll.Parent = partBox
	local pscrlc = Instance.new("UICorner"); pscrlc.CornerRadius = UDim.new(0, 6); pscrlc.Parent = partScroll
	onThemeChanged(function(c) partScroll.ScrollBarImageColor3 = c end)

	local psp = Instance.new("UIPadding"); psp.PaddingTop = UDim.new(0, 4); psp.PaddingBottom = UDim.new(0, 4); psp.PaddingLeft = UDim.new(0, 4); psp.PaddingRight = UDim.new(0, 6); psp.Parent = partScroll
	local psl = Instance.new("UIListLayout"); psl.SortOrder = Enum.SortOrder.LayoutOrder; psl.Padding = UDim.new(0, 2); psl.Parent = partScroll

	local activePartButton: TextButton? = nil
	onThemeChanged(function(c)
		if activePartButton and activePartButton.Parent then activePartButton.TextColor3 = c end
	end)

	local function updateSelectedPartHeader()
		local labelText = Config.SelectedAimPart
		for _, preset in ipairs(STANDARD_PART_PRESETS) do
			if preset.id == Config.SelectedAimPart then labelText = preset.label; break end
		end
		selectedPartLabel.Text = "Active: " .. labelText
	end

	local function gatherAvailableBodyParts(): { { id: string, label: string } }
		local seen: { [string]: boolean } = {}
		local items: { { id: string, label: string } } = {}
		for _, preset in ipairs(STANDARD_PART_PRESETS) do seen[preset.id] = true; table.insert(items, preset) end
		local discovered: { string } = {}
		local function scanModel(model: Model)
			if isLocalControlledModel(model) then return end
			for _, desc in ipairs(model:GetDescendants()) do
				if desc:IsA("BasePart") and not isInsideAccessory(desc) and not seen[desc.Name] then
					seen[desc.Name] = true; table.insert(discovered, desc.Name)
				end
			end
		end
		for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then scanModel(p.Character) end end
		for npc in pairs(npcRegistry) do if npc.Parent then scanModel(npc) end end
		table.sort(discovered)
		for _, name in ipairs(discovered) do table.insert(items, { id = name, label = name .. " (Detected)" }) end
		return items
	end

	local function rebuildPartList()
		activePartButton = nil
		for _, child in ipairs(partScroll:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		local query = string.lower(partSearchBox.Text)
		local order = 0
		for _, item in ipairs(gatherAvailableBodyParts()) do
			if query == "" or string.find(string.lower(item.id), query, 1, true) or string.find(string.lower(item.label), query, 1, true) then
				order += 1
				local isSelected = (Config.SelectedAimPart == item.id)
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.new(1, 0, 0, 22); btn.BackgroundColor3 = if isSelected then Color3.fromRGB(26, 34, 50) else Color3.fromRGB(16, 20, 29)
				btn.Font = if isSelected then Enum.Font.GothamBold else Enum.Font.GothamMedium
				btn.Text = (if isSelected then "● " else "   ") .. item.label
				btn.TextColor3 = if isSelected then Config.ThemeColor else PALETTE.TextSecondary
				btn.TextSize = 10; btn.TextXAlignment = Enum.TextXAlignment.Left; btn.AutoButtonColor = false
				btn.LayoutOrder = order; btn.ZIndex = 56; btn.Parent = partScroll
				local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 4); bc.Parent = btn
				if isSelected then activePartButton = btn end
				btn.Activated:Connect(function()
					Config.SelectedAimPart = item.id; table.clear(aimPartCache)
					updateSelectedPartHeader(); rebuildPartList()
				end)
			end
		end
	end

	UI.updateSelectedPartHeader = updateSelectedPartHeader
	UI.rebuildPartList = rebuildPartList
	partSearchBox:GetPropertyChangedSignal("Text"):Connect(rebuildPartList)
	scanPartsBtn.Activated:Connect(rebuildPartList)
end

local function buildVisualsTab(leftCol: Frame, rightCol: Frame)
	local filterBox = createGroupbox(leftCol, "Master & Factions", 1)
	Setters.setVisualsMaster = createToggle(filterBox, "Enable Visual Indicators", Config.VisualsEnabled, function(v) Config.VisualsEnabled = v; refreshAllVisuals() end)
	Setters.setAutoRefreshEsp = createToggle(filterBox, "Auto Refresh ESP (1s)", Config.AutoRefreshESP, function(v) Config.AutoRefreshESP = v end)
	Setters.setShowAllies = createToggle(filterBox, "Show Allies", Config.ShowAllies, function(v) Config.ShowAllies = v; refreshAllVisuals() end)
	Setters.setShowEnemies = createToggle(filterBox, "Show Enemies", Config.ShowEnemies, function(v) Config.ShowEnemies = v; refreshAllVisuals() end)
	Setters.setVisDist = createSlider(filterBox, "Max Visual Distance", 100, 1000, Config.VisualsMaxDistance, 0, "m", function(v)
		Config.VisualsMaxDistance = v
		for _, visuals in pairs(entityVisualsMap) do applyVisualSettingsToEntity(visuals) end
	end)

	local elemBox = createGroupbox(rightCol, "ESP Elements", 1)
	local function applyAll() for _, v in pairs(entityVisualsMap) do applyVisualSettingsToEntity(v) end end
	Setters.setBox = createToggle(elemBox, "2D Bounding Box", Config.BoxEnabled, function(v) Config.BoxEnabled = v; applyAll() end)
	Setters.setName = createToggle(elemBox, "Name Tag (Top)", Config.NameEnabled, function(v) Config.NameEnabled = v; applyAll() end)
	Setters.setDist = createToggle(elemBox, "Distance Tag (Bottom)", Config.DistanceEnabled, function(v) Config.DistanceEnabled = v; applyAll() end)
	Setters.setHealth = createToggle(elemBox, "Health Bar (Bottom)", Config.HealthBarEnabled, function(v) Config.HealthBarEnabled = v; applyAll() end)
	Setters.setChams = createToggle(elemBox, "Highlight Chams", Config.ChamsEnabled, function(v) Config.ChamsEnabled = v; applyAll() end)
	Setters.setTracers = createToggle(elemBox, "Screen Tracers (Lines)", Config.TracersEnabled, function(v) Config.TracersEnabled = v; applyAll() end)
end

local function buildMovementTab(leftCol: Frame, rightCol: Frame)
	local flyBox = createGroupbox(leftCol, "Flight & Collision", 1)
	Setters.setFlyToggle = createToggle(flyBox, "Fly Mode (Key =)", Config.FlyEnabled, function(v)
		if v then startFlying() else stopFlying() end
	end)
	Setters.setFlySpeedInput = createNumberInput(flyBox, "Fly Speed (1-50000)", Config.FlySpeed, 1, 50000, function(val) Config.FlySpeed = val end)
	Setters.setNoClipToggle = createToggle(flyBox, "NoClip Mode", Config.NoClipEnabled, function(v)
		Config.NoClipEnabled = v
		if not v then restoreCollisionOnStop() end
	end)

	local statsBox = createGroupbox(rightCol, "Character Loop Stats", 1)
	Setters.setLoopSpeedToggle = createToggle(statsBox, "Loop WalkSpeed", Config.LoopSpeedEnabled, function(v)
		Config.LoopSpeedEnabled = v
		if not v then
			local hum = if LocalPlayer.Character then LocalPlayer.Character:FindFirstChildOfClass("Humanoid") else nil
			if hum then hum.WalkSpeed = 16 end
		end
	end)
	Setters.setWalkSpeedInput = createNumberInput(statsBox, "WalkSpeed", Config.WalkSpeedValue, 1, 5000, function(val) Config.WalkSpeedValue = val end)
	Setters.setLoopJumpToggle = createToggle(statsBox, "Loop JumpPower", Config.LoopJumpEnabled, function(v)
		Config.LoopJumpEnabled = v
		if not v then
			local hum = if LocalPlayer.Character then LocalPlayer.Character:FindFirstChildOfClass("Humanoid") else nil
			if hum then hum.JumpPower = 50 end
		end
	end)
	Setters.setJumpPowerInput = createNumberInput(statsBox, "JumpPower", Config.JumpPowerValue, 1, 5000, function(val) Config.JumpPowerValue = val end)
end

local function buildSettingsTab(leftCol: Frame, rightCol: Frame)
	local themeBox = createGroupbox(leftCol, "Appearance & Theme", 1)

	local swatchRow = Instance.new("Frame")
	swatchRow.Size = UDim2.new(1, 0, 0, 34); swatchRow.BackgroundColor3 = PALETTE.RowBg; swatchRow.BackgroundTransparency = 0.35
	swatchRow.BorderSizePixel = 0; swatchRow.ZIndex = 55; swatchRow.Parent = themeBox
	local src = Instance.new("UICorner"); src.CornerRadius = UDim.new(0, 6); src.Parent = swatchRow
	local sl = Instance.new("UIListLayout"); sl.FillDirection = Enum.FillDirection.Horizontal
	sl.HorizontalAlignment = Enum.HorizontalAlignment.Center; sl.VerticalAlignment = Enum.VerticalAlignment.Center
	sl.Padding = UDim.new(0, 9); sl.Parent = swatchRow

	local themeColors: { Color3 } = {
		Color3.fromRGB(0, 195, 255), Color3.fromRGB(130, 110, 255), Color3.fromRGB(55, 225, 145),
		Color3.fromRGB(255, 78, 98), Color3.fromRGB(255, 180, 55), Color3.fromRGB(245, 105, 195),
	}
	local swatchStrokes: { { stroke: UIStroke, color: Color3 } } = {}

	for _, presetColor in ipairs(themeColors) do
		local swatch = Instance.new("TextButton")
		swatch.Size = UDim2.fromOffset(22, 22); swatch.BackgroundColor3 = presetColor; swatch.Text = ""
		swatch.AutoButtonColor = false; swatch.ZIndex = 56; swatch.Parent = swatchRow
		local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(1, 0); sc.Parent = swatch
		local ss = Instance.new("UIStroke"); ss.Color = Color3.fromRGB(255, 255, 255); ss.Thickness = 2
		ss.Transparency = if presetColor == Config.ThemeColor then 0 else 1; ss.Parent = swatch
		table.insert(swatchStrokes, { stroke = ss, color = presetColor })
		attachRippleAndScale(swatch, 1.15, 0.9)

		swatch.Activated:Connect(function()
			if Config.ChromaEnabled and Setters.setChromaToggle then Setters.setChromaToggle(false) end
			setThemeColor(presetColor)
			for _, item in ipairs(swatchStrokes) do
				item.stroke.Transparency = if item.color == presetColor then 0 else 1
			end
		end)
	end

	Setters.setChromaToggle = createToggle(themeBox, "Chroma RGB Accent", Config.ChromaEnabled, function(v) Config.ChromaEnabled = v end)
	Setters.setJoinNotifs = createToggle(themeBox, "Player Join Toasts", Config.JoinNotifications, function(v) Config.JoinNotifications = v end)

	local sysBox = createGroupbox(rightCol, "Telemetry & Controls", 1)
	local diagLabel = Instance.new("TextLabel")
	diagLabel.Size = UDim2.new(1, 0, 0, 54); diagLabel.BackgroundColor3 = PALETTE.InputBg; diagLabel.Font = Enum.Font.Code
	diagLabel.Text = "Target: None\nVisuals: 0  |  NPCs: 0\nDisplayOrder: 10000"
	diagLabel.TextColor3 = PALETTE.TextSecondary; diagLabel.TextSize = 10; diagLabel.TextWrapped = true
	diagLabel.ZIndex = 55; diagLabel.Parent = sysBox
	local dlc = Instance.new("UICorner"); dlc.CornerRadius = UDim.new(0, 6); dlc.Parent = diagLabel
	UI.diagLabel = diagLabel

	createActionButton(sysBox, "Elevate Menu to Top", function()
		elevateGuiToTop()
		pushToast("Layer Elevated", "DisplayOrder set to " .. tostring(debugScreenGui.DisplayOrder), 2.5)
	end)
	createActionButton(sysBox, "Refresh All Visuals", function()
		purgeSelfFromRegistries(); clearAllEntityVisuals(); refreshAllVisuals(); updateEntityVisualsFrame()
		if UI.rebuildPartList then UI.rebuildPartList() end
		pushToast("Visuals Refreshed", "Rebuilt all player & NPC indicators", 2.5)
	end)
	createActionButton(sysBox, "Reset All Defaults", function()
		Setters.setAimAssist(true); Setters.setScriptableCam(true); Setters.setRotateChar(true)
		Setters.setTargetNpcs(true); Setters.setVisualCheck(true); Setters.setTriggerSource("RMB")
		Setters.setActivationBehavior("Toggle"); Config.TriggerKeyCode = Enum.KeyCode.E
		if UI.keybindBtn then UI.keybindBtn.Text = "[ E ]" end
		Setters.setSimAds(false)

		Config.SelectedAimPart = "SmartHead"
		if UI.partSearchBox then UI.partSearchBox.Text = "" end
		table.clear(aimPartCache)
		if UI.updateSelectedPartHeader then UI.updateSelectedPartHeader() end
		if UI.rebuildPartList then UI.rebuildPartList() end

		Setters.setShowFov(true); Setters.setShowAimLine(true); Setters.setStrength(10); Setters.setFovRadius(140); Setters.setMaxAimDist(300)
		Setters.setVisualsMaster(true); Setters.setAutoRefreshEsp(true); Setters.setShowAllies(true); Setters.setShowEnemies(true)
		Setters.setBox(true); Setters.setName(true); Setters.setDist(true); Setters.setHealth(true); Setters.setChams(true); Setters.setTracers(true); Setters.setVisDist(500)
		Setters.setFlyToggle(false); Setters.setFlySpeedInput(60); Setters.setNoClipToggle(false)
		Setters.setLoopSpeedToggle(false); Setters.setWalkSpeedInput(16); Setters.setLoopJumpToggle(false); Setters.setJumpPowerInput(50)
		Setters.setChromaToggle(false); Setters.setJoinNotifs(true); setThemeColor(themeColors[1])
		for _, item in ipairs(swatchStrokes) do
			item.stroke.Transparency = if item.color == themeColors[1] then 0 else 1
		end
		pushToast("Defaults Restored", "All settings reset to factory defaults", 3.0)
	end)
end

local function buildEntireUI()
	local toastHolder = Instance.new("Frame")
	toastHolder.Name = "ToastNotificationHolder"; toastHolder.BackgroundTransparency = 1
	toastHolder.Position = UDim2.new(1, -296, 1, -24); toastHolder.AnchorPoint = Vector2.new(0, 1)
	toastHolder.Size = UDim2.fromOffset(276, 360); toastHolder.ZIndex = 80; toastHolder.Parent = debugScreenGui
	local tl = Instance.new("UIListLayout"); tl.SortOrder = Enum.SortOrder.LayoutOrder; tl.VerticalAlignment = Enum.VerticalAlignment.Bottom; tl.Padding = UDim.new(0, 8); tl.Parent = toastHolder
	UI.toastHolder = toastHolder

	local fovCircle = Instance.new("Frame")
	fovCircle.Name = "AimAssistFOVCircle"; fovCircle.AnchorPoint = Vector2.new(0.5, 0.5); fovCircle.Position = UDim2.fromScale(0.5, 0.5)
	fovCircle.Size = UDim2.fromOffset(Config.AimAssistFOV * 2, Config.AimAssistFOV * 2); fovCircle.BackgroundTransparency = 1
	fovCircle.Visible = Config.ShowFOVCircle and Config.AimAssistEnabled; fovCircle.ZIndex = 2; fovCircle.Parent = debugScreenGui
	local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fovCircle
	local fs = Instance.new("UIStroke"); fs.Color = Color3.fromRGB(255, 255, 255); fs.Thickness = 1.4; fs.Transparency = 0.55; fs.Parent = fovCircle
	UI.fovCircle = fovCircle; UI.fovStroke = fs

	local aimSnapLine = Instance.new("Frame")
	aimSnapLine.Name = "AimLockSnapLine"; aimSnapLine.AnchorPoint = Vector2.new(0.5, 0.5)
	aimSnapLine.BackgroundColor3 = Color3.fromRGB(80, 235, 145); aimSnapLine.BackgroundTransparency = 0.15
	aimSnapLine.BorderSizePixel = 0; aimSnapLine.Visible = false; aimSnapLine.ZIndex = 4; aimSnapLine.Parent = debugScreenGui
	UI.aimSnapLine = aimSnapLine

	local centerDot = Instance.new("Frame")
	centerDot.Name = "CrosshairDot"; centerDot.AnchorPoint = Vector2.new(0.5, 0.5); centerDot.Position = UDim2.fromScale(0.5, 0.5)
	centerDot.Size = UDim2.fromOffset(4, 4); centerDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255); centerDot.BackgroundTransparency = 0.2
	centerDot.BorderSizePixel = 0; centerDot.ZIndex = 5; centerDot.Parent = debugScreenGui
	local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = centerDot

	local miniOrb = Instance.new("TextButton")
	miniOrb.Name = "FloatingOrb"; miniOrb.Position = UDim2.fromOffset(22, 82); miniOrb.Size = UDim2.fromOffset(48, 48)
	miniOrb.BackgroundColor3 = PALETTE.WindowBg; miniOrb.BackgroundTransparency = 0.06; miniOrb.Font = Enum.Font.GothamBlack
	miniOrb.Text = "VX"; miniOrb.TextSize = 15; miniOrb.Visible = false; miniOrb.ZIndex = 60; miniOrb.AutoButtonColor = false; miniOrb.Parent = debugScreenGui
	local orbScale = Instance.new("UIScale"); orbScale.Scale = 1; orbScale.Parent = miniOrb
	local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(1, 0); oc.Parent = miniOrb
	local os = Instance.new("UIStroke"); os.Thickness = 1.8; os.Transparency = 0.15; os.Parent = miniOrb
	local osh = Instance.new("ImageLabel")
	osh.Size = UDim2.new(1, 24, 1, 24); osh.Position = UDim2.fromOffset(-12, -12); osh.BackgroundTransparency = 1
	osh.Image = "rbxassetid://1316045217"; osh.ImageColor3 = Color3.new(0, 0, 0); osh.ImageTransparency = 0.35
	osh.ScaleType = Enum.ScaleType.Slice; osh.SliceCenter = Rect.new(10, 10, 118, 118); osh.ZIndex = 59; osh.Parent = miniOrb
	onThemeChanged(function(c) os.Color = c; miniOrb.TextColor3 = c end)
	UI.miniOrb = miniOrb; UI.orbScale = orbScale; UI.orbStroke = os

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "VortexMainWindow"; mainFrame.AnchorPoint = Vector2.new(0.5, 0.5); mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	mainFrame.Size = UDim2.fromOffset(668, 438); mainFrame.BackgroundTransparency = 1; mainFrame.BorderSizePixel = 0
	mainFrame.Active = true; mainFrame.ZIndex = 50; mainFrame.Parent = debugScreenGui
	local windowScale = Instance.new("UIScale"); windowScale.Scale = 1; windowScale.Parent = mainFrame
	UI.mainFrame = mainFrame; UI.windowScale = windowScale

	local modalUnlocker = Instance.new("TextButton")
	modalUnlocker.Name = "ModalMouseUnlocker"; modalUnlocker.Size = UDim2.fromOffset(0, 0); modalUnlocker.BackgroundTransparency = 1
	modalUnlocker.Text = ""; modalUnlocker.Modal = Config.PanelVisible; modalUnlocker.Selectable = false; modalUnlocker.Active = false; modalUnlocker.Parent = mainFrame
	UI.modalUnlocker = modalUnlocker

	local windowShadow = Instance.new("ImageLabel")
	windowShadow.Name = "DropShadow"; windowShadow.AnchorPoint = Vector2.new(0.5, 0.5); windowShadow.Position = UDim2.fromScale(0.5, 0.5)
	windowShadow.Size = UDim2.new(1, 36, 1, 36); windowShadow.BackgroundTransparency = 1; windowShadow.Image = "rbxassetid://1316045217"
	windowShadow.ImageColor3 = Color3.new(0, 0, 0); windowShadow.ImageTransparency = 0.28; windowShadow.ScaleType = Enum.ScaleType.Slice
	windowShadow.SliceCenter = Rect.new(10, 10, 118, 118); windowShadow.ZIndex = 48; windowShadow.Parent = mainFrame
	UI.windowShadow = windowShadow

	local windowShell = Instance.new("Frame")
	windowShell.Name = "WindowShell"; windowShell.Size = UDim2.fromScale(1, 1); windowShell.BackgroundColor3 = PALETTE.WindowBg
	windowShell.BackgroundTransparency = 0.04; windowShell.BorderSizePixel = 0; windowShell.ClipsDescendants = true; windowShell.ZIndex = 50; windowShell.Parent = mainFrame
	local shc = Instance.new("UICorner"); shc.CornerRadius = UDim.new(0, 12); shc.Parent = windowShell
	local shg = Instance.new("UIGradient")
	shg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 20, 29)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(11, 14, 20)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 11, 16)),
	}); shg.Rotation = 135; shg.Parent = windowShell
	local shs = Instance.new("UIStroke"); shs.Color = Color3.fromRGB(255, 255, 255); shs.Thickness = 1.2; shs.Transparency = 0.25; shs.Parent = windowShell
	local stg = Instance.new("UIGradient"); stg.Rotation = 45; stg.Parent = shs
	onThemeChanged(function(c)
		stg.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(46, 54, 72)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 42, 56)),
		})
	end)

	local sidebar = Instance.new("Frame")
	sidebar.Size = UDim2.new(0, 168, 1, 0); sidebar.BackgroundColor3 = PALETTE.SidebarBg; sidebar.BackgroundTransparency = 0.12
	sidebar.BorderSizePixel = 0; sidebar.ZIndex = 51; sidebar.Parent = windowShell
	local sdiv = Instance.new("Frame"); sdiv.Size = UDim2.new(0, 1, 1, 0); sdiv.Position = UDim2.new(1, -1, 0, 0)
	sdiv.BackgroundColor3 = PALETTE.Hairline; sdiv.BorderSizePixel = 0; sdiv.ZIndex = 52; sdiv.Parent = sidebar

	local brandBox = Instance.new("Frame"); brandBox.Size = UDim2.new(1, 0, 0, 62); brandBox.BackgroundTransparency = 1; brandBox.ZIndex = 52; brandBox.Parent = sidebar
	local logoBadge = Instance.new("Frame"); logoBadge.Size = UDim2.fromOffset(32, 32); logoBadge.Position = UDim2.fromOffset(14, 15)
	logoBadge.BackgroundColor3 = Color3.fromRGB(20, 26, 38); logoBadge.BorderSizePixel = 0; logoBadge.ZIndex = 53; logoBadge.Parent = brandBox
	local lbc = Instance.new("UICorner"); lbc.CornerRadius = UDim.new(0, 8); lbc.Parent = logoBadge
	local lbs = Instance.new("UIStroke"); lbs.Thickness = 1.4; lbs.Parent = logoBadge
	local logoText = Instance.new("TextLabel"); logoText.Size = UDim2.fromScale(1, 1); logoText.BackgroundTransparency = 1
	logoText.Font = Enum.Font.GothamBlack; logoText.Text = "VX"; logoText.TextSize = 13; logoText.ZIndex = 54; logoText.Parent = logoBadge
	onThemeChanged(function(c) lbs.Color = c; logoText.TextColor3 = c end)

	local bTitle = Instance.new("TextLabel"); bTitle.Size = UDim2.new(1, -56, 0, 18); bTitle.Position = UDim2.fromOffset(54, 14)
	bTitle.BackgroundTransparency = 1; bTitle.Font = Enum.Font.GothamBlack; bTitle.Text = "VORTEX"
	bTitle.TextColor3 = PALETTE.TextPrimary; bTitle.TextSize = 15; bTitle.TextXAlignment = Enum.TextXAlignment.Left; bTitle.ZIndex = 53; bTitle.Parent = brandBox
	local bSub = Instance.new("TextLabel"); bSub.Size = UDim2.new(1, -56, 0, 14); bSub.Position = UDim2.fromOffset(54, 32)
	bSub.BackgroundTransparency = 1; bSub.Font = Enum.Font.Code; bSub.Text = "STUDIO  •  PRO"
	bSub.TextColor3 = PALETTE.TextMuted; bSub.TextSize = 10; bSub.TextXAlignment = Enum.TextXAlignment.Left; bSub.ZIndex = 53; bSub.Parent = brandBox
	local bLine = Instance.new("Frame"); bLine.Size = UDim2.new(1, -24, 0, 1); bLine.Position = UDim2.new(0, 12, 1, -1)
	bLine.BackgroundColor3 = PALETTE.Hairline; bLine.BackgroundTransparency = 0.35; bLine.BorderSizePixel = 0; bLine.ZIndex = 52; bLine.Parent = brandBox

	local navHolder = Instance.new("Frame"); navHolder.Position = UDim2.fromOffset(0, 72); navHolder.Size = UDim2.new(1, 0, 1, -138)
	navHolder.BackgroundTransparency = 1; navHolder.ZIndex = 52; navHolder.Parent = sidebar
	local slidingBar = Instance.new("Frame"); slidingBar.Size = UDim2.fromOffset(3, 22); slidingBar.Position = UDim2.fromOffset(10, 7)
	slidingBar.BorderSizePixel = 0; slidingBar.ZIndex = 55; slidingBar.Parent = navHolder
	local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(1, 0); sbc.Parent = slidingBar
	onThemeChanged(function(c) slidingBar.BackgroundColor3 = c end)

	local navList = Instance.new("Frame"); navList.Size = UDim2.fromScale(1, 1); navList.BackgroundTransparency = 1; navList.ZIndex = 53; navList.Parent = navHolder
	local np = Instance.new("UIPadding"); np.PaddingLeft = UDim.new(0, 10); np.PaddingRight = UDim.new(0, 10); np.Parent = navList
	local nl = Instance.new("UIListLayout"); nl.SortOrder = Enum.SortOrder.LayoutOrder; nl.Padding = UDim.new(0, 6); nl.Parent = navList

	local profileCard = Instance.new("Frame"); profileCard.Size = UDim2.new(1, -20, 0, 50); profileCard.Position = UDim2.new(0, 10, 1, -60)
	profileCard.BackgroundColor3 = Color3.fromRGB(18, 22, 32); profileCard.BorderSizePixel = 0; profileCard.ZIndex = 52; profileCard.Parent = sidebar
	local pcc = Instance.new("UICorner"); pcc.CornerRadius = UDim.new(0, 8); pcc.Parent = profileCard
	local pcs = Instance.new("UIStroke"); pcs.Color = PALETTE.Hairline; pcs.Thickness = 1; pcs.Parent = profileCard

	local avatarImg = Instance.new("ImageLabel"); avatarImg.Size = UDim2.fromOffset(32, 32); avatarImg.Position = UDim2.fromOffset(9, 9)
	avatarImg.BackgroundColor3 = Color3.fromRGB(26, 31, 44); avatarImg.BorderSizePixel = 0; avatarImg.ZIndex = 53; avatarImg.Parent = profileCard
	local avc = Instance.new("UICorner"); avc.CornerRadius = UDim.new(1, 0); avc.Parent = avatarImg
	local avDot = Instance.new("Frame"); avDot.Size = UDim2.fromOffset(9, 9); avDot.Position = UDim2.fromOffset(33, 33)
	avDot.BackgroundColor3 = Color3.fromRGB(65, 225, 130); avDot.BorderSizePixel = 0; avDot.ZIndex = 54; avDot.Parent = profileCard
	local avdc = Instance.new("UICorner"); avdc.CornerRadius = UDim.new(1, 0); avdc.Parent = avDot
	local avds = Instance.new("UIStroke"); avds.Color = Color3.fromRGB(18, 22, 32); avds.Thickness = 1.5; avds.Parent = avDot
	task.spawn(function()
		local ok, url = pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
		if ok and typeof(url) == "string" and avatarImg.Parent then avatarImg.Image = url end
	end)

	local pName = Instance.new("TextLabel"); pName.Size = UDim2.new(1, -50, 0, 15); pName.Position = UDim2.fromOffset(47, 9); pName.BackgroundTransparency = 1
	pName.Font = Enum.Font.GothamBold; pName.Text = LocalPlayer.DisplayName; pName.TextColor3 = PALETTE.TextPrimary
	pName.TextSize = 11; pName.TextXAlignment = Enum.TextXAlignment.Left; pName.TextTruncate = Enum.TextTruncate.AtEnd; pName.ZIndex = 53; pName.Parent = profileCard
	local pSub = Instance.new("TextLabel"); pSub.Size = UDim2.new(1, -50, 0, 13); pSub.Position = UDim2.fromOffset(47, 25); pSub.BackgroundTransparency = 1
	pSub.Font = Enum.Font.Code; pSub.Text = "@" .. LocalPlayer.Name; pSub.TextColor3 = PALETTE.TextMuted
	pSub.TextSize = 10; pSub.TextXAlignment = Enum.TextXAlignment.Left; pSub.TextTruncate = Enum.TextTruncate.AtEnd; pSub.ZIndex = 53; pSub.Parent = profileCard

	local topBar = Instance.new("Frame"); topBar.Position = UDim2.fromOffset(168, 0); topBar.Size = UDim2.new(1, -168, 0, 48)
	topBar.BackgroundTransparency = 1; topBar.ZIndex = 51; topBar.Parent = windowShell
	local tdiv = Instance.new("Frame"); tdiv.Size = UDim2.new(1, -20, 0, 1); tdiv.Position = UDim2.new(0, 10, 1, -1)
	tdiv.BackgroundColor3 = PALETTE.Hairline; tdiv.BackgroundTransparency = 0.35; tdiv.BorderSizePixel = 0; tdiv.ZIndex = 52; tdiv.Parent = topBar

	local breadcrumb = Instance.new("TextLabel"); breadcrumb.Size = UDim2.new(0.48, 0, 1, 0); breadcrumb.Position = UDim2.fromOffset(16, 0)
	breadcrumb.BackgroundTransparency = 1; breadcrumb.Font = Enum.Font.GothamBold; breadcrumb.Text = "Aim Assist"
	breadcrumb.TextColor3 = PALETTE.TextPrimary; breadcrumb.TextSize = 14; breadcrumb.TextXAlignment = Enum.TextXAlignment.Left; breadcrumb.ZIndex = 52; breadcrumb.Parent = topBar

	local statusPill = Instance.new("Frame"); statusPill.Size = UDim2.fromOffset(165, 24); statusPill.Position = UDim2.new(1, -218, 0.5, -12)
	statusPill.BackgroundColor3 = Color3.fromRGB(18, 22, 32); statusPill.BorderSizePixel = 0; statusPill.ZIndex = 52; statusPill.Parent = topBar
	local spc = Instance.new("UICorner"); spc.CornerRadius = UDim.new(1, 0); spc.Parent = statusPill
	local sps = Instance.new("UIStroke"); sps.Color = PALETTE.Hairline; sps.Thickness = 1; sps.Parent = statusPill
	local statusDot = Instance.new("Frame"); statusDot.Size = UDim2.fromOffset(7, 7); statusDot.Position = UDim2.new(0, 9, 0.5, -3)
	statusDot.BackgroundColor3 = Color3.fromRGB(110, 120, 140); statusDot.BorderSizePixel = 0; statusDot.ZIndex = 53; statusDot.Parent = statusPill
	local sdc = Instance.new("UICorner"); sdc.CornerRadius = UDim.new(1, 0); sdc.Parent = statusDot
	local statusPillText = Instance.new("TextLabel"); statusPillText.Size = UDim2.new(1, -24, 1, 0); statusPillText.Position = UDim2.fromOffset(21, 0)
	statusPillText.BackgroundTransparency = 1; statusPillText.Font = Enum.Font.Code; statusPillText.Text = "IDLE  •  F4"
	statusPillText.TextColor3 = PALETTE.TextSecondary; statusPillText.TextSize = 10; statusPillText.TextXAlignment = Enum.TextXAlignment.Left
	statusPillText.TextTruncate = Enum.TextTruncate.AtEnd; statusPillText.ZIndex = 53; statusPillText.Parent = statusPill
	UI.statusDot = statusDot; UI.statusPillText = statusPillText

	local closeBtn = Instance.new("TextButton"); closeBtn.Size = UDim2.fromOffset(28, 28); closeBtn.Position = UDim2.new(1, -42, 0.5, -14)
	closeBtn.BackgroundColor3 = Color3.fromRGB(24, 29, 40); closeBtn.Font = Enum.Font.GothamBold; closeBtn.Text = "—"
	closeBtn.TextColor3 = PALETTE.TextSecondary; closeBtn.TextSize = 12; closeBtn.AutoButtonColor = false; closeBtn.ZIndex = 53; closeBtn.Parent = topBar
	local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(0, 7); cbc.Parent = closeBtn
	local cbs = Instance.new("UIStroke"); cbs.Color = PALETTE.Hairline; cbs.Thickness = 1; cbs.Parent = closeBtn
	attachRippleAndScale(closeBtn, 1.06, 0.92)
	closeBtn.Activated:Connect(function() setPanelVisible(false) end)

	local contentArea = Instance.new("Frame"); contentArea.Position = UDim2.fromOffset(168, 48); contentArea.Size = UDim2.new(1, -168, 1, -48)
	contentArea.BackgroundTransparency = 1; contentArea.ClipsDescendants = true; contentArea.ZIndex = 51; contentArea.Parent = windowShell

	local tabs: { [string]: { page: ScrollingFrame, leftCol: Frame, rightCol: Frame, button: TextButton, iconLabel: TextLabel, textLabel: TextLabel, order: number } } = {}
	local currentTabName = ""
	local tabCounter = 0

	local function selectTab(name: string)
		if currentTabName == name then return end
		currentTabName = name
		breadcrumb.Text = name
		for tabName, data in pairs(tabs) do
			local selected = (tabName == name)
			if selected then
				data.page.Visible = true; data.page.CanvasPosition = Vector2.zero
				data.leftCol.Position = UDim2.fromOffset(0, 10); data.rightCol.Position = UDim2.new(0.5, 5, 0, 10)
				TweenService:Create(data.leftCol, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) }):Play()
				TweenService:Create(data.rightCol, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 5, 0, 0) }):Play()
				TweenService:Create(slidingBar, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(10, (data.order - 1) * 42 + 7) }):Play()
			else
				data.page.Visible = false
			end
			TweenService:Create(data.button, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
				BackgroundTransparency = if selected then 0 else 1,
				BackgroundColor3 = if selected then Color3.fromRGB(22, 28, 40) else Color3.fromRGB(16, 20, 29),
			}):Play()
			TweenService:Create(data.textLabel, TweenInfo.new(0.18), { TextColor3 = if selected then PALETTE.TextPrimary else PALETTE.TextSecondary }):Play()
			data.iconLabel.TextColor3 = if selected then Config.ThemeColor else PALETTE.TextMuted
		end
	end

	local function createTab(name: string, badgeIcon: string)
		tabCounter += 1
		local page = Instance.new("ScrollingFrame"); page.Name = name .. "Page"; page.Size = UDim2.fromScale(1, 1); page.BackgroundTransparency = 1
		page.BorderSizePixel = 0; page.ScrollBarThickness = 3; page.ScrollBarImageTransparency = 0.3; page.CanvasSize = UDim2.fromScale(0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.Visible = false; page.ZIndex = 52; page.Parent = contentArea
		onThemeChanged(function(c) page.ScrollBarImageColor3 = c end)

		local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 12); pad.PaddingBottom = UDim.new(0, 14); pad.PaddingLeft = UDim.new(0, 14); pad.PaddingRight = UDim.new(0, 14); pad.Parent = page
		local leftCol = Instance.new("Frame"); leftCol.Size = UDim2.new(0.5, -5, 0, 0); leftCol.AutomaticSize = Enum.AutomaticSize.Y; leftCol.BackgroundTransparency = 1; leftCol.ZIndex = 52; leftCol.Parent = page
		local ll = Instance.new("UIListLayout"); ll.SortOrder = Enum.SortOrder.LayoutOrder; ll.Padding = UDim.new(0, 10); ll.Parent = leftCol
		local rightCol = Instance.new("Frame"); rightCol.Position = UDim2.new(0.5, 5, 0, 0); rightCol.Size = UDim2.new(0.5, -5, 0, 0); rightCol.AutomaticSize = Enum.AutomaticSize.Y; rightCol.BackgroundTransparency = 1; rightCol.ZIndex = 52; rightCol.Parent = page
		local rl = Instance.new("UIListLayout"); rl.SortOrder = Enum.SortOrder.LayoutOrder; rl.Padding = UDim.new(0, 10); rl.Parent = rightCol

		local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 36); btn.BackgroundColor3 = Color3.fromRGB(22, 28, 40)
		btn.BackgroundTransparency = 1; btn.Text = ""; btn.AutoButtonColor = false; btn.LayoutOrder = tabCounter; btn.ZIndex = 54; btn.Parent = navList
		local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 7); bc.Parent = btn

		local iconLabel = Instance.new("TextLabel"); iconLabel.Size = UDim2.fromOffset(22, 36); iconLabel.Position = UDim2.fromOffset(10, 0); iconLabel.BackgroundTransparency = 1
		iconLabel.Font = Enum.Font.GothamBold; iconLabel.Text = badgeIcon; iconLabel.TextColor3 = PALETTE.TextMuted; iconLabel.TextSize = 12; iconLabel.ZIndex = 55; iconLabel.Parent = btn
		local textLabel = Instance.new("TextLabel"); textLabel.Size = UDim2.new(1, -36, 1, 0); textLabel.Position = UDim2.fromOffset(34, 0); textLabel.BackgroundTransparency = 1
		textLabel.Font = Enum.Font.GothamSemibold; textLabel.Text = name; textLabel.TextColor3 = PALETTE.TextSecondary; textLabel.TextSize = 12
		textLabel.TextXAlignment = Enum.TextXAlignment.Left; textLabel.ZIndex = 55; textLabel.Parent = btn

		attachRippleAndScale(btn, 1.01, 0.98)
		btn.Activated:Connect(function() selectTab(name) end)
		onThemeChanged(function(c) if currentTabName == name then iconLabel.TextColor3 = c end end)

		tabs[name] = { page = page, leftCol = leftCol, rightCol = rightCol, button = btn, iconLabel = iconLabel, textLabel = textLabel, order = tabCounter }
		return leftCol, rightCol
	end

	local aimL, aimR = createTab("Aim Assist", "◎")
	local visL, visR = createTab("Visuals / Radar", "◈")
	local movL, movR = createTab("Movement", "⚡")
	local setL, setR = createTab("Settings", "⚙")

	buildAimTab(aimL, aimR)
	buildVisualsTab(visL, visR)
	buildMovementTab(movL, movR)
	buildSettingsTab(setL, setR)
	selectTab("Aim Assist")

	do
		local dragging = false
		local dragStart = Vector3.zero
		local startPos = UDim2.new()
		local function beginDrag(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true; dragStart = input.Position; startPos = mainFrame.Position
			end
		end
		topBar.InputBegan:Connect(beginDrag); brandBox.InputBegan:Connect(beginDrag)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = input.Position - dragStart
				TweenService:Create(mainFrame, TweenInfo.new(0.06, Enum.EasingStyle.Sine), {
					Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y),
				}):Play()
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then dragging = false end
		end)
	end

	do
		local dragging = false
		local moved = 0
		local dragStart = Vector3.zero
		local startPos = UDim2.new()
		miniOrb.MouseEnter:Connect(function() TweenService:Create(orbScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.08 }):Play() end)
		miniOrb.MouseLeave:Connect(function() TweenService:Create(orbScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Scale = 1 }):Play() end)
		miniOrb.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true; moved = 0; dragStart = input.Position; startPos = miniOrb.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = input.Position - dragStart; moved = d.Magnitude
				TweenService:Create(miniOrb, TweenInfo.new(0.06, Enum.EasingStyle.Sine), {
					Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y),
				}):Play()
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				if moved < 6 then setPanelVisible(true) end
			end
		end)
	end
end

buildEntireUI()
applyMouseLockForMenu(Config.PanelVisible)
elevateGuiToTop()

--------------------------------------------------------------------------------
-- 7. BACKGROUND LOOPS, INPUT & RUNTIME CONNECTIONS
--------------------------------------------------------------------------------
task.spawn(function()
	while debugScreenGui and debugScreenGui.Parent do
		local orb = UI.miniOrb
		local stroke = UI.orbStroke
		if orb and stroke and orb.Visible then
			local t1 = TweenService:Create(stroke, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.55 })
			t1:Play(); t1.Completed:Wait()
			if not orb.Visible then continue end
			local t2 = TweenService:Create(stroke, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.1 })
			t2:Play(); t2.Completed:Wait()
		else
			task.wait(0.3)
		end
	end
end)

task.spawn(function()
	while debugScreenGui and debugScreenGui.Parent do
		task.wait(3)
		elevateGuiToTop()
	end
end)

task.spawn(function()
	while debugScreenGui and debugScreenGui.Parent do
		task.wait(1)
		if Config.VisualsEnabled and Config.AutoRefreshESP then
			clearAllEntityVisuals()
			purgeSelfFromRegistries()
			refreshAllVisuals()
			updateEntityVisualsFrame()
		end
	end
end)

PlayerGui.ChildAdded:Connect(function(child)
	if child ~= debugScreenGui and child:IsA("ScreenGui") then
		task.defer(elevateGuiToTop)
	end
end)

local function doesInputMatchTrigger(input: InputObject): boolean
	if Config.TriggerSource == "RMB" then return input.UserInputType == Enum.UserInputType.MouseButton2
	elseif Config.TriggerSource == "LMB" then return input.UserInputType == Enum.UserInputType.MouseButton1
	elseif Config.TriggerSource == "Key" then return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Config.TriggerKeyCode end
	return false
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if State.isListeningForKeybind then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			State.isListeningForKeybind = false
			if input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode ~= Enum.KeyCode.Unknown then
				Config.TriggerKeyCode = input.KeyCode
			end
			if UI.keybindBtn then UI.keybindBtn.Text = "[ " .. Config.TriggerKeyCode.Name .. " ]" end
		end
		return
	end

	if input.KeyCode == Enum.KeyCode.F4 then
		setPanelVisible(not Config.PanelVisible)
		return
	end
	if gameProcessed then return end

	if input.KeyCode == Enum.KeyCode.Equals then
		if Setters.setFlyToggle then Setters.setFlyToggle(not Config.FlyEnabled) end
		return
	end

	if input.KeyCode == Enum.KeyCode.ButtonL2 then
		State.isHoldingL2 = true
	elseif doesInputMatchTrigger(input) then
		if Config.ActivationBehavior == "Toggle" then
			State.isToggleAimActive = not State.isToggleAimActive
		else
			State.isHoldAimActive = true
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.ButtonL2 then
		State.isHoldingL2 = false
	elseif doesInputMatchTrigger(input) then
		State.isHoldAimActive = false
	end
end)

RunService.Stepped:Connect(function()
	updateNoClipStep()
	enforceAimPostStep()
end)

RunService.Heartbeat:Connect(function()
	enforceAimPostStep()
end)

RunService.RenderStepped:Connect(function()
	enforceAimPostStep()
end)

RunService:BindToRenderStep("ShooterAimAssistStep", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
	updateAimAssist(dt)

	if Config.ChromaEnabled then
		State.chromaHue = (State.chromaHue + dt * 0.14) % 1
		setThemeColor(Color3.fromHSV(State.chromaHue, 0.85, 1))
	end

	local aimActive = isAimAssistTriggered()
	local fovStroke = UI.fovStroke
	local statusDot = UI.statusDot
	local statusPillText = UI.statusPillText
	local aimSnapLine = UI.aimSnapLine
	local camera = Workspace.CurrentCamera

	-- Cập nhật đường kẻ Aim Lock Line từ tâm FOV tới mục tiêu đang ghim
	if aimSnapLine then
		if Config.AimAssistEnabled and Config.ShowAimLine and aimActive and State.activeAimTargetPart and State.activeAimTargetPart.Parent and camera then
			local vp, onScreen = camera:WorldToViewportPoint(State.activeAimTargetPart.Position)
			if onScreen and vp.Z > 0 then
				local p1 = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
				local p2 = Vector2.new(vp.X, vp.Y)
				local delta = p2 - p1
				local mid = (p1 + p2) * 0.5
				aimSnapLine.Position = UDim2.fromOffset(mid.X, mid.Y)
				aimSnapLine.Size = UDim2.fromOffset(delta.Magnitude, 1.5)
				aimSnapLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))
				aimSnapLine.Visible = true
			else
				aimSnapLine.Visible = false
			end
		else
			aimSnapLine.Visible = false
		end
	end

	if fovStroke and statusDot and statusPillText then
		if aimActive and State.currentAimTargetName ~= "None" then
			fovStroke.Color = Color3.fromRGB(80, 235, 145); fovStroke.Transparency = 0.2
			statusDot.BackgroundColor3 = Color3.fromRGB(80, 235, 145)
			statusPillText.Text = string.format("LOCK: %s (%dm)", State.currentAimTargetName, State.currentAimTargetDist)
			statusPillText.TextColor3 = Color3.fromRGB(145, 245, 185)
		elseif aimActive then
			fovStroke.Color = Config.ThemeColor; fovStroke.Transparency = 0.3
			statusDot.BackgroundColor3 = Config.ThemeColor
			statusPillText.Text = "SCANNING  •  F4"
			statusPillText.TextColor3 = PALETTE.TextPrimary
		else
			fovStroke.Color = Color3.fromRGB(255, 255, 255); fovStroke.Transparency = 0.6
			statusDot.BackgroundColor3 = Color3.fromRGB(110, 120, 140)
			statusPillText.Text = "IDLE  •  F4"
			statusPillText.TextColor3 = PALETTE.TextSecondary
		end
	end

	if Config.PanelVisible and UI.diagLabel then
		local visualCount = 0
		for _ in pairs(entityVisualsMap) do visualCount += 1 end
		local npcCount = 0
		for _ in pairs(npcRegistry) do npcCount += 1 end
		local targetText = if State.currentAimTargetName ~= "None"
			then string.format("%s [%s] (%dm)", State.currentAimTargetName, State.currentAimTargetPartName, State.currentAimTargetDist)
			else "None"
		UI.diagLabel.Text = string.format("Target: %s\nVisuals: %d  |  NPCs: %d\nDisplayOrder: %d", targetText, visualCount, npcCount, debugScreenGui.DisplayOrder)
	end
end)

RunService:BindToRenderStep("TacticalMenuMouseForceStep", Enum.RenderPriority.Last.Value + 1, function()
	if Config.PanelVisible then
		if UI.modalUnlocker then UI.modalUnlocker.Modal = true end
		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then UserInputService.MouseBehavior = Enum.MouseBehavior.Default end
		if not UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled = true end
	end
	enforceAimPostStep()
	updateEntityVisualsFrame()
	updateFlyStep()
	updateLoopStatsStep()
end)

for _, player in ipairs(Players:GetPlayers()) do trackPlayer(player) end
Players.PlayerAdded:Connect(function(player)
	trackPlayer(player)
	if Config.JoinNotifications and player ~= LocalPlayer then
		pushToast("Player Connected", player.DisplayName .. " joined the server", 4.0)
	end
end)
Players.PlayerRemoving:Connect(untrackPlayer)

for _, desc in ipairs(Workspace:GetDescendants()) do
	if desc:IsA("Humanoid") then tryRegisterNpcFromHumanoid(desc) end
end
Workspace.DescendantAdded:Connect(function(desc)
	if desc:IsA("Humanoid") then tryRegisterNpcFromHumanoid(desc) end
end)

LocalPlayer.CharacterAdded:Connect(function(character)
	untrackNpc(character); purgeSelfFromRegistries()
	if Setters.setFlyToggle then Setters.setFlyToggle(false) end
	resetAimRuntimeState()
end)

LocalPlayer:GetPropertyChangedSignal("Character"):Connect(purgeSelfFromRegistries)
LocalPlayer:GetPropertyChangedSignal("Team"):Connect(refreshAllVisuals)
LocalPlayer:GetPropertyChangedSignal("Neutral"):Connect(refreshAllVisuals)

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	purgeSelfFromRegistries(); resetAimRuntimeState()
	local newFolder = getHighlightFolder()
	for _, visuals in pairs(entityVisualsMap) do
		if visuals.highlight then visuals.highlight.Parent = newFolder end
	end
end)

task.defer(function()
	if UI.updateSelectedPartHeader then UI.updateSelectedPartHeader() end
	if UI.rebuildPartList then UI.rebuildPartList() end
	pushToast("VORTEX Studio Loaded", "Press F4 or click — to toggle menu", 4.5)
end)
