"""Show the latest checkpoint and a bounded slice of the work log."""
import argparse
import re

from project_paths import AGENTS, HISTORY, latest_handoff

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--recent", type=int, default=1)
    args = parser.parse_args()
    if args.recent < 0:
        parser.error("--recent must be zero or greater")
    print("Latest handoff\n")
    print(latest_handoff(AGENTS.read_text(encoding="utf-8")))
    if args.recent:
        log = HISTORY.read_text(encoding="utf-8")
        for entry in re.split(r"(?m)(?=^## )", log)[1:][-args.recent:]:
            print("\n" + entry.strip())

if __name__ == "__main__":
    main()
