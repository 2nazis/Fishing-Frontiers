"""Extend the Wooden Rod master with tier variants and export individual GLBs.

Run with Blender in background, opening the canonical Wooden Rod .blend first.
The script is idempotent: generated collections are rebuilt from the base rod.
"""
import bpy
import json
from pathlib import Path
from mathutils import Vector

ROOT = Path(bpy.data.filepath).parent
OUT = ROOT / "Exports"
OUT.mkdir(exist_ok=True)

TIERS = [
    dict(id="reef", name="Reef Rod", primary=(0.03, .47, .45, 1), dark=(.012, .14, .22, 1),
         metal=(.70, .56, .22, 1), glow=(.09, .82, .66, 1), trim="coral", accent=2),
    dict(id="tideglass", name="Tideglass Rod", primary=(.07, .35, .69, 1), dark=(.025, .075, .25, 1),
         metal=(.38, .65, .82, 1), glow=(.15, .75, 1, 1), trim="crystal", accent=3),
    dict(id="astral", name="Astral Rod", primary=(.23, .10, .52, 1), dark=(.035, .025, .13, 1),
         metal=(.63, .56, .86, 1), glow=(.69, .40, 1, 1), trim="orbit", accent=4),
    dict(id="galaxy", name="Galaxy Rod", primary=(.07, .025, .21, 1), dark=(.009, .009, .045, 1),
         metal=(.84, .65, .98, 1), glow=(.56, .25, 1, 1), trim="stars", accent=6),
    dict(id="void", name="Void Rod", primary=(.035, .012, .085, 1), dark=(.005, .004, .015, 1),
         metal=(.76, .66, 1.0, 1), glow=(.74, .16, 1.0, 1), trim="void", accent=6),
]

base = bpy.data.collections["Wooden Rod"]
for obj in bpy.data.objects:
    obj.select_set(False)
for obj in base.all_objects:
    if obj.type in {'MESH', 'EMPTY'}:
        obj.select_set(True)
bpy.context.view_layer.objects.active = bpy.data.objects["Wooden_Rod"]
bpy.ops.export_scene.gltf(filepath=str(OUT / "Wooden-Rod.glb"),
    export_format='GLB', use_selection=True, export_apply=True, export_yup=True)
print("ROD_EXPORT", "Wooden Rod", str(OUT / "Wooden-Rod.glb"))
for tier in TIERS:
    old = bpy.data.collections.get(tier["name"])
    if old:
        for obj in list(old.objects):
            bpy.data.objects.remove(obj, do_unlink=True)
        bpy.data.collections.remove(old)

def material(name, rgba, metallic=0, roughness=.42, emission=0):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.diffuse_color = rgba
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Emission Color"].default_value = rgba
    bsdf.inputs["Emission Strength"].default_value = emission
    return mat

def added(obj, name, mat, root, collection):
    obj.name = name
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    collection.objects.link(obj)
    obj.parent = root
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    return obj

def torus(name, y, major, minor, mat, root, coll, x=0, z=0):
    bpy.ops.mesh.primitive_torus_add(major_segments=16, minor_segments=6,
        location=(x, y, z), major_radius=major, minor_radius=minor,
        rotation=(1.57079632679, 0, 0))
    return added(bpy.context.object, name, mat, root, coll)

def gem(name, pos, scale, mat, root, coll, subdivisions=1):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=subdivisions, radius=1, location=pos)
    obj = added(bpy.context.object, name, mat, root, coll)
    obj.scale = scale
    return obj

def strut(name, start, end, r0, r1, mat, root, coll, vertices=8):
    a, b = Vector(start), Vector(end)
    mid = (a + b) * .5
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=r0, radius2=r1,
                                   depth=(b-a).length, location=mid)
    obj = added(bpy.context.object, name, mat, root, coll)
    obj.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler()
    return obj

def fin(name, pos, scale, mat, root, coll, angle=0):
    sx, sy, sz = scale
    verts = [(0,-sy,0),(sx,0,0),(0,sy,0),(-sx,0,0),
             (0,0,sz),(0,0,-sz)]
    faces = [(0,1,4),(1,2,4),(2,3,4),(3,0,4),
             (1,0,5),(2,1,5),(3,2,5),(0,3,5)]
    mesh = bpy.data.meshes.new(name + " mesh")
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    coll.objects.link(obj)
    obj.location = pos
    obj.parent = root
    obj.data.materials.append(mat)
    obj.rotation_euler = (0, angle, .25)
    return obj

