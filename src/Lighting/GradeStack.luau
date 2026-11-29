--!strict
-- GradeStack: priority-owned camera ColorCorrectionEffect so catch reveals, menus, and status effects
-- never fight the world WorldGrade in Lighting.

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

export type Grade = {
	tint: Color3?,
	saturation: number?,
	contrast: number?,
	brightness: number?,
}

type Request = {
	id: string,
	priority: number,
	grade: Grade,
}

local GradeStack = {}
local requests: { [string]: Request } = {}
local effect: ColorCorrectionEffect? = nil
local activeTween: Tween? = nil

local NEUTRAL: Grade = {
	tint = Color3.new(1, 1, 1),
	saturation = 0,
	contrast = 0,
	brightness = 0,
}

local function getEffect(): ColorCorrectionEffect?
	local cam = Workspace.CurrentCamera
	if not cam then
		return nil
	end
	if effect and effect.Parent == cam then
		return effect
	end
	local existing = cam:FindFirstChild("GradeStack")
	if existing and existing:IsA("ColorCorrectionEffect") then
		effect = existing
		return existing
	end
	local created = Instance.new("ColorCorrectionEffect")
	created.Name = "GradeStack"
	created.Parent = cam
	effect = created
	return created
end

local function applyTop(fadeSeconds: number)
	local best: Request? = nil
	for _, req in requests do
		if best == nil or req.priority > best.priority then
			best = req
		end
	end

	local target = getEffect()
	if not target then
		return
	end

	local grade = if best then best.grade else NEUTRAL
	if activeTween then
		activeTween:Cancel()
		activeTween = nil
	end

	local goal = {
		TintColor = grade.tint or Color3.new(1, 1, 1),
		Saturation = grade.saturation or 0,
		Contrast = grade.contrast or 0,
		Brightness = grade.brightness or 0,
	}

	if fadeSeconds <= 0 then
		for key, value in goal do
			(target :: any)[key] = value
		end
		return
	end

	local tween = TweenService:Create(target, TweenInfo.new(fadeSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	activeTween = tween
	tween:Play()
end

function GradeStack.push(id: string, priority: number, grade: Grade, fadeSeconds: number?)
	requests[id] = {
		id = id,
		priority = priority,
		grade = grade,
	}
	applyTop(fadeSeconds or 0.25)
end

function GradeStack.pop(id: string, fadeSeconds: number?)
	requests[id] = nil
	applyTop(fadeSeconds or 0.35)
end

function GradeStack.clear(fadeSeconds: number?)
	table.clear(requests)
	applyTop(fadeSeconds or 0.2)
end

return GradeStack
