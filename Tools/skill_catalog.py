"""Find project skills and upstream references without opening every skill."""
import argparse
import json
import re

from project_paths import ROOT, SKILLS

def words(text):
    return set(re.findall(r"[a-z0-9]+", text.casefold()))

def entries():
    external = json.loads((ROOT / "Resources" / "skill-catalog.json").read_text(encoding="utf-8"))
    local = {path.parent.name: path for path in SKILLS.glob("*/SKILL.md")}
    by_name = {}
    for item in external:
        by_name.setdefault(item["name"], []).append(item)
    for name, path in local.items():
        header = path.read_text(encoding="utf-8").split("---", 2)[1]
        description = re.search(r"(?m)^description:\s*(.*(?:\n[ \t]+.+)*)", header)
        topic = description[1] if description else ""
        yield name, topic, "Local", path.relative_to(ROOT).as_posix()
    for name, items in by_name.items():
        for item in items:
            yield name, item["topic"], item["source"], item["url"]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["find", "summary"])
    parser.add_argument("query", nargs="*")
    parser.add_argument("--source", choices=["Local", "FrankX", "Wondermonger", "Ponytail", "Toolkit"])
    parser.add_argument("--limit", type=int, choices=range(1, 51), metavar="1-50", default=8)
    args = parser.parse_args()
    available = [entry for entry in entries() if not args.source or entry[2] == args.source]
    if args.action == "summary":
        from collections import Counter
        for source, count in sorted(Counter(entry[2] for entry in available).items()):
            print(f"{source}: {count}")
        return
    query = words(" ".join(args.query))
    if not query:
        parser.error("provide one or more search words")
    matches = []
    for name, topic, source, target in available:
        name_hits = query & words(name)
        topic_hits = query & words(topic)
        if name_hits or topic_hits:
            score = 4 * len(name_hits) + len(topic_hits - name_hits)
            matches.append((-score, source != "Local", name, source, target))
    for _, _, name, source, target in sorted(matches)[:args.limit]:
        print(f"{name} [{source}] | {target}")
    if not matches:
        print("No matching skills.")

if __name__ == "__main__":
    main()
