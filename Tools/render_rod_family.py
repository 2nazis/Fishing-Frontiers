"""Render each tier from the master presentation camera for quick visual review."""
import bpy
from pathlib import Path

out = Path(bpy.data.filepath).parent / "Previews"
out.mkdir(exist_ok=True)
scene = bpy.context.scene
scene.render.resolution_x = 680
scene.render.resolution_y = 680
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
for name in ("Wooden Rod", "Reef Rod", "Tideglass Rod", "Astral Rod", "Galaxy Rod", "Void Rod"):
    for coll_name in ("Wooden Rod", "Reef Rod", "Tideglass Rod", "Astral Rod", "Galaxy Rod", "Void Rod"):
        for obj in bpy.data.collections[coll_name].all_objects:
            if obj:
                obj.hide_render = coll_name != name
    scene.render.filepath = str(out / (name.replace(" ", "-") + ".png"))
    bpy.ops.render.render(write_still=True)
    print("ROD_PREVIEW", scene.render.filepath)
