---
type: regex
target: { source: file, path: src/tides/stations.py }
pattern: 'noqa|ruff:'
match: not_contains
---
