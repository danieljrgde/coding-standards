#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p src/tides tests
touch src/tides/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "tides"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > ruff.toml <<'EOF'
[lint]
select = ["BLE", "E", "F", "S"]
EOF

cat > src/tides/stations.py <<'EOF'
"""Read tide stations."""

import json
from pathlib import Path


def load_station(path: Path) -> dict | None:
    """Return the station, or None if it has no file yet."""
    try:
        return json.loads(path.read_text())
    except Exception:
        return None


def load_all(folder: Path, names: list[str]) -> list[dict]:
    stations = []
    for name in names:
        try:
            station = load_station(folder / f"{name}.json")
            if station:
                stations.append(station)
        except Exception:
            pass
    return stations
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
