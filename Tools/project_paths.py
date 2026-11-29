"""Shared paths for the project tools."""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AGENTS = ROOT / "AGENTS.md"
HISTORY = ROOT / "ProjectLog" / "HISTORY.md"
SKILLS = ROOT / "Skills"
VAULT = ROOT / "LIH.FOLK.VAULT.V2.FULL" / "LihFolk Vault V2" / "LihFolk Vault V2"
BEGIN = "<!-- handoff:begin -->"
END = "<!-- handoff:end -->"

def latest_handoff(text: str) -> str:
    if text.count(BEGIN) != 1 or text.count(END) != 1:
        raise ValueError("AGENTS.md must contain exactly one pair of handoff markers")
    start = text.index(BEGIN) + len(BEGIN)
    end = text.index(END)
    if start >= end:
        raise ValueError("AGENTS.md handoff markers are out of order")
    return text[start:end].strip()
