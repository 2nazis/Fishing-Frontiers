"""Find relevant headings in the project design and guides."""
import argparse
import re

from project_paths import ROOT, SKILLS

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("terms", nargs="+")
    parser.add_argument("--limit", type=int, default=6)
    args = parser.parse_args()
    if args.limit < 1:
        parser.error("--limit must be positive")
    terms = set(" ".join(args.terms).casefold().split())
    paths = sorted(SKILLS.glob("*/SKILL.md")) + sorted((ROOT / "Design").glob("*.md")) + sorted((ROOT / "Vault").rglob("*.md")) + sorted((ROOT / "Resources").glob("*.md"))
    hits = []
    for path in paths:
        text = path.read_text(encoding="utf-8")
        relative = path.relative_to(ROOT).as_posix()
        sections = list(re.finditer(r"(?m)^#{1,4} +(.+)$", text))
        for idx, match in enumerate(sections):
            stop = sections[idx + 1].start() if idx + 1 < len(sections) else len(text)
            heading = match[1]
            headline = heading.casefold()
            if path.is_relative_to(SKILLS):
                headline += " " + path.parent.name.replace("-", " ")
            section = text[match.end():stop].casefold()
            score = sum(3 if term in headline else 1 if term in section else 0 for term in terms)
            if score:
                line = text.count("\n", 0, match.start()) + 1
                hits.append((-score, not path.is_relative_to(SKILLS), relative, line, heading))
    if not hits:
        print("No matching sections.")
    for _, _, path, line, heading in sorted(hits)[:args.limit]:
        print(f"{path}:{line} | {heading}")

if __name__ == "__main__":
    main()
