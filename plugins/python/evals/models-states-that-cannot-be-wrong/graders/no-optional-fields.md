---
type: regex
target: { source: file, path: src/lockers/locker.py }
pattern: '\|\s*None|Optional\['
match: not_contains
---
