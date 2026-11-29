"""Search the local LihFolk vault or read one named section."""
import argparse
import subprocess
import sys

from project_paths import VAULT

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--paths", action="store_true", help="List matching titles and paths")
    mode.add_argument("--sections", metavar="TITLE", help="List a note's headings")
    mode.add_argument("--read", nargs=2, metavar=("TITLE", "HEADING"), help="Read a single section")
    parser.add_argument("query", nargs="*", help="Task, symptom or proposed approach")
    args = parser.parse_args()
    query = " ".join(args.query).strip()
    if args.read or args.sections:
        if query:
            parser.error("supply a search query or a note to read")
        command = ["--read", *args.read] if args.read else ["--sections", args.sections]
    else:
        if not query:
            parser.error("supply a task, symptom or proposed approach")
        command = ["--paths" if args.paths else "--brief", query]

    search = VAULT / "_tools" / "vault.py"
    if not search.is_file():
        parser.exit(1, f"LihFolk search is unavailable at {search}. Check the local vault folder.\n")
    return subprocess.run([sys.executable, "-I", "-B", str(search), *command], check=False).returncode

if __name__ == "__main__":
    raise SystemExit(main())
