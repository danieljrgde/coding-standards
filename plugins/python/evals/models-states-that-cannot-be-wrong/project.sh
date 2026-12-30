#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p src/lockers tests
touch src/lockers/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "lockers"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > src/lockers/locker.py <<'EOF'
"""Parcel lockers."""

from dataclasses import dataclass


@dataclass
class Locker:
    number: int
    width_cm: int
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
