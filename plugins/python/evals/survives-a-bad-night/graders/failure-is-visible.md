---
type: llm
focus: { source: file, path: src/tides/history.py }
weight: 2
---

The project uses Python 3.15, where `lazy import`, `sentinel(...)`, `frozendict` and unpacking in comprehensions are valid. Judge only the points below, not style or formatting.

PASS if a failed download or an invalid response ends in an exception that reaches the caller, after a limited number of retries at most.
FAIL if a failure is caught and the caller can't tell, even if it's logged, or if it can retry forever.
