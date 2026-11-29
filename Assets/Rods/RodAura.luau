-- Fishing Frontiers rod family on-rod material effects, conduits, trails, and layered VFX.
-- Call RodAura.apply(model, rodId, reducedEffects) after meshes are placed or welded to a Tool.
-- Call RodAura.step(model, t) from a client RenderStepped loop to animate rings, orbits, and pulses.
local RodAura = {}

local TEX_SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local TEX_SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local TEX_FIRE = "rbxasset://textures/particles/fire_main.dds"
local TEX_RING = "rbxassetid://1266170131"

local presets = {
	ff_rod_wooden = {
		color = Color3.fromRGB(220, 178, 108),
		accent = Color3.fromRGB(255, 224, 160),
		dark = Color3.fromRGB(48, 30, 16),
		light = 0,
		range = 0,
		trailLifetime = 0.18,
		trailWidth = 0.04,
		orbits = 0,
	},
	ff_rod_reef = {
		color = Color3.fromRGB(46, 224, 184),
		accent = Color3.fromRGB(145, 255, 228),
		dark = Color3.fromRGB(12, 68, 76),
		light = 0.55,
		range = 5.5,
		trailLifetime = 0.24,
		trailWidth = 0.08,
		orbits = 0,
	},
	ff_rod_tideglass = {
		color = Color3.fromRGB(58, 185, 255),
		accent = Color3.fromRGB(178, 240, 255),
		dark = Color3.fromRGB(16, 54, 108),
		light = 0.85,
		range = 6.5,
		trailLifetime = 0.28,
		trailWidth = 0.11,
		orbits = 1,
	},
	ff_rod_astral = {
		color = Color3.fromRGB(168, 98, 255),
		accent = Color3.fromRGB(255, 226, 148),
		dark = Color3.fromRGB(28, 16, 68),
		rimColor = Color3.fromRGB(210, 168, 255),
		light = 1.15,
		range = 7.5,
		trailLifetime = 0.32,
		trailWidth = 0.14,
		orbits = 2,
	},
	ff_rod_galaxy = {
		color = Color3.fromRGB(152, 82, 255),
		accent = Color3.fromRGB(76, 222, 255),
		secondary = Color3.fromRGB(255, 76, 210),
		dark = Color3.fromRGB(12, 6, 34),
		rimColor = Color3.fromRGB(184, 128, 255),
		light = 1.45,
		range = 9,
		trailLifetime = 0.38,
		trailWidth = 0.18,
		orbits = 2,
	},
	ff_rod_void = {
		color = Color3.fromRGB(168, 42, 255),
		accent = Color3.fromRGB(255, 56, 214),
		secondary = Color3.fromRGB(232, 198, 255),
		dark = Color3.fromRGB(9, 2, 18),
		rimColor = Color3.fromRGB(214, 72, 255),
		light = 1.75,
		range = 10.5,
		trailLifetime = 0.42,
		trailWidth = 0.22,
		orbits = 3,
	},
}
RodAura.presets = presets

local animState: { [Instance]: {
	rings: { { part: BasePart, weld: Weld?, base: CFrame, speed: number, tilt: number } },
	shards: { { part: BasePart, weld: Weld?, base: CFrame, phase: number, amp: number } },
	orbits: { { att: Attachment, radius: number, speed: number, zMin: number, zMax: number, phase: number } },
	lights: { { light: PointLight, base: number, phase: number, speed: number } },
	pulses: { { part: BasePart, baseColor: Color3, accentColor: Color3, phase: number } },
} } = setmetatable({}, { __mode = "k" }) :: any

local function easeOutSize(fromSize: number, toSize: number, keys: number?): NumberSequence
	local n = math.clamp(keys or 10, 2, 20)
	local pts = table.create(n)
	for i = 0, n - 1 do
		local t = i / (n - 1)
		local e = 1 - (1 - t) ^ 3
		pts[i + 1] = NumberSequenceKeypoint.new(t, fromSize + (toSize - fromSize) * e)
	end
	return NumberSequence.new(pts)
end

local function twinkleSize(peak: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.22, peak),
		NumberSequenceKeypoint.new(0.45, peak * 0.35),
		NumberSequenceKeypoint.new(0.7, peak * 0.85),
		NumberSequenceKeypoint.new(1, 0),
	})
end

