--!strict
-- LightingRecipes: data-driven zone and time-of-day lighting bundles for Fishing Frontiers.
-- Owns Lighting properties, Terrain.Clouds, Terrain water look, and named post-processing instances.

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

export type LightingRecipe = {
	lighting: { [string]: any },
	atmosphere: { [string]: any },
	bloom: { [string]: any },
	grade: { [string]: any },
	sunRays: { [string]: any },
	clouds: { [string]: any },
	water: { [string]: any },
	sky: { [string]: any }?,
	wind: Vector3?,
}

export type LightingSnapshot = {
	lightingProps: { [string]: any },
	terrainWater: { [string]: any },
	globalWind: Vector3,
	lightingChildren: { Instance },
	cloudsClone: Clouds?,
}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local SNAPSHOT_LIGHTING_PROPS = {
	"Ambient",
	"OutdoorAmbient",
	"Brightness",
	"ColorShift_Top",
	"ColorShift_Bottom",
	"EnvironmentDiffuseScale",
	"EnvironmentSpecularScale",
	"ExposureCompensation",
	"GlobalShadows",
	"ShadowSoftness",
	"ClockTime",
	"GeographicLatitude",
	"LightingStyle",
	"PrioritizeLightingQuality",
}

local Recipes: { [string]: LightingRecipe } = {
	-- Starter hub & default: bright tropical daylight tuned for stylized islands + Metal/Glass/Neon rods.
	TropicalParadise = {
		lighting = {
			LightingStyle = Enum.LightingStyle.Soft,
			PrioritizeLightingQuality = true,
			GlobalShadows = true,
			ShadowSoftness = 0.25,
			ClockTime = 14.8,
			GeographicLatitude = 22,
			Ambient = rgb(98, 114, 134),
			OutdoorAmbient = rgb(132, 152, 174),
			Brightness = 2.6,
			ColorShift_Top = rgb(255, 236, 200),
			ColorShift_Bottom = rgb(64, 96, 128),
			EnvironmentDiffuseScale = 0.35,
			EnvironmentSpecularScale = 0.50,
			ExposureCompensation = 0.05,
		},
		atmosphere = {
			Density = 0.24,
			Offset = 0.18,
			Color = rgb(178, 224, 255),
			Decay = rgb(96, 168, 228),
			Glare = 0.35,
			Haze = 1.1,
		},
		bloom = {
			Enabled = true,
			Intensity = 0.55,
			Size = 28,
			Threshold = 1.15,
		},
		grade = {
			Enabled = true,
			Brightness = 0.02,
			Contrast = 0.08,
			Saturation = 0.14,
			TintColor = rgb(255, 252, 246),
		},
		sunRays = {
			Enabled = true,
			Intensity = 0.06,
			Spread = 0.55,
		},
		clouds = {
			Enabled = true,
			Cover = 0.48,
			Density = 0.55,
			Color = rgb(255, 252, 246),
		},
		water = {
			WaterColor = rgb(18, 138, 162),
			WaterReflectance = 0.65,
			WaterTransparency = 0.25,
			WaterWaveSize = 0.16,
			WaterWaveSpeed = 12,
		},
		sky = {
			CelestialBodiesShown = true,
			SunAngularSize = 18,
			MoonAngularSize = 11,
			StarCount = 3000,
		},
		wind = Vector3.new(8, 0, 4),
	},

	-- Scenic tropical sunset for dusk voyages and dock ambiance.
	GoldenHour = {
		lighting = {
			LightingStyle = Enum.LightingStyle.Soft,
			PrioritizeLightingQuality = true,
			GlobalShadows = true,
			ShadowSoftness = 0.30,
			ClockTime = 17.6,
			GeographicLatitude = 24,
			Ambient = rgb(96, 74, 82),
			OutdoorAmbient = rgb(138, 106, 98),
			Brightness = 2.25,
			ColorShift_Top = rgb(255, 192, 124),
			ColorShift_Bottom = rgb(72, 48, 92),
			EnvironmentDiffuseScale = 0.40,
			EnvironmentSpecularScale = 0.55,
			ExposureCompensation = 0.05,
		},
		atmosphere = {
			Density = 0.34,
			Offset = 0.20,
			Color = rgb(255, 202, 162),
			Decay = rgb(200, 122, 114),
			Glare = 0.45,
			Haze = 1.6,
		},
		bloom = {
			Enabled = true,
			Intensity = 0.68,
			Size = 32,
			Threshold = 1.10,
		},
		grade = {
			Enabled = true,
			Brightness = 0.01,
			Contrast = 0.10,
			Saturation = 0.12,
			TintColor = rgb(255, 244, 232),
		},
		sunRays = {
			Enabled = true,
			Intensity = 0.08,
			Spread = 0.65,
		},
		clouds = {
			Enabled = true,
			Cover = 0.54,
			Density = 0.62,
			Color = rgb(255, 214, 182),
		},
		water = {
			WaterColor = rgb(24, 112, 138),
			WaterReflectance = 0.80,
			WaterTransparency = 0.28,
			WaterWaveSize = 0.18,
			WaterWaveSpeed = 11,
		},
		sky = {
			CelestialBodiesShown = true,
			SunAngularSize = 21,
			MoonAngularSize = 11,
			StarCount = 3000,
		},
		wind = Vector3.new(6, 0, 5),
	},

	-- Readable moonlit ocean night: blue hue + lower saturation + ambient high enough for mobile silhouettes.
	ReadableNight = {
		lighting = {
			LightingStyle = Enum.LightingStyle.Soft,
			PrioritizeLightingQuality = true,
			GlobalShadows = true,
			ShadowSoftness = 0.35,
			ClockTime = 23.2,
			GeographicLatitude = 22,
			Ambient = rgb(68, 84, 124),
			OutdoorAmbient = rgb(92, 114, 158),
			Brightness = 0.85,
			ColorShift_Top = rgb(148, 174, 255),
			ColorShift_Bottom = rgb(28, 38, 72),
			EnvironmentDiffuseScale = 0.25,
			EnvironmentSpecularScale = 0.55,
			ExposureCompensation = 0.20,
		},
		atmosphere = {
			Density = 0.30,
			Offset = 0.08,
			Color = rgb(66, 84, 134),
			Decay = rgb(34, 42, 82),
			Glare = 0.15,
			Haze = 0.8,
		},
		bloom = {
			Enabled = true,
			Intensity = 0.80,
			Size = 32,
			Threshold = 0.95,
		},
		grade = {
			Enabled = true,
			Brightness = 0.0,
			Contrast = 0.10,
			Saturation = -0.08,
			TintColor = rgb(222, 234, 255),
		},
		sunRays = {
			Enabled = false,
			Intensity = 0,
			Spread = 0.5,
		},
		clouds = {
			Enabled = true,
			Cover = 0.42,
			Density = 0.50,
			Color = rgb(148, 166, 208),
		},
		water = {
			WaterColor = rgb(12, 68, 104),
			WaterReflectance = 0.70,
			WaterTransparency = 0.22,
			WaterWaveSize = 0.14,
			WaterWaveSpeed = 9,
		},
		sky = {
			CelestialBodiesShown = true,
			SunAngularSize = 18,
			MoonAngularSize = 14,
			StarCount = 4500,
		},
		wind = Vector3.new(5, 0, 3),
	},

	-- Frozen Ocean biome: high bloom threshold so ice/snow never clips, crisp blue shadows.
	FrozenOcean = {
		lighting = {
			LightingStyle = Enum.LightingStyle.Soft,
			PrioritizeLightingQuality = true,
			GlobalShadows = true,
			ShadowSoftness = 0.25,
			ClockTime = 11.2,
			GeographicLatitude = 58,
			Ambient = rgb(118, 134, 162),
			OutdoorAmbient = rgb(152, 170, 198),
			Brightness = 2.4,
			ColorShift_Top = rgb(220, 238, 255),
			ColorShift_Bottom = rgb(88, 114, 152),
			EnvironmentDiffuseScale = 0.35,
			EnvironmentSpecularScale = 0.55,
			ExposureCompensation = 0,
		},
		atmosphere = {
			Density = 0.34,
			Offset = 0.18,
			Color = rgb(206, 224, 246),
			Decay = rgb(146, 170, 212),
			Glare = 0.30,
			Haze = 1.0,
		},
		bloom = {
			Enabled = true,
			Intensity = 0.48,
			Size = 24,
			Threshold = 1.38,
		},
		grade = {
			Enabled = true,
			Brightness = 0.01,
			Contrast = 0.08,
			Saturation = -0.15,
			TintColor = rgb(238, 248, 255),
		},
		sunRays = {
			Enabled = true,
			Intensity = 0.05,
			Spread = 0.50,
		},
		clouds = {
			Enabled = true,
			Cover = 0.58,
			Density = 0.65,
			Color = rgb(236, 244, 255),
		},
		water = {
			WaterColor = rgb(22, 108, 148),
			WaterReflectance = 0.72,
			WaterTransparency = 0.24,
			WaterWaveSize = 0.22,
			WaterWaveSpeed = 14,
		},
		sky = {
			CelestialBodiesShown = true,
			SunAngularSize = 17,
			MoonAngularSize = 11,
			StarCount = 3000,
		},
		wind = Vector3.new(12, 0, -6),
	},

	-- Deep Sea biome: glowing ruins above a dark trench; lower bloom threshold so bioluminescence pops.
	DeepSea = {
		lighting = {
			LightingStyle = Enum.LightingStyle.Soft,
			PrioritizeLightingQuality = true,
			GlobalShadows = true,
			ShadowSoftness = 0.40,
			ClockTime = 1.5,
			GeographicLatitude = 18,
			Ambient = rgb(44, 68, 102),
			OutdoorAmbient = rgb(62, 94, 136),
			Brightness = 0.75,
			ColorShift_Top = rgb(110, 198, 232),
			ColorShift_Bottom = rgb(18, 42, 76),
			EnvironmentDiffuseScale = 0.25,
			EnvironmentSpecularScale = 0.60,
			ExposureCompensation = 0.18,
		},
		atmosphere = {
			Density = 0.44,
			Offset = 0.05,
			Color = rgb(44, 108, 144),
			Decay = rgb(16, 48, 86),
			Glare = 0.15,
			Haze = 1.8,
		},
		bloom = {
			Enabled = true,
			Intensity = 0.95,
			Size = 36,
			Threshold = 0.92,
		},
		grade = {
			Enabled = true,
			Brightness = 0,
			Contrast = 0.12,
			Saturation = -0.05,
			TintColor = rgb(206, 236, 250),
		},
		sunRays = {
			Enabled = false,
			Intensity = 0,
			Spread = 0.5,
		},
		clouds = {
			Enabled = true,
			Cover = 0.72,
			Density = 0.78,
			Color = rgb(72, 112, 148),
		},
		water = {
			WaterColor = rgb(10, 58, 92),
			WaterReflectance = 0.60,
			WaterTransparency = 0.18,
			WaterWaveSize = 0.24,
			WaterWaveSpeed = 15,
		},
		sky = {
			CelestialBodiesShown = true,
			SunAngularSize = 14,
			MoonAngularSize = 13,
			StarCount = 4000,
		},
		wind = Vector3.new(10, 0, 8),
	},

	-- Volcano Bay biome: warm ember underglow via ColorShift_Bottom without flooding local lights.
	VolcanoBay = {
		lighting = {
			LightingStyle = Enum.LightingStyle.Soft,
			PrioritizeLightingQuality = true,
			GlobalShadows = true,
			ShadowSoftness = 0.30,
			ClockTime = 18.2,
			GeographicLatitude = 16,
			Ambient = rgb(92, 54, 42),
			OutdoorAmbient = rgb(122, 74, 56),
			Brightness = 1.6,
			ColorShift_Top = rgb(255, 168, 108),
			ColorShift_Bottom = rgb(255, 92, 36),
			EnvironmentDiffuseScale = 0.30,
			EnvironmentSpecularScale = 0.55,
			ExposureCompensation = 0.05,
		},
		atmosphere = {
			Density = 0.42,
			Offset = 0.12,
			Color = rgb(184, 98, 68),
			Decay = rgb(112, 46, 36),
			Glare = 0.25,
			Haze = 2.0,
		},
		bloom = {
			Enabled = true,
			Intensity = 0.85,
			Size = 34,
			Threshold = 1.0,
		},
		grade = {
			Enabled = true,
			Brightness = 0.0,
			Contrast = 0.14,
			Saturation = 0.08,
			TintColor = rgb(255, 236, 222),
		},
		sunRays = {
			Enabled = true,
			Intensity = 0.05,
			Spread = 0.50,
		},
		clouds = {
			Enabled = true,
			Cover = 0.68,
			Density = 0.80,
			Color = rgb(168, 118, 102),
		},
		water = {
			WaterColor = rgb(36, 68, 76),
			WaterReflectance = 0.72,
			WaterTransparency = 0.22,
			WaterWaveSize = 0.20,
			WaterWaveSpeed = 13,
		},
		sky = {
			CelestialBodiesShown = true,
			SunAngularSize = 20,
			MoonAngularSize = 11,
			StarCount = 2500,
		},
		wind = Vector3.new(-7, 0, 9),
	},

	-- Void Frontier / Central Monument / Void Rod showcase mood: dark violet base + crisp Neon/ForceField bloom.
	VoidFrontier = {
		lighting = {
			LightingStyle = Enum.LightingStyle.Soft,
			PrioritizeLightingQuality = true,
			GlobalShadows = true,
			ShadowSoftness = 0.35,
			ClockTime = 0.5,
			GeographicLatitude = 12,
			Ambient = rgb(44, 32, 68),
			OutdoorAmbient = rgb(64, 46, 98),
			Brightness = 0.55,
			ColorShift_Top = rgb(176, 124, 255),
			ColorShift_Bottom = rgb(62, 22, 110),
			EnvironmentDiffuseScale = 0.25,
			EnvironmentSpecularScale = 0.65,
			ExposureCompensation = 0.22,
		},
		atmosphere = {
			Density = 0.44,
			Offset = 0.06,
			Color = rgb(58, 32, 88),
			Decay = rgb(22, 10, 42),
			Glare = 0.20,
			Haze = 2.2,
		},
		bloom = {
			Enabled = true,
			Intensity = 1.05,
			Size = 40,
			Threshold = 0.90,
		},
		grade = {
			Enabled = true,
			Brightness = 0.0,
			Contrast = 0.16,
			Saturation = 0.10,
			TintColor = rgb(232, 218, 255),
		},
		sunRays = {
			Enabled = false,
			Intensity = 0,
			Spread = 0.5,
		},
		clouds = {
			Enabled = true,
			Cover = 0.62,
			Density = 0.72,
			Color = rgb(118, 86, 168),
		},
		water = {
			WaterColor = rgb(28, 22, 66),
			WaterReflectance = 0.78,
			WaterTransparency = 0.20,
			WaterWaveSize = 0.16,
			WaterWaveSpeed = 10,
		},
		sky = {
			CelestialBodiesShown = true,
			SunAngularSize = 14,
			MoonAngularSize = 15,
			StarCount = 5000,
		},
		wind = Vector3.new(6, 0, -8),
	},
}

