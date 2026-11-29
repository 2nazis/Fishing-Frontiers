# Fishing Frontiers knowledge vault

This Markdown folder can be opened as an Obsidian vault or read directly. Use the small notes and follow their links when you need the source.

| Area | Contents |
| --- | --- |
| [Assets](Assets/README.md) | Model and effect reuse contracts and source references |
| [Imported resources](Assets/imported-resources.md) | Pack routes, local lookup and usage records |
| [Systems](Systems/README.md) | Module interfaces and shared defaults |
| [Design](Design/README.md) | UI and gameplay patterns |
| [Decisions](Decisions/README.md) | Project choices and trade-offs |
| [Playtests](Playtests/README.md) | Test recipes, results and pending scenarios |

Create notes with `python Tools/new_vault_note.py Assets dock-kit --title "Dock kit"`. Before creating a note, run `python Tools/context.py dock kit` and update an existing note when it covers the same topic. Write one short summary, link canonical sources, capture a concrete test, and record what the results changed. Store usage rights and version information alongside imported assets. Keep original project notes here and keep third-party packages in Resources.