local function findShaft(model: Instance): BasePart?
	for _, item in model:GetDescendants() do
		if item:IsA("MeshPart") and item.Name:lower():find("blank") then
			return item
		end
	end
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") and item.Name ~= "Handle" then
			return item
		end
	end
	return nil
end

local function makeAttachment(parent: BasePart, name: string, pos: Vector3): Attachment
	local att = Instance.new("Attachment")
	att.Name = name
	att.Position = pos
	att.Parent = parent
	return att
end

local function makeEmitter(parent: Instance, cfg: {
	name: string,
	tex: string,
	color: ColorSequence,
	size: NumberSequence,
	trans: NumberSequence,
	rate: number,
	life: NumberRange,
	speed: NumberRange,
	spread: Vector2?,
	acc: Vector3?,
	drag: number?,
	le: number?,
	br: number?,
	rot: NumberRange?,
	rotSpeed: NumberRange?,
	orient: Enum.ParticleOrientation?,
	squash: NumberSequence?,
	locked: boolean?,
	zOffset: number?,
	shape: Enum.ParticleEmitterShape?,
	shapeInOut: Enum.ParticleEmitterShapeInOut?,
	shapeStyle: Enum.ParticleEmitterShapeStyle?,
	dir: Enum.NormalId?,
}): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = cfg.name
	e.Texture = cfg.tex
	e.Color = cfg.color
	e.Size = cfg.size
	e.Transparency = cfg.trans
	e.Rate = cfg.rate
	e.Lifetime = cfg.life
	e.Speed = cfg.speed
	e.SpreadAngle = cfg.spread or Vector2.new(180, 180)
	e.Acceleration = cfg.acc or Vector3.zero
	e.Drag = cfg.drag or 0
	e.LightInfluence = 0
	e.LightEmission = cfg.le ~= nil and cfg.le or 0.8
	e.Brightness = cfg.br or 1.4
	if cfg.rot then e.Rotation = cfg.rot else e.Rotation = NumberRange.new(-180, 180) end
	if cfg.rotSpeed then e.RotSpeed = cfg.rotSpeed end
	if cfg.orient then e.Orientation = cfg.orient end
	if cfg.squash then e.Squash = cfg.squash end
	e.LockedToPart = cfg.locked == true
	e.ZOffset = cfg.zOffset or 0
	if cfg.shape then e.Shape = cfg.shape end
	if cfg.shapeInOut then e.ShapeInOut = cfg.shapeInOut end
	if cfg.shapeStyle then e.ShapeStyle = cfg.shapeStyle end
	if cfg.dir then e.EmissionDirection = cfg.dir end
	e.Parent = parent
	return e
end

local function makeBeam(parent: Instance, name: string, a0: Attachment, a1: Attachment, cfg: {
	color: ColorSequence,
	trans: NumberSequence,
	w0: number,
	w1: number,
	c0: number?,
	c1: number?,
	tex: string?,
	texSpeed: number?,
	texLen: number?,
	le: number?,
	segs: number?,
}): Beam
	local b = Instance.new("Beam")
	b.Name = name
	b.Attachment0 = a0
	b.Attachment1 = a1
	b.Color = cfg.color
	b.Transparency = cfg.trans
	b.Width0 = cfg.w0
	b.Width1 = cfg.w1
	b.CurveSize0 = cfg.c0 or 0
	b.CurveSize1 = cfg.c1 or 0
	b.Segments = cfg.segs or 20
	b.FaceCamera = true
	b.LightInfluence = 0
	b.LightEmission = cfg.le ~= nil and cfg.le or 1
	if cfg.tex and cfg.tex ~= "" then
		b.Texture = cfg.tex
		b.TextureSpeed = cfg.texSpeed or 1
		b.TextureLength = cfg.texLen or 1.5
		b.TextureMode = Enum.TextureMode.Wrap
	end
	b.Parent = parent
	return b
end

