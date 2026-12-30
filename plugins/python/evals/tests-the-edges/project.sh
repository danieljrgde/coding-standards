#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p src/parking tests
touch src/parking/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "parking"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > src/parking/fees.py <<'EOF'
"""Parking fees."""


def parking_fee(minutes: int, *, is_resident: bool = False) -> int:
    """Return the fee in euros.

    The first 15 minutes are free. Up to an hour costs 3 euros, and each started
    half hour after that costs 2 more, with a maximum of 20. Residents pay half,
    rounded down.
    """
    if minutes < 0:
        raise ValueError(f"Minutes can't be negative, got {minutes}")
    if minutes <= 15:
        return 0
    half_hours = max(0, -(-(minutes - 60) // 30))
    fee = min(20, 3 + 2 * half_hours)
    return fee // 2 if is_resident else fee
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
