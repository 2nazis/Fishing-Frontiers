--!strict
-- LightingController: single client owner of Fishing Frontiers world lighting transitions.
-- Reads server/workspace mood attributes (LightingMood) and player overrides (LightingOverride, ReducedEffects).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LightingRecipes = require(ReplicatedStorage:WaitForChild("LightingRecipes"))

local DEFAULT_MOOD = "TropicalParadise"
local TRANSITION_SECONDS = 1.6

local localPlayer = Players.LocalPlayer
local activeMood = ""
local activeReduced = false

local function isReducedEffects(): boolean
	if localPlayer and localPlayer:GetAttribute("ReducedEffects") == true then
		return true
	end
	local ok, quality = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return ok and quality > 0 and quality <= 2
end

local function resolveMoodName(): string
	if localPlayer then
		local override = localPlayer:GetAttribute("LightingOverride")
		if typeof(override) == "string" and LightingRecipes.isValid(override) then
			return override
		end
	end
	local worldMood = Workspace:GetAttribute("LightingMood")
	if typeof(worldMood) == "string" and LightingRecipes.isValid(worldMood) then
		return worldMood
	end
	return DEFAULT_MOOD
end

local function syncLighting(immediate: boolean?)
	local targetMood = resolveMoodName()
	local reduced = isReducedEffects()
	if targetMood == activeMood and reduced == activeReduced then
		return
	end
	activeMood = targetMood
	activeReduced = reduced
	LightingRecipes.apply(targetMood, if immediate then 0 else TRANSITION_SECONDS, reduced)
end

syncLighting(true)

Workspace:GetAttributeChangedSignal("LightingMood"):Connect(function()
	syncLighting(false)
end)

if localPlayer then
	localPlayer:GetAttributeChangedSignal("LightingOverride"):Connect(function()
		syncLighting(false)
	end)
	localPlayer:GetAttributeChangedSignal("ReducedEffects"):Connect(function()
		syncLighting(false)
	end)
end