local function applyOnRodMaterials(model: Model, rodId: string, preset: any, state: any)
	if rodId == "ff_rod_wooden" then
		return
	end
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") then
			local lname = (d.Name .. " " .. (d.Parent and d.Parent.Name or "")):lower()
			local isGlass = lname:find("cut glass") or lname:find("glass lance") or lname:find("reel glass")
			local isVoidCore = lname:find("void singularity") or lname:find("void eye core")
			local isNeon = lname:find("inlay")
				or lname:find("reef jewel")
				or lname:find("coral fork")
				or lname:find("reef leaf")
				or lname:find("tip crystal")
				or lname:find("crescent point")
				or lname:find("large celestial halo")
				or lname:find("reel star badge")
				or lname:find("nebula helix")
				or lname:find("star ")
				or lname:find("galaxy star lance")
				or lname:find("planet reel core")
				or lname:find("void glow ring")
				or lname:find("void shard")
				or lname:find("void horn tip")
				or lname:find("void tip halo")
				or lname:find("void eye ring")
				or lname:find("void spine 0")
				or lname:find("void spine 2")
				or lname:find("void spine 4")
			local isRing = lname:find("orbit")
				or lname:find("portal ring")
				or lname:find("large celestial halo")
				or lname:find("void rift ring")
				or lname:find("void glow ring")
				or lname:find("void tip halo")
				or lname:find("void eye ring")
			local isShard = lname:find("void shard")

			if isVoidCore then
				d.Material = Enum.Material.ForceField
				d.Color = preset.accent
				d.CastShadow = false
				table.insert(state.pulses, { part = d, baseColor = preset.color, accentColor = preset.accent, phase = #state.pulses * 1.1 })
			elseif isGlass then
				d.Material = Enum.Material.Glass
				d.Reflectance = 0.28
				d.CastShadow = false
			elseif isNeon then
				d.Material = Enum.Material.Neon
				d.CastShadow = false
				if lname:find("void horn tip") or lname:find("void tip halo") or lname:find("void eye ring") or lname:find("void shard") then
					d.Color = preset.accent
				end
				table.insert(state.pulses, { part = d, baseColor = d.Color, accentColor = preset.accent, phase = #state.pulses * 0.45 })
			end

			local animWeld = d:FindFirstChild("RodAnimWeld")
			local weldObj = (animWeld and animWeld:IsA("Weld")) and animWeld or nil
			if isRing and (d.Anchored or weldObj) then
				local dir = (#state.rings % 2 == 0) and 1 or -1
				table.insert(state.rings, {
					part = d,
					weld = weldObj,
					base = weldObj and weldObj.C0 or d.CFrame,
					speed = dir * (rodId == "ff_rod_void" and 1.8 or (rodId == "ff_rod_galaxy" and 1.3 or 0.85)),
					tilt = (rodId == "ff_rod_void") and 0.14 or 0.06,
				})
			elseif isShard and (d.Anchored or weldObj) then
				table.insert(state.shards, {
					part = d,
					weld = weldObj,
					base = weldObj and weldObj.C0 or d.CFrame,
					phase = #state.shards * 1.57,
					amp = 0.045,
				})
			end
		end
	end
end

function RodAura.cleanup(model: Model)
	for _, item in model:GetDescendants() do
		if item:IsA("Attachment") and item.Name:match("^RodAura") then
			item:Destroy()
		elseif item:IsA("Trail") and item.Name == "RodTipTrail" then
			item:Destroy()
		elseif item:IsA("Highlight") and item.Name == "RodRimHighlight" then
			item:Destroy()
		end
	end
	animState[model] = nil
end

function RodAura.apply(model: Model, rodId: string, reducedEffects: boolean?)
	local preset = presets[rodId]
	assert(preset, "Unknown rod ID: " .. tostring(rodId))
	RodAura.cleanup(model)

	local shaft = findShaft(model)
	if not shaft then
		return nil
	end

	local state = {
		rings = {},
		shards = {},
		orbits = {},
		lights = {},
		pulses = {},
	}
	animState[model] = state

	-- 1. On-rod physical materials & animated part registry
	applyOnRodMaterials(model, rodId, preset, state)

	-- Optional subtle rim highlight on Astral, Galaxy, Void
	if not reducedEffects and preset.rimColor then
		local hl = Instance.new("Highlight")
		hl.Name = "RodRimHighlight"
		hl.Adornee = model
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.FillTransparency = 1
		hl.OutlineTransparency = rodId == "ff_rod_void" and 0.55 or 0.72
		hl.OutlineColor = preset.rimColor
		hl.Parent = model
	end

	-- 2. Canonical shaft / tip / reel attachment points (shaft -Z is tip, +Z is grip)
	local halfLen = shaft.Size.Z * 0.5
	local gripAtt = makeAttachment(shaft, "RodAuraGrip", Vector3.new(0, 0, halfLen * 0.55))
	local coreAtt = makeAttachment(shaft, "RodAuraCore", Vector3.new(0, 0, -halfLen * 0.08))
	local midUpperAtt = makeAttachment(shaft, "RodAuraUpper", Vector3.new(0, 0, -halfLen * 0.52))
	local tipAtt = makeAttachment(shaft, "RodAuraTip", Vector3.new(0, 0.01, -halfLen - 0.06))
	local tipOffsetAtt = makeAttachment(shaft, "RodAuraTipTrail", Vector3.new(0, 0.09, -halfLen - 0.06))
	local reelAtt = makeAttachment(shaft, "RodAuraReel", Vector3.new(-0.34, -0.32, halfLen * 0.48))

	if rodId == "ff_rod_wooden" then
		-- Wooden starter stays clean and grounded
		return coreAtt
	end

	-- Reduced-effects mode: keep on-rod materials + one clean low-rate sparkle emitter
	if reducedEffects then
		makeEmitter(coreAtt, {
			name = "ReducedShimmer",
			tex = TEX_SPARK,
			color = ColorSequence.new(preset.color, preset.accent),
			size = twinkleSize(0.14),
			trans = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			}),
			rate = 2.5,
			life = NumberRange.new(0.6, 1.0),
			speed = NumberRange.new(0.1, 0.3),
			le = 0.85,
			br = 1.6,
			locked = true,
		})
		return coreAtt
	end

	-- 3. On-rod tip Trail (glowing swing/cast ribbon)
	local trail = Instance.new("Trail")
	trail.Name = "RodTipTrail"
	trail.Attachment0 = tipAtt
	trail.Attachment1 = tipOffsetAtt
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, preset.accent),
		ColorSequenceKeypoint.new(0.5, preset.color),
		ColorSequenceKeypoint.new(1, preset.secondary or preset.dark),
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.6, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	trail.Lifetime = preset.trailLifetime
	trail.MinLength = 0.04
	trail.LightInfluence = 0
	trail.LightEmission = 1
	trail.Parent = shaft

	-- 4. On-rod Energy Conduits (Beams hugging the blank from grip to tip)
	if rodId == "ff_rod_tideglass" then
		makeBeam(coreAtt, "TideglassStream", gripAtt, tipAtt, {
			color = ColorSequence.new(preset.color, preset.accent),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.2, 0.45), NumberSequenceKeypoint.new(0.8, 0.35), NumberSequenceKeypoint.new(1, 0.9) }),
			w0 = 0.07,
			w1 = 0.03,
			c0 = 0.12,
			c1 = -0.08,
			tex = TEX_FIRE,
			texSpeed = 0.65,
			texLen = 1.8,
			le = 0.95,
		})
	elseif rodId == "ff_rod_astral" then
		makeBeam(coreAtt, "AstralStreamA", gripAtt, tipAtt, {
			color = ColorSequence.new(preset.color, preset.accent),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85), NumberSequenceKeypoint.new(0.25, 0.32), NumberSequenceKeypoint.new(0.75, 0.25), NumberSequenceKeypoint.new(1, 0.85) }),
			w0 = 0.11,
			w1 = 0.05,
			c0 = 0.18,
			c1 = -0.14,
			tex = TEX_FIRE,
			texSpeed = 0.85,
			texLen = 1.4,
			le = 1,
		})
		makeBeam(coreAtt, "AstralSpine", gripAtt, tipAtt, {
			color = ColorSequence.new(preset.accent, preset.color),
			trans = NumberSequence.new(0.55),
			w0 = 0.025,
			w1 = 0.015,
			c0 = -0.1,
			c1 = 0.1,
			le = 1,
		})
	elseif rodId == "ff_rod_galaxy" then
		makeBeam(coreAtt, "NebulaSpiralA", gripAtt, tipAtt, {
			color = ColorSequence.new(preset.color, preset.accent),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.2, 0.25), NumberSequenceKeypoint.new(0.8, 0.22), NumberSequenceKeypoint.new(1, 0.9) }),
			w0 = 0.16,
			w1 = 0.07,
			c0 = 0.24,
			c1 = -0.22,
			tex = TEX_FIRE,
			texSpeed = 1.1,
			texLen = 1.2,
			le = 1,
		})
		makeBeam(coreAtt, "NebulaSpiralB", tipAtt, gripAtt, {
			color = ColorSequence.new(preset.secondary, preset.color),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.2, 0.3), NumberSequenceKeypoint.new(0.8, 0.3), NumberSequenceKeypoint.new(1, 0.9) }),
			w0 = 0.08,
			w1 = 0.15,
			c0 = -0.24,
			c1 = 0.22,
			tex = TEX_FIRE,
			texSpeed = 1.35,
			texLen = 1.1,
			le = 1,
		})
	elseif rodId == "ff_rod_void" then
		-- Dark shadow tether for contrast + bright rift plasma + razor-sharp energy filament
		makeBeam(coreAtt, "VoidShadowTether", gripAtt, tipAtt, {
			color = ColorSequence.new(preset.dark, Color3.fromRGB(28, 6, 52)),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.95), NumberSequenceKeypoint.new(0.2, 0.25), NumberSequenceKeypoint.new(0.8, 0.22), NumberSequenceKeypoint.new(1, 0.95) }),
			w0 = 0.24,
			w1 = 0.14,
			c0 = 0.26,
			c1 = -0.26,
			tex = TEX_SMOKE,
			texSpeed = 0.9,
			texLen = 1.3,
			le = 0,
		})
		makeBeam(coreAtt, "VoidRiftTether", gripAtt, tipAtt, {
			color = ColorSequence.new(preset.color, preset.accent),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.18, 0.22), NumberSequenceKeypoint.new(0.82, 0.18), NumberSequenceKeypoint.new(1, 0.9) }),
			w0 = 0.15,
			w1 = 0.08,
			c0 = -0.22,
			c1 = 0.24,
			tex = TEX_FIRE,
			texSpeed = 1.65,
			texLen = 1.0,
			le = 1,
		})
		makeBeam(coreAtt, "VoidCoreThread", tipAtt, gripAtt, {
			color = ColorSequence.new(preset.secondary, preset.accent),
			trans = NumberSequence.new(0.35),
			w0 = 0.03,
			w1 = 0.02,
			c0 = 0.14,
			c1 = -0.14,
			le = 1,
		})
	end

	-- 5. Multi-point Lights (shaft core + tip focal point + optional reel)
	local coreLight = Instance.new("PointLight")
	coreLight.Name = "RodCoreLight"
	coreLight.Color = preset.color
	coreLight.Brightness = preset.light * 0.75
	coreLight.Range = preset.range
	coreLight.Shadows = false
	coreLight.Parent = coreAtt
	table.insert(state.lights, { light = coreLight, base = coreLight.Brightness, phase = 0, speed = 2.2 })

	local tipLight = Instance.new("PointLight")
	tipLight.Name = "RodTipLight"
	tipLight.Color = preset.accent
	tipLight.Brightness = preset.light
	tipLight.Range = preset.range * 0.85
	tipLight.Shadows = false
	tipLight.Parent = tipAtt
	table.insert(state.lights, { light = tipLight, base = tipLight.Brightness, phase = 1.4, speed = 3.1 })

	if rodId == "ff_rod_galaxy" or rodId == "ff_rod_void" then
		local reelLight = Instance.new("PointLight")
		reelLight.Name = "RodReelLight"
		reelLight.Color = rodId == "ff_rod_void" and preset.accent or preset.secondary
		reelLight.Brightness = preset.light * 0.65
		reelLight.Range = 5
		reelLight.Shadows = false
		reelLight.Parent = reelAtt
		table.insert(state.lights, { light = reelLight, base = reelLight.Brightness, phase = 2.6, speed = 2.7 })
	end

	-- 6. Tiered Multi-Layer Particle VFX (dark contrast + signature textures + focal tip/reel)
	if rodId == "ff_rod_reef" then
		for _, att in { coreAtt, tipAtt } do
			makeEmitter(att, {
				name = "ReefMist",
				tex = TEX_SMOKE,
				color = ColorSequence.new(preset.color, preset.dark),
				size = easeOutSize(0.08, 0.26),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.78), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 4 or 3,
				life = NumberRange.new(0.9, 1.4),
				speed = NumberRange.new(0.15, 0.35),
				acc = Vector3.new(0, 0.7, 0),
				drag = 1.5,
				le = 0.25,
				br = 1.1,
			})
			makeEmitter(att, {
				name = "ReefSparkles",
				tex = TEX_SPARK,
				color = ColorSequence.new(preset.accent, preset.color),
				size = twinkleSize(0.16),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 9 or 6,
				life = NumberRange.new(0.6, 1.1),
				speed = NumberRange.new(0.15, 0.45),
				acc = Vector3.new(0, 0.5, 0),
				le = 1,
				br = 2.0,
				locked = true,
			})
		end

	elseif rodId == "ff_rod_tideglass" then
		for _, att in { coreAtt, midUpperAtt, tipAtt } do
			makeEmitter(att, {
				name = "TideMist",
				tex = TEX_SMOKE,
				color = ColorSequence.new(preset.color, preset.dark),
				size = easeOutSize(0.1, 0.32),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.74), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 5 or 3,
				life = NumberRange.new(0.8, 1.3),
				speed = NumberRange.new(0.15, 0.4),
				acc = Vector3.new(0, 0.45, 0),
				drag = 1.5,
				le = 0.2,
				br = 1.2,
			})
			makeEmitter(att, {
				name = "PrismGlints",
				tex = TEX_SPARK,
				color = ColorSequence.new(Color3.new(1, 1, 1), preset.color),
				size = twinkleSize(0.2),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 10 or 6,
				life = NumberRange.new(0.5, 0.9),
				speed = NumberRange.new(0.1, 0.35),
				le = 1,
				br = 2.6,
				locked = true,
			})
		end
		makeEmitter(tipAtt, {
			name = "LanceStreaks",
			tex = TEX_SPARK,
			color = ColorSequence.new(preset.accent, preset.color),
			size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(1, 0) }),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
			rate = 10,
			life = NumberRange.new(0.22, 0.4),
			speed = NumberRange.new(0.8, 1.5),
			orient = Enum.ParticleOrientation.VelocityParallel,
			squash = NumberSequence.new(0.85),
			drag = 2,
			le = 1,
			br = 2.8,
		})

	elseif rodId == "ff_rod_astral" then
		for _, att in { coreAtt, midUpperAtt, tipAtt } do
			makeEmitter(att, {
				name = "AstralShadowMist",
				tex = TEX_SMOKE,
				color = ColorSequence.new(preset.dark, preset.color),
				size = easeOutSize(0.12, 0.38),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.72), NumberSequenceKeypoint.new(1, 1) }),
				rate = 4,
				life = NumberRange.new(1.0, 1.5),
				speed = NumberRange.new(0.1, 0.3),
				drag = 1.5,
				le = 0.1,
				br = 1.0,
			})
			makeEmitter(att, {
				name = "CelestialStars",
				tex = TEX_SPARK,
				color = ColorSequence.new(preset.accent, preset.color),
				size = twinkleSize(0.24),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 14 or 8,
				life = NumberRange.new(0.6, 1.15),
				speed = NumberRange.new(0.12, 0.45),
				rotSpeed = NumberRange.new(-60, 60),
				le = 1,
				br = 3.0,
				locked = att ~= tipAtt,
			})
		end
		makeEmitter(tipAtt, {
			name = "CrescentFlare",
			tex = TEX_FIRE,
			color = ColorSequence.new(preset.color, preset.accent),
			size = easeOutSize(0.08, 0.32),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.48), NumberSequenceKeypoint.new(1, 1) }),
			rate = 7,
			life = NumberRange.new(0.45, 0.8),
			speed = NumberRange.new(0.05, 0.2),
			rotSpeed = NumberRange.new(-90, 90),
			le = 1,
			br = 1.6,
			locked = true,
		})

	elseif rodId == "ff_rod_galaxy" then
		for _, att in { gripAtt, coreAtt, midUpperAtt, tipAtt, reelAtt } do
			-- Dark nebula contrast layer
			makeEmitter(att, {
				name = "NebulaDarkCloud",
				tex = TEX_SMOKE,
				color = ColorSequence.new(preset.dark, Color3.fromRGB(40, 14, 78)),
				size = easeOutSize(0.14, 0.46),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.58), NumberSequenceKeypoint.new(0.8, 0.78), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 6 or 4,
				life = NumberRange.new(1.0, 1.6),
				speed = NumberRange.new(0.08, 0.28),
				drag = 1.8,
				le = 0,
				br = 1.0,
				zOffset = -0.1,
			})
			-- Bright cosmic plasma wisps
			makeEmitter(att, {
				name = "NebulaWisps",
				tex = TEX_FIRE,
				color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, preset.accent),
					ColorSequenceKeypoint.new(0.5, preset.color),
					ColorSequenceKeypoint.new(1, preset.secondary),
				}),
				size = easeOutSize(0.08, 0.34),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.22, 0.48), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 9 or 5,
				life = NumberRange.new(0.55, 0.95),
				speed = NumberRange.new(0.1, 0.35),
				rotSpeed = NumberRange.new(-120, 120),
				le = 0.9,
				br = 1.65,
			})
			-- Crisp cosmic starfield
			makeEmitter(att, {
				name = "GalaxyStars",
				tex = TEX_SPARK,
				color = ColorSequence.new(Color3.new(1, 1, 1), preset.accent),
				size = twinkleSize(0.25),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 14 or 8,
				life = NumberRange.new(0.55, 1.1),
				speed = NumberRange.new(0.12, 0.45),
				le = 1,
				br = 3.2,
				zOffset = 0.1,
			})
		end
		makeEmitter(tipAtt, {
			name = "StarLanceComets",
			tex = TEX_SPARK,
			color = ColorSequence.new(preset.secondary, preset.accent),
			size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 0) }),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			rate = 12,
			life = NumberRange.new(0.24, 0.45),
			speed = NumberRange.new(0.9, 1.7),
			orient = Enum.ParticleOrientation.VelocityParallel,
			squash = NumberSequence.new(0.9),
			drag = 2.2,
			le = 1,
			br = 3.4,
		})

	elseif rodId == "ff_rod_void" then
		-- 1. Heavy Abyssal Void Shadow Mist along the shaft, tip, and void-eye reel
		for _, att in { gripAtt, coreAtt, midUpperAtt, tipAtt, reelAtt } do
			makeEmitter(att, {
				name = "VoidAbyssSmoke",
				tex = TEX_SMOKE,
				color = ColorSequence.new(Color3.fromRGB(6, 2, 14), Color3.fromRGB(36, 8, 68)),
				size = easeOutSize(0.16, 0.56),
				trans = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.22, 0.35),
					NumberSequenceKeypoint.new(0.75, 0.62),
					NumberSequenceKeypoint.new(1, 1),
				}),
				rate = att == tipAtt and 10 or 6,
				life = NumberRange.new(0.9, 1.5),
				speed = NumberRange.new(0.08, 0.32),
				acc = Vector3.new(0, 0.25, 0),
				drag = 1.6,
				le = 0,
				br = 1.0,
				zOffset = -0.15,
			})
			-- 2. Swirling Rift Plasma
			makeEmitter(att, {
				name = "VoidRiftPlasma",
				tex = TEX_FIRE,
				color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, preset.accent),
					ColorSequenceKeypoint.new(0.55, preset.color),
					ColorSequenceKeypoint.new(1, preset.dark),
				}),
				size = easeOutSize(0.09, 0.38),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.42), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 11 or 6,
				life = NumberRange.new(0.5, 0.9),
				speed = NumberRange.new(0.1, 0.4),
				rotSpeed = NumberRange.new(-150, 150),
				le = 0.95,
				br = 1.8,
			})
			-- 3. Crackling Void Lightning Streaks (short, intense, high-contrast)
			makeEmitter(att, {
				name = "VoidBolts",
				tex = TEX_SPARK,
				color = ColorSequence.new(preset.secondary, preset.accent),
				size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(0.4, 0.22), NumberSequenceKeypoint.new(1, 0) }),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.15), NumberSequenceKeypoint.new(1, 1) }),
				rate = att == tipAtt and 16 or 9,
				life = NumberRange.new(0.12, 0.24),
				speed = NumberRange.new(0.8, 1.8),
				orient = Enum.ParticleOrientation.VelocityParallel,
				squash = NumberSequence.new(1.35),
				le = 1,
				br = 3.8,
				zOffset = 0.15,
			})
		end

		-- 4. Inward-pulling Singularity Gravity Streaks at the tip & Void Eye reel
		for _, focal in { tipAtt, reelAtt } do
			makeEmitter(focal, {
				name = "VoidSingularityPull",
				tex = TEX_SPARK,
				color = ColorSequence.new(preset.accent, preset.secondary),
				size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(0.7, 0.1), NumberSequenceKeypoint.new(1, 0) }),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.05), NumberSequenceKeypoint.new(1, 0.95) }),
				rate = 18,
				life = NumberRange.new(0.35, 0.55),
				speed = NumberRange.new(1.1, 1.8),
				orient = Enum.ParticleOrientation.VelocityParallel,
				squash = NumberSequence.new(0.95),
				shape = Enum.ParticleEmitterShape.Sphere,
				shapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
				shapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				le = 1,
				br = 3.4,
				locked = true,
			})
			-- 5. Subtle single Event-Horizon distortion pulse
			makeEmitter(focal, {
				name = "VoidHorizonPulse",
				tex = TEX_RING,
				color = ColorSequence.new(preset.color, preset.accent),
				size = easeOutSize(0.06, focal == tipAtt and 0.62 or 0.44),
				trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85), NumberSequenceKeypoint.new(0.25, 0.45), NumberSequenceKeypoint.new(1, 1) }),
				rate = 1.6,
				life = NumberRange.new(0.75, 0.95),
				speed = NumberRange.new(0, 0),
				rotSpeed = NumberRange.new(80, 140),
				le = 0.9,
				br = 1.6,
				locked = true,
			})
		end
	end

	-- 7. Orbiting helix comet emitters (animated by RodAura.step)
	for i = 1, preset.orbits do
		local phase = (i - 1) * (math.pi * 2 / preset.orbits)
		local orbAtt = makeAttachment(shaft, "RodAuraOrbit" .. i, Vector3.new(0.22 * math.cos(phase), 0.22 * math.sin(phase), -halfLen * 0.2))
		makeEmitter(orbAtt, {
			name = "OrbitComet",
			tex = TEX_SPARK,
			color = ColorSequence.new(preset.accent, preset.secondary or preset.color),
			size = twinkleSize(rodId == "ff_rod_void" and 0.22 or 0.17),
			trans = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 1) }),
			rate = rodId == "ff_rod_void" and 16 or 11,
			life = NumberRange.new(0.32, 0.55),
			speed = NumberRange.new(0.05, 0.18),
			le = 1,
			br = 3.2,
		})
		table.insert(state.orbits, {
			att = orbAtt,
			radius = rodId == "ff_rod_void" and 0.26 or 0.22,
			speed = (i % 2 == 0 and -1 or 1) * (rodId == "ff_rod_void" and 3.4 or 2.4),
			zMin = -halfLen * 0.92,
			zMax = halfLen * 0.35,
			phase = phase,
		})
	end

	return coreAtt
