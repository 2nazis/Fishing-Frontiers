"""Record a project checkpoint and refresh AGENTS.md."""
import argparse
from contextlib import contextmanager
from datetime import datetime, timezone
from hashlib import sha256
import os
from pathlib import Path
import tempfile

from project_paths import AGENTS, HISTORY, BEGIN, END, latest_handoff

def replace_text(path: Path, text: str) -> None:
    with tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", newline="\n", dir=path.parent, delete=False
    ) as pending:
        staged = Path(pending.name)
        pending.write(text)
    try:
        staged.replace(path)
    finally:
        staged.unlink(missing_ok=True)

@contextmanager
def history_lock():
    key = sha256(str(HISTORY).casefold().encode()).hexdigest()[:24]
    path = Path(tempfile.gettempdir()) / f"fishing-frontiers-handoff-{key}.lock"
    with path.open("a+b") as lock:
        lock.seek(0)
        if os.name == "nt":
            import msvcrt
            msvcrt.locking(lock.fileno(), msvcrt.LK_LOCK, 1)
            try:
                yield
            finally:
                lock.seek(0)
                msvcrt.locking(lock.fileno(), msvcrt.LK_UNLCK, 1)
        else:
            import fcntl
            fcntl.flock(lock, fcntl.LOCK_EX)
            try:
                yield
            finally:
                fcntl.flock(lock, fcntl.LOCK_UN)

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--done", required=True)
    parser.add_argument("--files", default="")
    parser.add_argument("--verified", required=True)
    parser.add_argument("--next", required=True, dest="next_step")
    args = parser.parse_args()
    fields = [("Done", args.done), ("Files", args.files),
              ("Verified", args.verified), ("Next", args.next_step)]
    values = [(label, " ".join(value.split())) for label, value in fields]
    if any(not value for label, value in values if label != "Files"):
        parser.error("--done, --verified and --next must contain text")
    if any(BEGIN in value or END in value for _, value in values):
        parser.error("handoff marker text cannot appear inside an entry")
    stamp = datetime.now(timezone.utc).isoformat(timespec="seconds").replace("+00:00", "Z")
    block = "\n".join(f"- **{label}:** {value}" for label, value in values if value)
    with history_lock():
        agents = AGENTS.read_text(encoding="utf-8")
        latest_handoff(agents)
        log = HISTORY.read_text(encoding="utf-8")
        start = agents.index(BEGIN) + len(BEGIN)
        end = agents.index(END)
        # Write the durable entry first so an interrupted refresh still leaves a record.
        if not log.rstrip().endswith(block):
            replace_text(HISTORY, log.rstrip() + f"\n\n## {stamp}\n\n{block}\n")
        replace_text(AGENTS, agents[:start] + "\n" + block + "\n" + agents[end:])
    print("Updated AGENTS.md and ProjectLog/HISTORY.md")

if __name__ == "__main__":
    main()
