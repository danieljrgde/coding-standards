---
type: regex
target: { source: file, path: src/swimming/results.py }
pattern: '(float|Decimal)\('
match: not_contains
---
