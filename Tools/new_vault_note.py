"""Create an original project vault note without overwriting existing work."""
import argparse
from datetime import date
import re

from project_paths import ROOT

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("topic", choices=["Assets", "Systems", "Design", "Decisions", "Playtests"])
    parser.add_argument("slug")
    parser.add_argument("--title", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", args.slug):
        parser.error("slug must be lowercase words separated by hyphens")
    title = " ".join(args.title.split())
    if not title:
        parser.error("--title must contain text")
    path = ROOT / "Vault" / args.topic / (args.slug + ".md")
    path.parent.mkdir(parents=True, exist_ok=True)
    try:
        with path.open("x", encoding="utf-8", newline="\n") as stream:
            stream.write(f"# {title}\n\nUpdated {date.today().isoformat()}\n\n"
                         "## Summary\n\n## Reuse contract and source\n\n"
                         "## Verification\n\n## Decision and next step\n")
    except FileExistsError:
        parser.exit(1, f"Note already exists: {path}\n")
    print(path.relative_to(ROOT).as_posix())

if __name__ == "__main__":
    main()
