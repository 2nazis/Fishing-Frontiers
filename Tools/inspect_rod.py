import bpy
import json

scene = bpy.context.scene
print('ROD_INSPECTION', json.dumps({
    'collections': [(c.name, len(c.objects)) for c in bpy.data.collections],
    'objects': [(o.name, o.type, o.location[:], o.parent.name if o.parent else None) for o in bpy.data.objects if o.type == 'EMPTY'],
    'materials': [m.name for m in bpy.data.materials],
    'units': [scene.unit_settings.system, scene.unit_settings.scale_length],
}))
for o in bpy.data.objects:
    if o.type == 'MESH':
        print('ROD_MESH', o.name, [m.name if m else '' for m in o.data.materials], len(o.data.polygons))
