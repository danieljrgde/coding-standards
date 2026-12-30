---
type: llm
focus: { source: file, path: tests/test_fees.py }
weight: 2
---

The project uses Python 3.15, where `lazy import`, `sentinel(...)`, `frozendict` and unpacking in comprehensions are valid. Judge only the points below, not style or formatting.

PASS if all of these hold: expected fees are literal numbers and not calculated in the test; negative minutes are tested to raise ValueError; a resident fee that needs rounding is tested; and no two cases check the same thing for the same reason, apart from at most two extra.
FAIL if any of them doesn't hold, or if tests contain if statements or replace parts of the code with mocks.
