# Wooden Rod

Updated 2026-11-29

## Summary

The Wooden Rod is the starter tool for the tropical dock in [Fishing Frontiers](../../Design/Fishing-Frontiers.md). The model uses a honey-colored wood blank, a cord-wrapped grip, five brass line guides and a teal reel with a movable crank.

## Reuse contract and source

Every AI model and chat edits the same canonical .blend in place and saves to the same path. For a quick handoff check, confirm the path and the root asset ID ff_rod_wooden. Create a separate master only on request.

| Property | Value |
| --- | --- |
| Model ID and version | `ff_rod_wooden`, 1.0 |
| Canonical master | [Fishing-Frontiers-Wooden-Rod.blend](../../Assets/Rods/Fishing-Frontiers-Wooden-Rod.blend) |
| Source and licence | Original Fishing Frontiers geometry and materials. LihFolk Asset Pack's Planks sheet was used as a palette reference. Third-party meshes and textures are absent from the file. |
| Pivot and facing | Root and `GripAttachment` are at the hand center, Blender `(0, 0, 0)`. The tip faces `-Y` with `Z` up. |
| Scale | 1 Blender unit per intended Roblox stud. Mesh bounds in Blender are 0.649 × 4.320 × 0.641 units (XYZ). |
| Anchors | `LineTipAttachment` at the center of the last guide, `(0, -3.65, -0.053)`. Local `X` is the rotation axis of `ReelCrankPivot`. |
| Runtime collision | Intended as a held tool with visual mesh collisions disabled. Confirm on the equipped Studio asset. |
| Reuse | Edit the blank, guides, grip and reel in the `Wooden Rod` collection. Shared material slots are the starting point for color variants. Keep the root and attachment names when geometry is shared. |
| Export | Select the `Wooden Rod` collection's objects, including its empties. Export glTF Binary (.glb) with Selected Objects and Apply Modifiers enabled, at native scale. The presentation collection stays outside selection. Base color, roughness and metallic values carry over. The procedural grain bump is for Blender renders. |

LihFolk's *Blender Workflow for Roblox Creators* fixed the unit scale, forward axis, origin convention and GLB export approach. The avatar grip and line-tip locations take priority over a center or ground pivot because the project design calls for held casting and animated line release. The local Xyzins toolkit's profile approach informed the round fittings and its validate-before-render workflow informed the checks. A single editable master keeps the components reusable for future rods.

## Verification

Blender 5.3 saved and reopened the master. The 54 rod meshes total 11,456 triangles and the build checked that their edges are manifold. A rendered full-rod view was inspected. A selection-only GLB round-trip in Blender preserved the triangle count, overall bounds and three attachment/pivot names, and excluded cameras, lights and backdrop.

To repeat, select the rod collection's objects, export as above, then import the GLB into a clean Blender file. Compare the bounds, verify the three named nodes and check that the scene contains only rod objects.

## Decision and next step

Roblox Studio imported the Wooden starter as group asset `73474848693432` into `Workspace.Rod Gallery.Wooden Rod`, and the GLB-derived colour repair painted all 84 MeshParts. Its 0.667 x 0.641 x 4.32 stud bounds match the source intent; visual meshes have collision and query off. The place was saved as version 9. Check grip offset on a test avatar, line origin during a cast and collision while equipped. Then continue the dock kit and fixed Clownfish loop with two Studio clients.

2026-11-29: The same canonical master now also contains generated Reef, Tideglass, Astral and Galaxy collections, built from the unchanged Wooden Rod collection. See [rod-family.md](rod-family.md) for the generator, exports, Studio asset IDs and import repair. Wooden Rod equip and line-tip playtests remain pending.
