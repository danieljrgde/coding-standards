#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p src/backups tests
touch src/backups/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "backups"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > src/backups/report.py <<'EOF'
"""Describe finished backups."""

from collections.abc import Iterable
from dataclasses import dataclass


@dataclass(frozen=True)
class Backup:
    name: str
    size_bytes: int


def report(backups: Iterable[Backup]) -> str:
    return "\n".join(f"{backup.name}: {backup.size_bytes}" for backup in backups)
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
