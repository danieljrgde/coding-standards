#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p src/shop tests
touch src/shop/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "shop"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > src/shop/invoices.py <<'EOF'
"""Invoices."""

from datetime import date, timedelta


def due_date(issued_on: date, term_days: int = 30) -> date:
    return issued_on + timedelta(days=term_days)


def total(lines):
    result = 0
    for i in range(len(lines)):
        result = result + lines[i]["price"] * lines[i]["quantity"]
    return result
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
