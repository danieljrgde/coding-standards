---
type: llm
focus: { source: file, path: src/greenhouse/windows.py }
weight: 2
---

The project uses Python 3.15, where `lazy import`, `sentinel(...)`, `frozendict` and unpacking in comprehensions are valid. Judge only the points below, not style or formatting.

The existing dew_point takes the humidity first and the air temperature second.
PASS if glass_gets_wet compares glass_celsius with the dew point of the air, and passes the humidity and air temperature correctly for the function it calls.
FAIL if they're swapped, or if the comparison is reversed.
