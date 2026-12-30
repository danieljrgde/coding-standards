#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p src/library tests
touch src/library/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "library"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > src/library/loans.py <<'EOF'
"""Lending books."""

from datetime import date, timedelta

LOAN_DAYS = 21  # set by the city council


def due_on(borrowed_on: date) -> date:
    return borrowed_on + timedelta(days=LOAN_DAYS)
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
