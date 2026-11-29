"""Summarise local asset file sizes without opening or modifying the assets."""
import argparse
from collections import Counter
from pathlib import Path

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("--max-mib", type=float, default=25)
    args = parser.parse_args()
    if not args.folder.is_dir() or not 0 < args.max_mib < float("inf"):
        parser.error("supply an existing folder and a positive, finite --max-mib")
    tally = Counter()
    total = 0
    large = []
    threshold = args.max_mib * 1024**2
    for asset in args.folder.rglob("*"):
        if asset.is_symlink() or not asset.is_file():
            continue
        size = asset.stat().st_size
        tally[asset.suffix.lower() or "(none)"] += 1
        total += size
        if size > threshold:
            large.append((size, asset.relative_to(args.folder).as_posix()))
    print(f"{sum(tally.values())} files | {total / 1024**2:.2f} MiB")
    for extension, count in sorted(tally.items()):
        print(f"{extension:10} {count}")
    for size, path in sorted(large, key=lambda entry: (-entry[0], entry[1])):
        print(f"{size / 1024**2:8.2f} MiB  {path}")

if __name__ == "__main__":
    main()
