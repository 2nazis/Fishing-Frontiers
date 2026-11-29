# Fishing Frontiers resources

Source: `C:\Users\harvey\Downloads\stuff`. Local original copies, including the loose PNGs, are in `Resources/Imports/stuff/`. All nine packs are expanded into separate folders under `Resources/Extracted/stuff/`, retaining each pack name and internal paths. The [catalog](catalog.json) contains every input's SHA-256 and every archive member path.

Use the [vault resource guide](../Vault/Assets/imported-resources.md) for scope, relevant entry points, rights status and the record to leave when you use a resource.

```powershell
python Tools/resources.py find ui touch --limit 5
python Tools/resources.py read "folk-stud-ui.skill" "folk-stud-ui/SKILL.md" --lines 25
python Tools/resources.py import
python Tools/resources.py extract
python Tools/resources.py verify --extracted
```

For ordinary work, use `find` and a short `read`. Use `import`, `extract`, and `verify` when refreshing or checking the packs. Extraction verifies existing pack folders on rerun and stages new packs before placing them in the resource tree. Keep the unpacked tree as a reference. Edit the project's canonical sources when applying a reference.

See [external collections and tooling](Collections.md) for discovery beyond the local packs.