end

function RodAura.step(model: Instance, t: number)
	local state = animState[model]
	if not state then
		return
	end
	for _, r in state.rings do
		if r.part.Parent then
			local target = r.base * CFrame.Angles(math.sin(t * 1.3 + r.speed) * r.tilt, 0, t * r.speed)
			if r.weld and r.weld.Parent then
				r.weld.C0 = target
			elseif r.part.Anchored then
				r.part.CFrame = target
			end
		end
	end
	for _, s in state.shards do
		if s.part.Parent then
			local target = s.base * CFrame.new(0, math.sin(t * 2.4 + s.phase) * s.amp, math.cos(t * 1.9 + s.phase) * (s.amp * 0.6))
				* CFrame.Angles(0, t * 1.1 + s.phase, 0)
			if s.weld and s.weld.Parent then
				s.weld.C0 = target
			elseif s.part.Anchored then
				s.part.CFrame = target
			end
		end
	end
	for _, o in state.orbits do
		if o.att.Parent then
			local ang = t * o.speed + o.phase
			local zAlpha = 0.5 + 0.5 * math.sin(t * 1.4 + o.phase)
			local zPos = o.zMin + (o.zMax - o.zMin) * zAlpha
			o.att.Position = Vector3.new(math.cos(ang) * o.radius, math.sin(ang) * o.radius, zPos)
		end
	end
	for _, l in state.lights do
		if l.light.Parent then
			l.light.Brightness = l.base * (0.86 + 0.22 * math.sin(t * l.speed + l.phase))
		end
	end
	for _, p in state.pulses do
		if p.part.Parent then
			local alpha = 0.5 + 0.5 * math.sin(t * 2.6 + p.phase)
			p.part.Color = p.baseColor:Lerp(p.accentColor, alpha * 0.38)
		end
	end
end

return RodAura
