-- Client animator for Fishing Frontiers rod auras and on-rod effects (gallery Models + equipped Tools).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local RodAura = require(ReplicatedStorage:WaitForChild("RodAura"))

local tracked: { [Instance]: boolean } = {}
local pending: { [Instance]: RBXScriptConnection } = {}

local function getReducedEffects(): boolean
	local player = Players.LocalPlayer
	if player and player:GetAttribute("ReducedEffects") == true then
		return true
	end
	local ok, q = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return ok and q > 0 and q <= 2
end

local function hasMesh(inst: Instance): boolean
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Handle" then
			return true
		end
	end
	return false
end

local function clearTrails(inst: Instance)
	for _, d in inst:GetDescendants() do
		if d:IsA("Trail") and d.Name == "RodTipTrail" then
			d:Clear()
		end
	end
end

local function applyWhenReady(inst: Instance, rodId: string)
	if tracked[inst] then
		return
	end
	if hasMesh(inst) then
		if pending[inst] then
			pending[inst]:Disconnect()
			pending[inst] = nil
		end
		tracked[inst] = true
		RodAura.apply(inst, rodId, getReducedEffects())
		if inst:IsA("Tool") then
			inst.Equipped:Connect(function()
				clearTrails(inst)
			end)
		end
		inst.Destroying:Connect(function()
			tracked[inst] = nil
			if pending[inst] then
				pending[inst]:Disconnect()
				pending[inst] = nil
			end
		end)
	elseif not pending[inst] then
		pending[inst] = inst.DescendantAdded:Connect(function()
			if inst.Parent and hasMesh(inst) then
				applyWhenReady(inst, rodId)
			end
		end)
	end
end

local function registerRod(inst: Instance)
	if not (inst:IsA("Model") or inst:IsA("Tool")) then
		return
	end
	-- If a Tool already owns the RodId, don't separately register its inner display Model.
	if inst:IsA("Model") and inst.Parent and inst.Parent:IsA("Tool") and inst.Parent:GetAttribute("RodId") then
		return
	end
	local rodId = inst:GetAttribute("RodId")
	if typeof(rodId) ~= "string" or not RodAura.presets[rodId] then
		return
	end
	applyWhenReady(inst, rodId)
end

for _, d in workspace:GetDescendants() do
	registerRod(d)
end

workspace.DescendantAdded:Connect(registerRod)

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for rod in pairs(tracked) do
		if rod.Parent and rod:IsDescendantOf(workspace) then
			RodAura.step(rod, t)
		end
	end
end)
