"""Summarise an existing local Roblox XML model or place export."""
import argparse
from collections import Counter
from pathlib import Path
import re
import xml.etree.ElementTree as ET

SCRIPTS = {"Script", "LocalScript", "ModuleScript"}

def audit(path):
    if path.suffix.lower() not in {".rbxmx", ".rbxlx"}:
        raise ValueError("Use an XML export with an .rbxmx or .rbxlx extension")
    with path.open("rb") as stream:
        data = stream.read(32 * 1024**2 + 1)
    if len(data) > 32 * 1024**2:
        raise ValueError("Export exceeds 32 MiB. Export a smaller model or place section")
    text = data.decode("utf-8-sig")
    if re.search(r"<!\s*(?:DOCTYPE|ENTITY)\b", text, re.IGNORECASE):
        raise ValueError("XML document type and entity declarations are unsupported")
    root = ET.fromstring(text)
    if root.tag != "roblox":
        raise ValueError("Expected the Roblox XML export root")
    counts = Counter(item.get("class", "(missing)") for item in root.iter("Item"))
    duplicate_groups = 0
    for parent in root.iter():
        names = Counter(item.findtext("Properties/string[@name='Name']") for item in parent.findall("Item"))
        duplicate_groups += sum(count > 1 for name, count in names.items() if name)
    return counts, duplicate_groups

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path)
    parser.add_argument("--limit", type=int, choices=range(1, 51), metavar="1-50", default=12)
    args = parser.parse_args()
    try:
        counts, duplicates = audit(args.file)
    except (OSError, ValueError, ET.ParseError) as error:
        parser.exit(1, f"Model audit failed: {error}\n")
    scripts = sum(counts[name] for name in SCRIPTS)
    print(f"{sum(counts.values())} instances | {scripts} script instances | {duplicates} duplicate sibling name groups")
    for name, count in sorted(counts.items(), key=lambda item: (-item[1], item[0]))[:args.limit]:
        print(f"{name}: {count}")

if __name__ == "__main__":
    main()
