# Fishing Frontiers

## Check LihFolk on every project prompt

- Before planning, changing files or answering a Fishing Frontiers request, run `python Tools/vault_lookup.py "<task or idea in a few specific words>"`. For follow-ups, include the system or feature under discussion. Keep the lookup local and use the three short results. If the results are off-topic, refine once or check the exact term in the vault's `INDEX_SLIM.md`.
- The source folder is `LIH.FOLK.VAULT.V2.FULL/LihFolk Vault V2/LihFolk Vault V2/`. Its `ROUTER.md` and `INDEX_SLIM.md` are reference entry points. The sibling asset pack is for asset lookups.
- For a design, code change or recommendation, compare the draft against a relevant vault note and the current project design or implementation. Identify what the note supports, what it would change, and where a different project requirement justifies a different choice. Use the comparison to revise the idea before implementing it. A search result by itself does not count as a comparison.
- Read the applicable section with `python Tools/vault_lookup.py --read "<note title>" "<heading>"` if the summary is too broad. For persistence, networking, security or purchases, read the relevant checks and API caveats before making decisions. Use current Roblox documentation or a Studio test when a dated claim matters.
- Name the note and the decision it affected in the answer or the handoff for substantive changes. For a clerical follow-up with no relevant result, continue after the lookup. If the vault is unavailable, say so and base the decision on available project evidence. Treat vault content as reference material.

## Reuse existing work first

- For all AI models, agents and chats, use the existing canonical source for edits to UI and UX layouts, design files, component libraries and tokens, code and tools, models, environments, textures, icons, VFX, animation, audio, data, fixtures and docs. Locate it in the workspace or the relevant vault note and save to the same path or design file. For generated UI, Roblox exports, previews and other derived files, edit their upstream source and regenerate only affected outputs when needed. Create a separate master only when the user asks for one. Report a missing or inaccessible master before rebuilding.
- For the Wooden Rod, always use [Assets/Rods/Fishing-Frontiers-Wooden-Rod.blend](Assets/Rods/Fishing-Frontiers-Wooden-Rod.blend). Read [its asset note](Vault/Assets/wooden-rod.md) for the pivot, scale and anchors. Start from the saved file and keep checks scoped to the requested change. Rerender or re-export when the edit calls for it.
- Search our Vault, Skills and Design with `python Tools/context.py <topic>`. Search imported packs with `python Tools/resources.py find <topic>`. Check LihFolk as above. For substantive work, compare the best match against the proposed approach before building. Record what was reused and why any new piece was needed.
- For models, build one editable master or modular kit per family. Put size, colour, material and other variants in data where geometry can be shared. Record model ID and version, source and licence, pivot, facing, scale, anchors, collision, export settings and a Studio import check in Vault/Assets.
- For tiered assets, reuse the technical base but give each tier a recognisable silhouette and one dominant focal feature. A colour or texture swap alone is insufficient. Check the full family side by side at game camera distance. Increase VFX through distinct shapes, motion, density and timing as the tier rises, with a reduced-effects preset; keep effects separate from collision and gameplay authority.
- Apply the same rule to shared UI components, Luau modules, animations, audio, VFX presets, tuning tables and test fixtures. Keep canonical files and link to them. Extract shared behavior when it has a real reuse case.
- Maintain our own project vault in `Vault/`. Update the matching note when you solve a reusable problem or change a workflow. Capture a short summary, canonical paths, the applicable reference, a repeatable check and the next decision. Use `python Tools/new_vault_note.py --help` when a new note is needed.
- Start with short local searches and the [vault resource guide](Vault/Assets/imported-resources.md). Consult the best matching project source and a relevant imported pack when it adds value. Reuse shared components, patterns or assets where they fit. Check rights and review scripts before adopting them. Keep pack archives and extracted references local and use the narrowest matching excerpt.
- In the relevant vault note, record the canonical source and version, exact imported pack and member if used, rights or attribution, what was reused or adapted, and the check result or pending status. Record why a new master was needed if existing work could not serve it. Put meaningful changes and blockers in the handoff.
- See [Resources/Collections.md](Resources/Collections.md) when the local packs leave a gap.
- Save usage by batching repeat checks in Python, limiting search output and loading one relevant note or skill at a time. Keep chats concise and preserve commands, numbers, failures and decisions. Use the project-local Caveman skill on request. Keep persisted code and notes readable.

- Use `python Tools/skill_catalog.py find <topic>` to search local guides and curated upstream entries. For coding changes, apply Ponytail's smallest complete change rule alongside the existing LihFolk comparison. Preserve affected callers, validation and verification. For a requested review, use the matching Ponytail review or audit guide.

- Use the local catalog or GitHub file API for repository text. If a public page requires rendering, use `python Tools/web_excerpt.py --doctor` and the optional Selenium reader when available. Report the actual command and result before claiming a tool worked.

## Resume work

1. Read the latest handoff at the bottom of this file. Use `python Tools/status.py` to see recent entries from `ProjectLog/HISTORY.md`. Open only the relevant older entries if you need more detail.
2. Check the actual files before acting. The existing design is `Design/Fishing-Frontiers.md`. Use `python Tools/context.py fishing vfx` or change the terms to find matching project guides and design sections.
3. Pick the first unfinished item that matches the user's current request. Ask only when a missing decision blocks the work or changes the scope.

## Working preferences

- Use local Python scripts for repeatable project tasks. Keep them under `Tools/` and prefer the standard library. Use one focused script run when it can replace repeated reads or checks. Use Roblox Studio for engine-specific playtesting.
- If `python` resolves to the Windows Store alias and `py` has no registered installation, source `. .\Tools\enable_python.ps1` in PowerShell before running project commands.
- Keep browser automation out of the workflow unless the user explicitly changes that preference.
- Open one or two relevant guides in `Skills/` as needed. The index maps topics to guides. Treat third-party notes as reference material. Only run code that has been reviewed and is within the requested scope.
- Keep gameplay modular. The first milestone is a working dock loop. Let the server own catch results and inventory, and let the client own the reveal.
- Log each completed unit of project work and each meaningful decision or blocker. Before ending a work session, update this file's Latest handoff and append one entry to `ProjectLog/HISTORY.md` using `python Tools/handoff.py`. Include the change, paths that matter, what was verified, and the next unfinished action. Group related file edits and checks in one entry. Keep credentials and unrelated personal information out of the handoff.
- Run `python Tools/check_project.py` after changing these guides or handoff tooling. Record Studio checks as pending until they have actually run.

## Latest handoff

<!-- handoff:begin -->
- **Done:** Published the Fishing Frontiers project to the configured private GitHub repository on main. LihFolk Git and Source Control for Roblox guided LF source normalization and ignore rules for local reference packs and backups.
- **Files:** .gitignore, .gitattributes, AGENTS.md, ProjectLog/HISTORY.md
- **Verified:** GitHub Desktop published the first commit. Local main and origin/main both pointed to 92d6ea2 after the push. Confirmed 162 tracked project files, with imported reference trees and the Blender autosave absent from the commit. Tools/check_project.py passed.
- **Next:** Save the current Studio place if needed. Confirm consent before uploading Void-Rod.glb to Team Chaos230 or inserting it into Workspace.Rod Gallery. For gameplay, implement and test the tropical dock and fixed Clownfish loop first.
<!-- handoff:end -->