for tier in TIERS:
    coll = bpy.data.collections.new(tier["name"])
    bpy.context.scene.collection.children.link(coll)
    original = [o for o in base.all_objects if o.type in {'MESH', 'EMPTY'}]
    clone = {}
    for obj in original:
        dup = obj.copy()
        if obj.data:
            dup.data = obj.data.copy()
        dup.name = obj.name.replace("Wooden_Rod", tier["name"].replace(" ", "_"))
        coll.objects.link(dup)
        clone[obj] = dup
    for obj, dup in clone.items():
        if obj.parent in clone:
            dup.parent = clone[obj.parent]
            dup.matrix_parent_inverse = obj.matrix_parent_inverse.copy()
    root = clone[bpy.data.objects["Wooden_Rod"]]
    root["FishingFrontiersRodId"] = "ff_rod_" + tier["id"]
    root["Tier"] = TIERS.index(tier) + 2
    root["GripStuds"] = (0, 0, 0)
    root["LineTipStuds"] = (0, -3.65, -.053)

    palette = {
        "Wood | honey varnish": material(tier["name"]+" | Blank", tier["primary"], .18, .36),
        "Wood | toasted grain": material(tier["name"]+" | Blank shade", tier["dark"], .18, .43),
        "Wood | fresh-cut edge": material(tier["name"]+" | Blank core", tier["primary"], .1, .5),
        "Wood | walnut": material(tier["name"]+" | Grip", tier["dark"], .05, .67),
        "Enamel | lagoon teal": material(tier["name"]+" | Enamel", tier["primary"], .45, .24),
        "Enamel | shaded teal": material(tier["name"]+" | Enamel shade", tier["dark"], .35, .36),
        "Metal | warm brass": material(tier["name"]+" | Metal", tier["metal"], .74, .23),
        "Metal | polished brass edge": material(tier["name"]+" | Edge", tier["metal"], .8, .15),
        "Wrap | natural flax": material(tier["name"]+" | Wrap", tier["dark"], .1, .66),
        "Wrap | seafoam thread": material(tier["name"]+" | Thread", tier["glow"], .15, .32),
        "Spool | wound ivory line": material(tier["name"]+" | Line", tier["glow"], .08, .4),
    }
    for obj in original:
        dup = clone[obj]
        if dup.type == "MESH":
            for i, oldmat in enumerate(obj.data.materials):
                if oldmat and oldmat.name in palette:
                    dup.data.materials[i] = palette[oldmat.name]

    glow = material(tier["name"]+" | Luminous inlay", tier["glow"], .18, .21, .65)
    metal = palette["Metal | polished brass edge"]
    for i in range(tier["accent"]):
        y = -.8 - i * (2.45 / max(tier["accent"]-1, 1))
        torus("Inlay %02d" % (i+1), y, .037 - i*.003, .012, glow, root, coll)
    if tier["trim"] in ("coral", "crystal"):
        for j, y in enumerate((-.82, -1.7, -2.6)):
            gem("Reef jewel %d" % j, (.0, y, .075), (.075, .12, .056), glow, root, coll)
    if tier["trim"] in ("crystal", "orbit", "stars", "void"):
        for j, y in enumerate((-1.05, -2.15, -3.25)):
            gem("Tip crystal %d" % j, (0, y, .085), (.085, .13, .10), glow, root, coll, 1)
    if tier["trim"] in ("orbit", "stars", "void"):
        for j, y in enumerate((-.65, -1.8, -2.9)):
            ring = torus("Orbit %d" % j, y, .105, .009, metal, root, coll)
            ring.rotation_euler.x += .30
            ring.rotation_euler.y += .18
    if tier["trim"] == "stars":
        for j, (y, x, z) in enumerate(((-.92,.09,.04),(-1.35,-.08,.02),(-2.0,.07,-.01),
                                       (-2.45,-.07,.03),(-3.05,.06,-.02))):
            gem("Star %d" % j, (x,y,z), (.028,.035,.028), glow, root, coll)

    # Every upgrade gets a different focal silhouette, not a recoloured blank.
    if tier["id"] == "reef":
        # Organic coral fork, flared shell reel and asymmetric reef fins.
        for side in (-1, 1):
            strut("Coral fork", (0,-2.95,-.02), (side*.42,-3.93,.02),
                  .12,.025, glow, root, coll, 7)
            strut("Coral twig", (side*.27,-3.56,.0), (side*.55,-3.65,.22),
                  .09,.015, palette["Metal | warm brass"], root, coll, 6)
            fin("Shell reel wing", (side*.39,-.52,-.29), (.28,.37,.1),
                palette["Metal | polished brass edge"], root, coll, side*.55)
        for side in (-1,1):
            for y in (-1.15,-2.05):
                fin("Reef leaf", (side*.18,y,.06), (.12,.33,.1),
                    glow, root, coll, side*.38)
    elif tier["id"] == "tideglass":
        # A long stepped prism spine and a pointed crystal lance tip.
        for j, y in enumerate((-.85,-1.5,-2.15,-2.8)):
            gem("Cut glass spine %d" % j, (0,y,.025),
                (.14-j*.015,.31,.15-j*.014), glow, root, coll)
        strut("Glass lance", (0,-3.37,0), (0,-4.13,0),
              .16,0,glow,root,coll,6)
        for side in (-1,1):
            fin("Reel glass fin", (side*.34,-.5,-.28), (.12,.29,.19),
                glow, root, coll, side*.32)
    elif tier["id"] == "astral":
        # Crescent terminal, three large orbital halos and star reel badge.
        for side in (-1,1):
            strut("Crescent arm", (side*.05,-3.25,0), (side*.29,-3.67,.03),
                  .085,.028,metal,root,coll)
            strut("Crescent point", (side*.29,-3.67,.03), (side*.18,-3.94,.06),
                  .06,0,glow,root,coll)
        for j,y in enumerate((-1.1,-2.05,-2.9)):
            torus("Large celestial halo %d" % j, y, .23, .018,
                  glow, root, coll).rotation_euler.y = .4
        gem("Reel star badge", (.33,-.53,-.33), (.18,.18,.055),
            glow,root,coll)
    elif tier["id"] == "galaxy":
        # Twin spiral rails, wide portal rings, planetary reel and star lance.
        for side in (-1,1):
            for j in range(7):
                y0 = -.72-j*.41
                x0 = side*(.10 if j%2==0 else .20)
                x1 = side*(.20 if j%2==0 else .10)
                strut("Nebula helix %d %d" % (side,j), (x0,y0,.03),
                      (x1,y0-.41,.03), .027,.027,glow,root,coll,6)
        for j,y in enumerate((-1.2,-2.35,-3.25)):
            ring=torus("Portal ring %d" % j,y,.29-j*.025,.022,
                       metal,root,coll)
            ring.rotation_euler.y = .65
        gem("Planet reel core",(.36,-.54,-.32),(.22,.22,.18),
            glow,root,coll,2)
        strut("Galaxy star lance",(0,-3.45,0),(0,-4.2,0),
              .11,0,glow,root,coll,5)
    elif tier["id"] == "void":
        # Swept obsidian rift fins, canted event-horizon rings, floating void shards,
        # twin abyssal horns framing a singularity core, and a void-eye reel.
        void_core = material(tier["name"]+" | Singularity", (.02, .005, .05, 1), .1, .08, .25)
        for j, y in enumerate((-.88, -1.45, -2.02, -2.58, -3.10)):
            s = fin("Void spine %d" % j, (0, y, .11 - j * .008),
                    (.055, .24 - j * .018, .19 - j * .015),
                    glow if j % 2 == 0 else palette["Wood | walnut"], root, coll, 0)
            s.rotation_euler = (-.38, 0, 0)
        for j, y in enumerate((-1.15, -2.12, -3.02)):
            outer = torus("Void rift ring %d" % j, y, .28 - j * .025, .016, metal, root, coll)
            outer.rotation_euler.y = .55 if j % 2 == 0 else -.55
            outer.rotation_euler.x += .25
            inner = torus("Void glow ring %d" % j, y, .21 - j * .018, .011, glow, root, coll)
            inner.rotation_euler.y = -.45 if j % 2 == 0 else .45
            inner.rotation_euler.x += .18
        for j, (y, x, z) in enumerate(((-1.05, .24, .12), (-1.75, -.25, .10),
                                       (-2.45, .22, -.08), (-3.15, -.20, .09))):
            sh = fin("Void shard %d" % j, (x, y, z), (.042, .12, .065), glow, root, coll, .3 * (1 if x > 0 else -1))
            sh.rotation_euler = (.25, .4 * j, .2)
        for side in (-1, 1):
            strut("Void horn base %d" % side, (side * .05, -3.18, .01), (side * .34, -3.68, .04),
                  .095, .042, palette["Wood | walnut"], root, coll, 6)
            strut("Void horn tip %d" % side, (side * .34, -3.68, .04), (side * .16, -4.22, .08),
                  .048, 0, glow, root, coll, 5)
        gem("Void singularity", (0, -3.86, .02), (.13, .13, .13), void_core, root, coll, 2)
        torus("Void tip halo", -3.86, .20, .013, glow, root, coll, z=.02).rotation_euler.y = .5
        gem("Void eye core", (.36, -.54, -.32), (.16, .16, .14), void_core, root, coll, 2)
        eye_ring = torus("Void eye ring", -.54, .23, .016, glow, root, coll, x=.36, z=-.32)
        eye_ring.rotation_euler.y = 1.25
        eye_ring.rotation_euler.x = .35
    # These empties remain separate so Studio can reconstruct VFX attachment positions.
    for name, pos in (("AuraCore", (0, -1.8, 0)), ("AuraTip", (0, -3.65, -.053))):
        marker = bpy.data.objects.new(name, None)
        coll.objects.link(marker)
        marker.parent = root
        marker.location = pos

    bpy.ops.object.select_all(action='DESELECT')
    for obj in coll.objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = root
    path = OUT / (tier["name"].replace(" ", "-") + ".glb")
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB',
        use_selection=True, export_apply=True, export_yup=True)
    meshes = [o for o in coll.objects if o.type == 'MESH']
    print("ROD_EXPORT", tier["name"], str(path), len(meshes),
          sum(len(o.data.loop_triangles) for o in meshes))
    for obj in coll.objects:
        obj.hide_render = True

bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active = bpy.data.objects["Wooden_Rod"]
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath)
(OUT / "rod-family.json").write_text(json.dumps(TIERS, indent=2), encoding="utf-8")
