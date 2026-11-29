"""Compact glTF geometry and marker audit for the tier exports."""
import json
from pathlib import Path
import struct

root = Path(__file__).resolve().parents[1] / "Assets" / "Rods" / "Exports"
for path in sorted(root.glob("*.glb")):
    with path.open("rb") as f:
        header = f.read(12)
        assert header[:4] == b"glTF"
        length, kind = struct.unpack("<II", f.read(8))
        assert kind == 0x4e4f534a
        data = json.loads(f.read(length))
    nodes = data.get("nodes", [])
    markers = [n.get("name").split(".")[0] for n in nodes if
               n.get("name", "").split(".")[0] in
               ("GripAttachment", "LineTipAttachment", "AuraCore", "AuraTip")]
    tri = [a["count"] // 3 for m in data["meshes"] for p in m["primitives"]
           for a in [data["accessors"][p["indices"]]]]
    expected = 2 if path.stem == "Wooden-Rod" else 4
    assert max(tri) < 20_000 and len(markers) == expected, (path, markers, max(tri))
    print(path.name, "meshes", len(data["meshes"]), "triangles", sum(tri),
          "largest", max(tri), "markers", ",".join(sorted(markers)))
