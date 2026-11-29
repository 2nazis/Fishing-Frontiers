import bpy
from pathlib import Path

folder = Path(bpy.data.filepath).parent / "Exports"
for path in sorted(folder.glob("*.glb")):
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    bpy.ops.import_scene.gltf(filepath=str(path))
    mesh = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    print("ROD_ROUNDTRIP", path.name, len(mesh),
          sum(len(o.data.loop_triangles) for o in mesh))