local function ensureOwned(parent: Instance, className: string, preferredName: string): Instance
	local byName = parent:FindFirstChild(preferredName)
	if byName and byName.ClassName == className then
		return byName
	end
	local byClass = parent:FindFirstChildOfClass(className)
	if byClass then
		byClass.Name = preferredName
		return byClass
	end
	local inst = Instance.new(className)
	inst.Name = preferredName
	inst.Parent = parent
	return inst
end

local function applyProps(target: Instance, props: { [string]: any }, duration: number, activeTweens: { Tween }?)
	local tweenable: { [string]: any } = {}
	local hasTweenable = false
	for key, value in props do
		local t = typeof(value)
		if duration > 0 and (t == "number" or t == "Color3") then
			tweenable[key] = value
			hasTweenable = true
		else
			(target :: any)[key] = value
		end
	end
	if hasTweenable and duration > 0 then
		local tween = TweenService:Create(target, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), tweenable)
		tween:Play()
		if activeTweens then
			table.insert(activeTweens, tween)
		end
	end
end

local LightingRecipes = {}
LightingRecipes.Recipes = Recipes

local runningTweens: { Tween } = {}

function LightingRecipes.isValid(name: string): boolean
	return Recipes[name] ~= nil
end

function LightingRecipes.list(): { string }
	local names = {}
	for name in Recipes do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function LightingRecipes.apply(name: string, transitionSeconds: number?, reducedEffects: boolean?)
	local recipe = Recipes[name]
	assert(recipe, "Unknown lighting recipe: " .. tostring(name))
	local duration = math.max(0, transitionSeconds or 0)

	for _, tween in runningTweens do
		tween:Cancel()
	end
	table.clear(runningTweens)

	applyProps(Lighting, recipe.lighting, duration, runningTweens)

	local atmosphere = ensureOwned(Lighting, "Atmosphere", "Atmosphere")
	applyProps(atmosphere, recipe.atmosphere, duration, runningTweens)

	local bloomProps = table.clone(recipe.bloom)
	if reducedEffects then
		bloomProps.Intensity = math.min(bloomProps.Intensity or 0.4, 0.32)
		bloomProps.Size = math.min(bloomProps.Size or 20, 18)
	end
	local bloom = ensureOwned(Lighting, "BloomEffect", "Bloom")
	applyProps(bloom, bloomProps, duration, runningTweens)

	local grade = ensureOwned(Lighting, "ColorCorrectionEffect", "WorldGrade")
	applyProps(grade, recipe.grade, duration, runningTweens)

	local sunRaysProps = table.clone(recipe.sunRays)
	if reducedEffects then
		sunRaysProps.Enabled = false
		sunRaysProps.Intensity = 0
	end
	local sunRays = ensureOwned(Lighting, "SunRaysEffect", "SunRays")
	applyProps(sunRays, sunRaysProps, duration, runningTweens)

	-- Keep DepthOfField disabled during normal gameplay so foreground characters and distant landmarks stay crisp.
	local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if dof then
		dof.Enabled = false
	end

	if recipe.sky then
		local sky = ensureOwned(Lighting, "Sky", "Sky")
		applyProps(sky, recipe.sky, 0, nil)
	end

	local terrain = Workspace.Terrain
	if terrain then
		local clouds = ensureOwned(terrain, "Clouds", "Clouds")
		applyProps(clouds, recipe.clouds, duration, runningTweens)
		applyProps(terrain, recipe.water, duration, runningTweens)
	end

	if recipe.wind then
		Workspace.GlobalWind = recipe.wind
	end
