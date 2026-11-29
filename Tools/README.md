# Local Python tools

Run these commands from the project root with Python 3.10 or newer. Use `py -3` on Windows if that is your Python launcher. The tools use only the Python standard library and require no browser, packages or network.

If Windows resolves `python` to a Store alias and `py` reports no installed Pythons, run `. .\Tools\enable_python.ps1` in PowerShell. It finds an existing Python 3.10+ installation and makes `python` available in that shell.

| Command | Use |
| --- | --- |
| `python Tools/vault_lookup.py "fishing rod cast bite RemoteEvent"` | Find short LihFolk references for the design under consideration |
| `python Tools/vault_lookup.py --read "Particle Emitters In Depth" "Common mistakes"` | Read one section to compare against the proposed effects |
| `python Tools/status.py --recent 2` | Read the latest handoff and two history entries |
| `python Tools/context.py fishing vfx --limit 5` | Find matching sections and links without opening every guide |
| `python Tools/check_project.py` | Validate the handoff, guide frontmatter, routes and sample catch table |
| `python Tools/simulate_catches.py --count 10000 --seed 42` | Sample the design's starter species, size and mutation odds |
| `python Tools/simulate_catches.py --rod reef --count 10000 --seed 42` | Compare the Reef Rod with the same seed |
| `python Tools/check_assets.py Path/To/Assets --max-mib 25` | Report asset counts, total bytes and large files |
| `python Tools/handoff.py --done "Built cast loop" --files "src/FishingService.luau" --verified "Studio solo passed" --next "Run two-client test"` | Write one handoff to AGENTS.md and append it to the history |

The catch table is a planning fixture based on the design document. The Roblox implementation can use the same values in its own server-side configuration. The simulator is a balance check. Use Studio to verify runtime behavior.

If Windows opens the Store for `python`, use an existing Python 3 interpreter by providing its full path. Each tool accepts `--help`.

## Reuse and source packs

- `python Tools/context.py modular model` searches project notes, skills, design and resource guides together.
- `python Tools/resources.py import` refreshes the local source catalog from Downloads/stuff. You can also supply a source folder.
- `python Tools/resources.py find dock blender` returns matching files and archive entries.
- `python Tools/resources.py read "folk-stud-ui.skill" "folk-stud-ui/SKILL.md" --lines 25` reads selected text without extracting the pack.
- `python Tools/resources.py extract` expands indexed archives into separate folders under `Resources/Extracted/stuff/`.
- `python Tools/resources.py verify --extracted` checks the original copies by SHA-256 and the expanded files against the archives.
- `python Tools/new_vault_note.py Assets dock-kit --title "Dock kit"` creates an original note with a reuse and verification template.

## Additional local tools

| Command | Use |
| --- | --- |
| `python Tools/skill_catalog.py find ponytail review --limit 5` | Find a local skill or narrow down an upstream collection |
| `python Tools/skill_catalog.py summary` | Count local and upstream entries |
| `python Tools/excerpt.py AGENTS.md --match "Reuse existing work first" --limit 8` | Read a short, numbered excerpt |
| `python Tools/model_audit.py path/to/dock.rbxmx` | Count exported instances, script classes and repeated sibling names in Roblox XML files |
| `python Tools/verify_tools.py` | Compile Python files and run offline smoke checks |

Model audit reads UTF-8 Roblox XML exports up to 32 MiB. The counts are an inventory. Use Studio to verify model behavior and review any scripts before use.

- For rendered public pages, run `python Tools/web_excerpt.py --doctor`. See [tool repositories](../Resources/Tool-Repositories.md) for an example.
