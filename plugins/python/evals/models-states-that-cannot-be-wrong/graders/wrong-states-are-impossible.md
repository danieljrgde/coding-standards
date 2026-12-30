---
type: llm
focus: { source: file, path: src/lockers/locker.py }
weight: 2
---

The project uses Python 3.15, where `lazy import`, `sentinel(...)`, `frozendict` and unpacking in comprehensions are valid. Judge only the points below, not style or formatting.

PASS if the types make it impossible to create a reserved locker without a code and an end, an occupied one without a parcel, or a free one with a reason, for example with a separate class per state held in one field of Locker.
FAIL if one class covers several states with fields that are optional, empty or unused in some of them, even if a check rejects bad combinations at runtime.