end

function LightingRecipes.snapshot(): LightingSnapshot
	local lightingProps: { [string]: any } = {}
	for _, prop in SNAPSHOT_LIGHTING_PROPS do
		lightingProps[prop] = (Lighting :: any)[prop]
	end
	local terrain = Workspace.Terrain
	local terrainWater = {
		WaterColor = terrain.WaterColor,
		WaterReflectance = terrain.WaterReflectance,
		WaterTransparency = terrain.WaterTransparency,
		WaterWaveSize = terrain.WaterWaveSize,
		WaterWaveSpeed = terrain.WaterWaveSpeed,
	}
	local lightingChildren: { Instance } = {}
	for _, child in Lighting:GetChildren() do
		if child.Archivable then
			table.insert(lightingChildren, child:Clone())
		end
	end
	local existingClouds = terrain:FindFirstChildOfClass("Clouds")
	local cloudsClone = if existingClouds and existingClouds.Archivable then existingClouds:Clone() else nil
	return {
		lightingProps = lightingProps,
		terrainWater = terrainWater,
		globalWind = Workspace.GlobalWind,
		lightingChildren = lightingChildren,
		cloudsClone = cloudsClone,
	}
end

function LightingRecipes.restore(snap: LightingSnapshot)
	for _, tween in runningTweens do
		tween:Cancel()
	end
	table.clear(runningTweens)

	for prop, value in snap.lightingProps do
		(Lighting :: any)[prop] = value
	end
	for _, child in Lighting:GetChildren() do
		if child.Archivable then
			child:Destroy()
		end
	end
	for _, clone in snap.lightingChildren do
		clone:Clone().Parent = Lighting
	end

	local terrain = Workspace.Terrain
	for prop, value in snap.terrainWater do
		(terrain :: any)[prop] = value
	end
	for _, child in terrain:GetChildren() do
		if child:IsA("Clouds") then
			child:Destroy()
		end
	end
	if snap.cloudsClone then
		snap.cloudsClone:Clone().Parent = terrain
	end
	Workspace.GlobalWind = snap.globalWind
end

return LightingRecipes
