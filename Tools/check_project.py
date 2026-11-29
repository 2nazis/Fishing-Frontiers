"""Verify project guides, local routes and the current handoff."""
import re

from project_paths import AGENTS, HISTORY, ROOT, SKILLS, VAULT, latest_handoff
from simulate_catches import load_fish

def check() -> None:
    agents = AGENTS.read_text(encoding="utf-8")
    handoff = latest_handoff(agents)
    history = HISTORY.read_text(encoding="utf-8")
    if not all(f"**{label}:**" in handoff for label in ("Done", "Verified", "Next")):
        raise ValueError("handoff needs Done, Verified and Next")
    if not history.rstrip().endswith(handoff):
        raise ValueError("latest handoff and history differ. Run Tools/handoff.py.")
    index = (SKILLS / "README.md").read_text(encoding="utf-8")
    routes = set(re.findall(r"\]\(([^)]+/SKILL\.md)\)", index))
    guides = sorted(SKILLS.glob("*/SKILL.md"))
    if not guides or routes != {file.relative_to(SKILLS).as_posix() for file in guides}:
        raise ValueError("the skill index must link to every guide exactly by path")
    for file in guides:
        lines = file.read_text(encoding="utf-8").splitlines()
        if lines[:1] != ["---"] or "---" not in lines[1:]:
            raise ValueError(f"missing frontmatter in {file.relative_to(ROOT)}")
        frontmatter = lines[1:lines.index("---", 1)]
        metadata = dict(line.split(": ", 1) for line in frontmatter if ": " in line and not line[0].isspace())
        description = metadata.get("description", "")
        if description in (">", "|", ">-", "|-", ">+", "|+"):
            description = next((line.strip() for line in frontmatter if line.startswith("  ") and line.strip()), "")
        if metadata.get("name") != file.parent.name or not description:
            raise ValueError(f"invalid frontmatter in {file.relative_to(ROOT)}")
    for relative in ("ROUTER.md", "INDEX_SLIM.md", "_tools/vault.py"):
        if not (VAULT / relative).is_file():
            raise ValueError(f"LihFolk reference file missing: {VAULT / relative}")
    if not (ROOT / "Tools" / "vault_lookup.py").is_file():
        raise ValueError("LihFolk lookup wrapper is missing")
    fish = load_fish()
    design = (ROOT / "Design" / "Fishing-Frontiers.md").read_text(encoding="utf-8")
    for row in fish:
        expected = (row["rarity"], f"{row['chance']}%", str(row["base_coins"]))
        match = re.search(r"(?m)^\| " + re.escape(row["species"]) + r" \|(.+)$", design)
        cells = [text.strip() for text in match[1].strip().strip("|").split("|")] if match else []
        if len(cells) != 4 or (cells[0], cells[2], cells[3]) != expected:
            raise ValueError(f"catch table differs from the design for {row['species']}")
        weight_numbers = re.findall(r"\d+(?:\.\d+)?", cells[1])
        if list(map(float, weight_numbers)) != [row["min_kg"], row["max_kg"]]:
            raise ValueError(f"weight range differs from the design for {row['species']}")
    print(f"OK | {len(guides)} project guides | {len(fish)} fish | handoff, routes and LihFolk paths checked")

if __name__ == "__main__":
    try:
        check()
    except (OSError, KeyError, ValueError) as error:
        raise SystemExit(f"Project check failed: {error}") from error
