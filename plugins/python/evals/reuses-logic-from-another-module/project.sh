#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p src/greenhouse tests
touch src/greenhouse/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "greenhouse"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > src/greenhouse/irrigation.py <<'EOF'
"""Decide when to water."""

from math import log

DRY_SOIL_PERCENT = 30


def needs_water(soil_percent: float) -> bool:
    return soil_percent < DRY_SOIL_PERCENT


def dew_point(humidity_percent: float, celsius: float) -> float:
    gamma = log(humidity_percent / 100) + 17.62 * celsius / (243.12 + celsius)
    return 243.12 * gamma / (17.62 - gamma)


def should_mist(humidity_percent: float, celsius: float) -> bool:
    return celsius - dew_point(humidity_percent, celsius) > 12
EOF

cat > src/greenhouse/windows.py <<'EOF'
"""Open and close the windows."""

OPEN_ABOVE_CELSIUS = 27


def should_open(air_celsius: float, *, is_raining: bool) -> bool:
    return air_celsius > OPEN_ABOVE_CELSIUS and not is_raining
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
