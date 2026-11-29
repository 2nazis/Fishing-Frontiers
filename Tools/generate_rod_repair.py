"""Generate a Studio command from the actual GLB primitive material assignments."""
import json
import math
from pathlib import Path
import struct

base = Path(__file__).resolve().parents[1] / "Assets" / "Rods"

def srgb(v):
    v = max(0, min(1, v))
    return round(255 * (12.92 * v if v <= .0031308 else 1.055 * v**(1/2.4) - .055))

rows = []
for name in ("Wooden", "Reef", "Tideglass", "Astral", "Galaxy", "Void"):
    with (base / "Exports" / f"{name}-Rod.glb").open("rb") as f:
        f.read(12)
        length, kind = struct.unpack("<II", f.read(8))
        assert kind == 0x4e4f534a
        glb = json.loads(f.read(length))
    entries = []
    for node in glb["nodes"]:
        if "mesh" not in node:
            continue
        cols = []
        for prim in glb["meshes"][node["mesh"]]["primitives"]:
            mat = glb["materials"][prim["material"]]
            pbr = mat["pbrMetallicRoughness"]
            rgb = [srgb(v) for v in pbr["baseColorFactor"][:3]]
            em = mat.get("emissiveFactor", [0, 0, 0])
            em_mag = round(max(em) * 100) if em else 0
            mat_name = mat.get("name", "")
            # mode: 0 = SmoothPlastic, 1 = Metal, 2 = Neon, 3 = Glass, 4 = VoidCore
            mode = 0
            if "Singularity" in mat_name or "Void singularity" in node["name"] or "Void eye core" in node["name"]:
                mode = 4
            elif em_mag >= 40:
                if "Cut glass" in node["name"] or "Glass lance" in node["name"] or "Reel glass" in node["name"]:
                    mode = 3
                else:
                    mode = 2
            elif round(pbr.get("metallicFactor", 0) * 100) > 55:
                mode = 1
            cols.append("{" + ",".join(map(str, rgb + [mode])) + "}")
        entries.append(f'["{node["name"]}"]={{' + ",".join(cols) + "}")
    rows.append(f'["{name} Rod"]={{' + ",".join(entries) + "}")

code = """-- Generated from the canonical GLBs; run in Studio Edit via execute_luau.
local specs = {""" + ",".join(rows) + """}
local gallery = workspace:FindFirstChild("Rod Gallery") or workspace
local result = {}
for modelName, nodes in pairs(specs) do
    local model = gallery:FindFirstChild(modelName) or workspace:FindFirstChild(modelName)
    if model then
        local painted, missing = 0, 0
        for nodeName, colors in pairs(nodes) do
            local node = model:FindFirstChild(nodeName .. "_Node", true)
                or model:FindFirstChild(nodeName, true)
            for i, rgba in ipairs(colors) do
                local partName = nodeName .. (i == 1 and "" or tostring(i))
                local part = node and node:FindFirstChild(partName)
                if not part and node and node:IsA("MeshPart") and #colors == 1 then
                    part = node
                end
                if not part and node then
                    local children = {}
                    for _, child in node:GetChildren() do
                        if child:IsA("MeshPart") then table.insert(children, child) end
                    end
                    table.sort(children, function(a,b) return a.Name < b.Name end)
                    part = children[i]
                end
                if part and part:IsA("MeshPart") then
                    part.Color = Color3.fromRGB(rgba[1], rgba[2], rgba[3])
                    local mode = rgba[4]
                    if mode == 2 then
                        part.Material = Enum.Material.Neon
                        part.CastShadow = false
                    elseif mode == 3 then
                        part.Material = Enum.Material.Glass
                        part.Reflectance = 0.25
                        part.CastShadow = false
                    elseif mode == 4 then
                        part.Material = Enum.Material.ForceField
                        part.CastShadow = false
                    elseif mode == 1 then
                        part.Material = Enum.Material.Metal
                        part.Reflectance = 0.12
                    else
                        part.Material = Enum.Material.SmoothPlastic
                    end
                    part.Anchored = true
                    part.CanCollide = false
                    part.CanQuery = false
                    part.CanTouch = false
                    painted += 1
                else missing += 1 end
            end
        end
        model:SetAttribute("RodId", "ff_rod_" .. modelName:match("^(%w+)"):lower())
        table.insert(result, {name=modelName, painted=painted, missing=missing})
    end
end
game:GetService("ChangeHistoryService"):SetWaypoint("Repair tier rod colours, materials and collision")
return result
"""
path = base / "RepairImportedRods.luau"
path.write_text(code, encoding="utf-8")
print(path, len(code), "bytes")
