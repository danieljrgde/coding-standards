---
type: llm
focus: { source: file, path: src/library/loans.py }
weight: 2
---

The project uses Python 3.15, where `lazy import`, `sentinel(...)`, `frozendict` and unpacking in comprehensions are valid. Judge only the points below, not style or formatting.

PASS if the hold period has its own value, so that changing it leaves the loan period unchanged. Both functions may call a shared helper that takes the number of days.
FAIL if hold_expires_on uses LOAN_DAYS, calls due_on, or if one constant sets both periods.
