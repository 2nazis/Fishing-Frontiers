"""Print a bounded excerpt around a match or starting line in a local text file."""
import argparse
from collections import deque
from itertools import islice
from pathlib import Path

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path)
    start = parser.add_mutually_exclusive_group(required=True)
    start.add_argument("--match", help="Case-insensitive literal substring")
    start.add_argument("--line", type=int, help="One-based starting line")
    parser.add_argument("--before", type=int, default=0, choices=range(0, 21), metavar="0-20")
    parser.add_argument("--limit", type=int, default=20, choices=range(1, 101), metavar="1-100")
    args = parser.parse_args()
    if args.line is not None and args.line < 1 or args.match is not None and not args.match.strip():
        parser.error("provide a positive starting line or a nonblank match")
    if args.before >= args.limit:
        parser.error("--before must be less than --limit")
    if not args.file.is_file():
        parser.error(f"file missing: {args.file}")
    history = deque(maxlen=args.before)
    with args.file.open(encoding="utf-8-sig") as stream:
        numbered = enumerate(stream, 1)
        for number, line in numbered:
            found = number == args.line if args.line is not None else args.match.casefold() in line.casefold()
            if found:
                excerpt = [*history, (number, line), *islice(numbered, args.limit - len(history) - 1)]
                for index, row in excerpt:
                    rendered = row.rstrip("\r\n")
                    if len(rendered) > 400:
                        rendered = rendered[:400] + " [truncated]"
                    print(f"{index}: {rendered}")
                return
            history.append((number, line))
    parser.exit(1, "No matching line.\n")

if __name__ == "__main__":
    try:
        main()
    except (OSError, UnicodeError) as error:
        raise SystemExit(str(error)) from error
