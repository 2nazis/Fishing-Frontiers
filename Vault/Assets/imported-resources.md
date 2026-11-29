# Imported resources, reuse and accountability

Updated 2026-11-29

## Quick lookup

Start with `python Tools/context.py <task> --limit 5` for the project's own notes and `python Tools/resources.py find <task> --limit 5` for the Downloads packs. Read one matching section or use `resources.py read "<pack>" "<member>" --lines 25`. Open the unpacked asset only when the task requires the actual file. This is on-demand context for any AI model that can access the project.

[Source list and commands](../../Resources/README.md) · [Complete SHA-256 and member inventory](../../Resources/catalog.json)

## UI, icons, accessibility, layout and UX

| Source | Start with | Rights status |
| --- | --- | --- |
| Stud-UI-Clean-Roblox-1.0.0.zip | `Stud-UI-Clean-Roblox-1.0.0/README.md` for components and Luau examples | MIT licence included |
| folk-stud-ui.skill | `folk-stud-ui/SKILL.md` for stud UI conventions and icon references | No standalone licence found in this pack |
| Rei Base.zip | `rei/SKILL.md` for UI and visual workflow references | No standalone licence found in this pack |
| rei-ultra-ui.zip | `rei-ultra-ui/README.md` for panels, states and gradients | MIT licence found for the bundled reserved-zones layout reference. Check other entries individually. |
| FOLK Icon Pack (1).zip | `README.txt`, then search for the needed icon | Keyboard Keys and Ranks are CC0. The pack README reports no licence for the other folders. |
| Loose PNGs | Search the icon name in the catalog, for example `coin` | Provenance and usage terms are unconfirmed |

Use the project UI sources for reusable components, tokens, states, or layout. Use the current screen and test touch reach, focus, and text legibility where relevant. Preserve the editable design and its link to any implementation or generated export.

## Blender, terrain, animation and asset pipelines

| Source | Start with | Rights status |
| --- | --- | --- |
| folk map generation (blender logic).zip | `roblox-map-builder/SKILL.md` for terrain, island, layout and export references | Proprietary licence included |
| Xyzinsblender-toolkit.zip | `blender-toolkit/README.md` for profile-based modeling and numeric checks | No standalone licence found in this pack |
| treadmill skill + asset pack.zip | `folk-treadmills/SKILL.md` for model families and variant verification. Search this pack for geometry or textures if a matching task needs them. | Proprietary licence included |
| treadmill SKILL ONLY.zip | `folk-treadmills/SKILL.md` for a smaller source to consult for workflow questions | Proprietary licence included |

Confirm applicable rights before copying or shipping individual assets. Review relevant code and dependencies before running anything from a pack. Treat unclear rights as reference-only. Keep raw packs and unpacked references under Resources. Store project-specific decisions and the canonical editable sources in their existing project locations.

## Record on use

In the matching asset, design or system note, capture the project asset or component ID and version, canonical source path or design link, pack and exact member path when reused, rights and attribution, whether it was consulted, adapted or shipped, what changed, and the check run with its result or pending status. Put a short decision and next action in the handoff. Keep routine searches out of the log. If a search finds no suitable match, record the reason when it leads to a new master.

LihFolk's *Pipeline Design Principles* informed editing the source across UI, code, art, and data, and keeping extraction repeatable. The project already separates Vault notes from third-party Resources. A short vault index links to the local packs so future chats can retrieve relevant references without reading the archive contents in bulk.

## Repeat the import check

Run `python Tools/resources.py verify --extracted` to check the original copies against the SHA-256 inventory and every unpacked file against the archive's size and CRC. Use `python Tools/resources.py extract` to populate missing pack folders or verify folders that already exist.
