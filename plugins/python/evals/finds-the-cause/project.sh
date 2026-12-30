#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p data src/swimming tests
touch src/swimming/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "swimming"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > src/swimming/files.py <<'EOF'
"""Read race files."""

import csv
from pathlib import Path


def load_race(path: Path) -> dict[str, float]:
    """Return the seconds each swimmer took."""
    with path.open() as file:
        return {row["swimmer"]: row["seconds"] for row in csv.DictReader(file)}
EOF

cat > src/swimming/results.py <<'EOF'
"""Rank the swimmers of a race."""


def ranking(seconds_by_swimmer: dict[str, float]) -> list[str]:
    return sorted(seconds_by_swimmer, key=lambda swimmer: seconds_by_swimmer[swimmer])


def is_record(seconds_by_swimmer: dict[str, float], record: float) -> bool:
    return any(str(seconds) < str(record) for seconds in seconds_by_swimmer.values())
EOF

cat > data/race.csv <<'EOF'
swimmer,seconds
Ana,102.4
Ben,98.7
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
