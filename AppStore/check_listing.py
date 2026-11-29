#!/usr/bin/env python3
"""Checks the App Store length limits of the texts in LISTING.md.

    python3 AppStore/check_listing.py

Reads each fenced block under a bold label and compares it with Apple's limit.
"""
import pathlib
import re
import sys

# Label (as in LISTING.md) → (limit, counted in bytes?)
LIMITS = {
    "Subtitle": (30, False), "Untertitel": (30, False),
    "Promotional text": (170, False), "Werbetext": (170, False),
    "Description": (4000, False), "Beschreibung": (4000, False),
    "Keywords": (100, True), "Schlüsselwörter": (100, True),
    "Notes": (4000, False),
}

text = (pathlib.Path(__file__).parent / "LISTING.md").read_text(encoding="utf-8")
failed = False
for label, body in re.findall(r"^\*\*([^*]+)\*\*[^\n]*\n\n```\n(.*?)\n```", text, re.S | re.M):
    if label not in LIMITS:
        continue
    limit, in_bytes = LIMITS[label]
    size = len(body.encode("utf-8")) if in_bytes else len(body)
    problems = []
    if size > limit:
        problems.append(f"over the limit by {size - limit}")
    if in_bytes and (" " in body or ",," in body):
        problems.append("keywords must be separated by commas only")
    failed |= bool(problems)
    print(f"{'✗' if problems else '✓'} {label}: {size}/{limit}{' bytes' if in_bytes else ''}"
          + (f" ({'; '.join(problems)})" if problems else ""))
sys.exit(1 if failed else 0)
