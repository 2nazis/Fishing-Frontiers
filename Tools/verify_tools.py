"""Compile project Python sources and run bounded offline smoke checks."""
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from project_paths import ROOT

def run(*arguments, expected_code=0):
    proc = subprocess.run([sys.executable, "-B", *map(str, arguments)], cwd=ROOT,
                          capture_output=True, encoding="utf-8", errors="replace",
                          env={**os.environ, "PYTHONIOENCODING": "utf-8"},
                          timeout=30, check=False)
    if proc.returncode != expected_code:
        raise RuntimeError(f"{arguments[0]} returned {proc.returncode}\n{proc.stderr[:2000]}")
    return proc.stdout

def main():
    paths = sorted((ROOT / "Tools").glob("*.py"))
    for path in paths:
        compile(path.read_bytes(), str(path), "exec")
    with TemporaryDirectory() as folder:
        model = Path(folder) / "fixture.rbxmx"
        model.write_text(
            '<roblox><Item class="Model"><Item class="Part"><Properties><string name="Name">Dock</string>'
            '</Properties></Item><Item class="ModuleScript"><Properties><string name="Name">Dock</string>'
            '</Properties></Item></Item></roblox>', encoding="utf-8")
        summary = run("Tools/model_audit.py", model)
        if "3 instances | 1 script instances | 1 duplicate sibling name groups" not in summary:
            raise ValueError("Model audit counts changed")
        model.write_text('<!DOCTYPE roblox [<!ENTITY sample "x">]><roblox/>', encoding="utf-8")
        run("Tools/model_audit.py", model, expected_code=1)
        model.write_text("alpha\nBravo\ncharlie\n", encoding="utf-8")
        if run("Tools/excerpt.py", model, "--match", "bravo", "--before", 1, "--limit", 2).splitlines() != [
            "1: alpha", "2: Bravo"
        ]:
            raise ValueError("Excerpt bounds changed")
        run("Tools/excerpt.py", model, "--match", "missing", expected_code=1)
    if "ponytail [Local]" not in run("Tools/skill_catalog.py", "find", "ponytail", "--source", "Local"):
        raise ValueError("Ponytail is missing from the local catalog")
    if "[Wondermonger]" not in run("Tools/skill_catalog.py", "find", "worldbuilding", "--source", "Wondermonger"):
        raise ValueError("Wondermonger is missing from the upstream catalog")
    print(run("Tools/check_project.py").strip())
    print(f"OK | {len(paths)} Python sources compiled | six offline smoke checks passed")

if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, ValueError, SyntaxError, subprocess.TimeoutExpired) as error:
        raise SystemExit(str(error)) from error
