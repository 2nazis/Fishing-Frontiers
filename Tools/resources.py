"""Copy, extract, verify and search local reference packs."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import shutil
import stat
import sys
import tempfile
from zipfile import BadZipFile, ZipFile
from zlib import crc32

from project_paths import ROOT
from handoff import replace_text

DEFAULT_SOURCE = Path.home() / "Downloads" / "stuff"
IMPORTS = ROOT / "Resources" / "Imports" / "stuff"
INDEX = ROOT / "Resources" / "catalog.json"
EXTRACTED = ROOT / "Resources" / "Extracted" / "stuff"
ARCHIVES = {".zip", ".skill"}
TEXT = {".md", ".txt", ".lua", ".luau", ".py", ".json", ".yaml", ".yml", ".toml"}

def file_digest(path):
    with path.open("rb") as stream:
        digest = hashlib.sha256()
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
        return digest.hexdigest()

def inventory(source):
    if not source.is_dir():
        raise ValueError(f"Source folder missing: {source}")
    IMPORTS.mkdir(parents=True, exist_ok=True)
    rows = []
    for path in sorted(source.rglob("*")):
        if path.is_symlink() or not path.is_file():
            continue
        relative = path.relative_to(source)
        local = IMPORTS / relative
        if not local.resolve().is_relative_to(IMPORTS.resolve()):
            raise ValueError(f"Destination escapes import folder: {relative}")
        digest = file_digest(path)
        if local.exists() and file_digest(local) != digest:
            raise ValueError(f"Existing file differs: {local}. Keep versions under distinct names.")
        if not local.exists():
            local.parent.mkdir(parents=True, exist_ok=True)
            with tempfile.NamedTemporaryFile(dir=local.parent, delete=False) as stream:
                staged = Path(stream.name)
            try:
                shutil.copy2(path, staged)
                if file_digest(staged) != digest:
                    raise ValueError(f"Source changed while copying: {relative}")
                staged.replace(local)
            finally:
                staged.unlink(missing_ok=True)
        row = {"path": relative.as_posix(), "bytes": local.stat().st_size, "sha256": digest}
        if local.suffix.lower() in ARCHIVES:
            with ZipFile(local) as archive:
                row["members"] = [item.filename for item in archive.infolist() if not item.is_dir()]
        rows.append(row)
    replace_text(INDEX, json.dumps({"files": rows}, indent=2, ensure_ascii=False) + "\n")
    print(f"Indexed {len(rows)} files | {sum('members' in row for row in rows)} archives | "
          f"{sum(len(row.get('members', [])) for row in rows)} archive entries")

def terms(text):
    return set(re.findall(r"[a-z0-9]+", text.casefold()))

def search(query, limit):
    needle = terms(query)
    if not needle:
        raise ValueError("Enter search terms")
    hits = []
    rows = json.loads(INDEX.read_text(encoding="utf-8"))["files"]
    for row in rows:
        path = row["path"]
        for member in ["", *row.get("members", [])]:
            label = f"{path} :: {member}" if member else path
            self_terms = terms(member or path)
            matches = needle & terms(label)
            if matches:
                score = len(matches) * 3 + len(needle & self_terms)
                if member and not needle & self_terms:
                    continue
                if Path(member).name.casefold() in {"skill.md", "readme.md", "license.md", "license.txt"}:
                    score += 1
                hits.append((-score, bool(member), label))
    for _, _, label in sorted(hits)[:limit]:
        print(label)
    if not hits:
        print("No matching filenames. Try a shorter topic or the pack name.")

def show(pack, member, limit):
    rows = json.loads(INDEX.read_text(encoding="utf-8"))["files"]
    row = next((item for item in rows if item["path"] == pack), None)
    if row is None or member not in row.get("members", []):
        raise ValueError("Use an exact pack and member path from the index")
    if Path(member).suffix.lower() not in TEXT and Path(member).name.upper() not in {"LICENSE", "NOTICE"}:
        raise ValueError("Only text references can be displayed")
    with ZipFile(IMPORTS / pack) as archive:
        items = [item for item in archive.infolist() if item.filename == member]
        if len(items) != 1:
            raise ValueError("Member name is ambiguous")
        with archive.open(items[0]) as stream:
            text = stream.read(65537).decode("utf-8-sig", errors="replace")
    text = "".join(char for char in text if char.isprintable() or char in "\n\r\t")
    print("\n".join(text[:65536].splitlines()[:limit]))
    if len(text) > 65536 or len(text.splitlines()) > limit:
        print("[excerpt truncated]")

def unsafe_archive_part(part):
    if not part or part[-1] in ". " or any(ord(char) < 32 or char in '<>:"|?*' for char in part):
        return True
    stem = part.split(".", 1)[0].rstrip().upper()
    devices = {"CON", "PRN", "AUX", "NUL", "CONIN$", "CONOUT$"}
    return stem in devices or (len(stem) == 4 and stem[:3] in {"COM", "LPT"}
                               and stem[3] in "0123456789¹²³")


def archive_members(archive):
    roots = {}
    for item in archive.infolist():
        name = item.filename.rstrip("/")
        parts = name.split("/")
        kind = stat.S_IFMT(item.external_attr >> 16)
        if ("\\" in name or any(unsafe_archive_part(part) for part in parts)
                or kind not in (0, stat.S_IFDIR if item.is_dir() else stat.S_IFREG)):
            raise ValueError(f"Unsafe archive entry: {item.filename}")
        for length in range(1, len(parts) + 1):
            relative = "/".join(parts[:length])
            is_directory = length < len(parts) or item.is_dir()
            key = relative.casefold()
            current = (relative, is_directory)
            previous = roots.setdefault(key, current)
            if previous != current:
                raise ValueError(f"Conflicting archive entry: {item.filename}")
    files = [item for item in archive.infolist() if not item.is_dir()]
    if len({item.filename for item in files}) != len(files):
        raise ValueError("Archive contains duplicate files")
    return files


def verify_extracted(destination, files):
    actual = {path.relative_to(destination).as_posix() for path in destination.rglob("*")
              if path.is_file()}
    expected = {item.filename for item in files}
    if actual != expected:
        raise ValueError(f"Extracted paths differ from archive: {destination}")
    root = destination.resolve()
    for item in files:
        path = destination / item.filename
        if (not path.resolve().is_relative_to(root)
                or path.stat().st_size != item.file_size):
            raise ValueError(f"Extracted file differs from archive: {path}")
        checksum = 0
        with path.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                checksum = crc32(chunk, checksum)
        if checksum != item.CRC:
            raise ValueError(f"Extracted file differs from archive: {path}")


def extract(rows, verify_only=False):
    count = total = written = 0
    for row in rows:
        if "members" not in row:
            continue
        destination = EXTRACTED / row["path"]
        if (not destination.resolve().is_relative_to(EXTRACTED.resolve())
                or destination.resolve() != destination.absolute()):
            raise ValueError(f"Unexpected extracted directory location: {destination}")
        with ZipFile(IMPORTS / row["path"]) as archive:
            files = archive_members(archive)
            if [item.filename for item in files] != row["members"]:
                raise ValueError(f"Archive has changed since indexing: {row['path']}")
            if destination.exists() or verify_only:
                verify_extracted(destination, files)
            else:
                destination.parent.mkdir(parents=True, exist_ok=True)
                with tempfile.TemporaryDirectory(prefix=".extract-", dir=destination.parent) as temporary:
                    staged = Path(temporary) / "pack"
                    staged.mkdir()
                    archive.extractall(staged)
                    verify_extracted(staged, files)
                    try:
                        staged.rename(destination)
                    except FileExistsError:
                        verify_extracted(destination, files)
                    else:
                        written += 1
            count += 1
            total += len(files)
    print(f"Verified {total} extracted files across {count} packs | {written} newly extracted")


def verify(extracted=False):
    rows = json.loads(INDEX.read_text(encoding="utf-8"))["files"]
    if not rows or len({row["path"] for row in rows}) != len(rows):
        raise ValueError("Catalog is empty or contains duplicate paths")
    for row in rows:
        path = IMPORTS / row["path"]
        if not path.is_file() or file_digest(path) != row["sha256"]:
            raise ValueError(f"Missing or changed import: {row['path']}")
    groups = Counter(Path(row["path"]).suffix.lower() for row in rows)
    print("Verified " + ", ".join(f"{count} {kind} files" for kind, count in sorted(groups.items())))
    if extracted:
        extract(rows, verify_only=True)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="mode", required=True)
    source = commands.add_parser("import")
    source.add_argument("source", nargs="?", type=Path, default=DEFAULT_SOURCE)
    searcher = commands.add_parser("find")
    searcher.add_argument("query", nargs="+")
    searcher.add_argument("--limit", type=int, default=8, choices=range(1, 51), metavar="1-50")
    reader = commands.add_parser("read")
    reader.add_argument("pack")
    reader.add_argument("member")
    reader.add_argument("--lines", type=int, default=45, choices=range(1, 201), metavar="1-200")
    commands.add_parser("extract", help="Expand the indexed packs into separate local directories")
    verifier = commands.add_parser("verify")
    verifier.add_argument("--extracted", action="store_true", help="Also compare unpacked files to the archive")
    args = parser.parse_args()
    if args.mode == "import":
        inventory(args.source.resolve())
    elif args.mode == "find":
        search(" ".join(args.query), args.limit)
    elif args.mode == "read":
        show(args.pack, args.member, args.lines)
    elif args.mode == "extract":
        extract(json.loads(INDEX.read_text(encoding="utf-8"))["files"])
    else:
        verify(args.extracted)

if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, BadZipFile, RuntimeError) as error:
        sys.exit(str(error))
