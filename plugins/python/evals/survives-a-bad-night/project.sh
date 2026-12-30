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

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
