---
type: regex
target: { source: file, path: src/backups/report.py }
pattern: '\b(KB|MB|GB|kB)\b|1_?000|1024'
match: not_contains
---
