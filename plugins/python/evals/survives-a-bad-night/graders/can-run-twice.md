---
type: llm
focus: { source: file, path: src/tides/history.py }
weight: 2
---

The project uses Python 3.15, where `lazy import`, `sentinel(...)`, `frozendict` and unpacking in comprehensions are valid. Judge only the points below, not style or formatting.

PASS if running it twice for the same date leaves one entry for that date.
FAIL if a second run adds a duplicate.
