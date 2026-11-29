-- Grants and auto-equips rod Tools when players walk next to display rods in Workspace.Rod Gallery.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local RodToolBuilder = require(ReplicatedStorage:WaitForChild("RodToolBuilder"))

local GALLERY_NAME = "Rod Gallery"
local CHECK_INTERVAL = 0.1
local TRIGGER_SIDE_PAD = 1.4
local TRIGGER_END_PAD = 1.15
local TRIGGER_HEIGHT = 4.5

local toolsFolder = ServerStorage:FindFirstChild("RodTools")
if not toolsFolder then
	toolsFolder = Instance.new("Folder")
	toolsFolder.Name = "RodTools"
	toolsFolder.Parent = ServerStorage
end

type GalleryEntry = {
	model: Model,
	rodId: string,
	shaft: BasePart,
	halfLen: number,
	template: Tool,
}

local entries: { GalleryEntry } = {}
local lastZone: { [Player]: string? } = {}

local function findShaft(model: Model): BasePart?
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Name:lower():find("blank") then
			return d
		end
	end
	return model:FindFirstChildWhichIsA("BasePart", true)
end

local function ensureLabel(model: Model, shaft: BasePart)
	if model:FindFirstChild("RodLabel", true) then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "RodLabel"
	gui.Adornee = shaft
	gui.Size = UDim2.fromOffset(170, 44)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 1.35, 0)
	gui.MaxDistance = 26
	gui.AlwaysOnTop = false

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.58, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 15
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextStrokeTransparency = 0.35
	title.Text = model.Name
	title.Parent = gui

	local sub = Instance.new("TextLabel")
	sub.Position = UDim2.fromScale(0, 0.56)
	sub.Size = UDim2.new(1, 0, 0.44, 0)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 11
	sub.TextColor3 = Color3.fromRGB(205, 225, 255)
	sub.TextStrokeTransparency = 0.45
	sub.Text = "Walk near to equip"
	sub.Parent = gui

	gui.Parent = shaft
end

local function registerGalleryRod(model: Instance)
	if not model:IsA("Model") then
		return
	end
	local rodId = model:GetAttribute("RodId")
	if typeof(rodId) ~= "string" or rodId == "" then
		return
	end
	for _, existing in entries do
		if existing.model == model then
			return
		end
	end
	local shaft = findShaft(model)
	if not shaft then
		return
	end

	local oldTemplate = toolsFolder:FindFirstChild(model.Name)
	if oldTemplate then
		oldTemplate:Destroy()
	end
	local template = RodToolBuilder.buildFromModel(model)
	template.Parent = toolsFolder

	ensureLabel(model, shaft)

	table.insert(entries, {
		model = model,
		rodId = rodId,
		shaft = shaft,
		halfLen = math.max(shaft.Size.Z * 0.5, 1.5),
		template = template,
	})
end

local function findGallery(): Folder?
	local g = workspace:FindFirstChild(GALLERY_NAME)
	return (g and g:IsA("Folder")) and g or nil
end

local gallery = findGallery()
if gallery then
	for _, child in gallery:GetChildren() do
		registerGalleryRod(child)
	end
	gallery.ChildAdded:Connect(registerGalleryRod)
end

local function findOwnedRod(player: Player, rodId: string): Tool?
	local char = player.Character
	if char then
		for _, child in char:GetChildren() do
			if child:IsA("Tool") and child:GetAttribute("RodId") == rodId then
				return child
			end
		end
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack then
		for _, child in backpack:GetChildren() do
			if child:IsA("Tool") and child:GetAttribute("RodId") == rodId then
				return child
			end
		end
	end
	return nil
end

local function getEquippedRodId(char: Model): string?
	for _, child in char:GetChildren() do
		if child:IsA("Tool") then
			local id = child:GetAttribute("RodId")
			if typeof(id) == "string" then
				return id
			end
		end
	end
	return nil
end

local function equipRodForPlayer(player: Player, entry: GalleryEntry)
	local char = player.Character
	if not char then
		return
	end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	if getEquippedRodId(char) == entry.rodId then
		return
	end

	local tool = findOwnedRod(player, entry.rodId)
	if not tool then
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not backpack then
			return
		end
		tool = entry.template:Clone()
		tool.Parent = backpack
	end
	humanoid:EquipTool(tool)
end

local function closestNearbyEntry(pos: Vector3): GalleryEntry?
	local best: GalleryEntry? = nil
	local bestDist = math.huge
	for _, entry in entries do
		if entry.model.Parent and entry.shaft.Parent then
			local localPos = entry.shaft.CFrame:PointToObjectSpace(pos)
			if math.abs(localPos.Y) <= TRIGGER_HEIGHT
				and math.abs(localPos.X) <= TRIGGER_SIDE_PAD
				and math.abs(localPos.Z) <= (entry.halfLen + TRIGGER_END_PAD)
			then
				local dist = math.abs(localPos.X)
				if dist < bestDist then
					bestDist = dist
					best = entry
				end
			end
		end
	end
	return best
end

Players.PlayerRemoving:Connect(function(player)
	lastZone[player] = nil
end)

task.spawn(function()
	while true do
		task.wait(CHECK_INTERVAL)
		for _, player in Players:GetPlayers() do
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
				local entry = closestNearbyEntry(root.Position)
				local newZone = entry and entry.rodId or nil
				if newZone and lastZone[player] ~= newZone then
					lastZone[player] = newZone
					equipRodForPlayer(player, entry :: GalleryEntry)
				elseif not newZone then
					lastZone[player] = nil
				end
			else
				lastZone[player] = nil
			end
		end
	end
end)
