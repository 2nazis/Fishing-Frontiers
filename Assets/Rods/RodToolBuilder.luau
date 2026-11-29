-- Builds a welded, massless, non-colliding Roblox Tool from a Rod Gallery display Model.
local RodToolBuilder = {}

local function isAnimatedPart(part: BasePart): boolean
	local lname = (part.Name .. " " .. (part.Parent and part.Parent.Name or "")):lower()
	return lname:find("orbit") ~= nil
		or lname:find("portal ring") ~= nil
		or lname:find("large celestial halo") ~= nil
		or lname:find("void rift ring") ~= nil
		or lname:find("void glow ring") ~= nil
		or lname:find("void tip halo") ~= nil
		or lname:find("void eye ring") ~= nil
		or lname:find("void shard") ~= nil
end

local function findGripCFrame(model: Model): CFrame
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and (d.Name:lower():find("grip | walnut") or (d.Parent and d.Parent.Name:lower():find("grip | walnut"))) then
			return d.CFrame
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and (d.Name:lower():find("grip") or (d.Parent and d.Parent.Name:lower():find("grip"))) then
			return d.CFrame
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Name:lower():find("blank") then
			return d.CFrame * CFrame.new(0, 0, d.Size.Z * 0.42)
		end
	end
	return model:GetPivot()
end

function RodToolBuilder.buildFromModel(sourceModel: Model): Tool
	local rodId = sourceModel:GetAttribute("RodId")
	assert(typeof(rodId) == "string" and rodId ~= "", "Source rod missing RodId: " .. sourceModel:GetFullName())

	local tool = Instance.new("Tool")
	tool.Name = sourceModel.Name
	tool.ToolTip = sourceModel.Name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.ManualActivationOnly = false
	-- Pitch the -Z rod tip upward ~24 deg in front of the right hand
	tool.Grip = CFrame.Angles(math.rad(-24), 0, 0)
	tool:SetAttribute("RodId", rodId)

	local gripCF = findGripCFrame(sourceModel)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.24, 0.24, 0.85)
	handle.CFrame = gripCF
	handle.Transparency = 1
	handle.Anchored = false
	handle.CanCollide = false
	handle.CanQuery = false
	handle.CanTouch = false
	handle.Massless = true
	handle.Parent = tool

	local clone = sourceModel:Clone()
	clone:SetAttribute("RodId", nil)
	for _, d in clone:GetDescendants() do
		if d:IsA("PackageLink")
			or (d:IsA("Attachment") and d.Name:match("^RodAura"))
			or (d:IsA("Trail") and d.Name == "RodTipTrail")
			or (d:IsA("Highlight") and d.Name == "RodRimHighlight")
			or (d:IsA("BillboardGui") and d.Name == "RodLabel")
		then
			d:Destroy()
		end
	end

	-- Remove scripts or non-visual objects if any, keep meshes/models intact
	clone.Parent = tool

	for _, d in clone:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			if isAnimatedPart(d) then
				local weld = Instance.new("Weld")
				weld.Name = "RodAnimWeld"
				weld.Part0 = handle
				weld.Part1 = d
				weld.C0 = gripCF:ToObjectSpace(d.CFrame)
				weld.C1 = CFrame.identity
				weld.Parent = d
			else
				local wc = Instance.new("WeldConstraint")
				wc.Part0 = handle
				wc.Part1 = d
				wc.Parent = d
			end
		end
	end

	return tool
end

return RodToolBuilder
