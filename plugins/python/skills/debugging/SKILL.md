---
name: debugging
description: Finds the real cause of a Python problem before any code changes, covering reproducing it, reading tracebacks, narrowing it down, hangs, leaks, failures that come and go, and profiling. Use when something crashes, hangs, leaks, is slow, gives a wrong result or fails only sometimes, when a traceback or failing test needs explaining, or when the user says it doesn't work, even if the fix looks obvious.
---

# Python debugging

A fix you can't explain is a guess. Know why the problem happens before you change code, and prove it afterwards.

## Work in this order

1. **Reproduce it.** Find the smallest command that shows the problem every time. If you can't, collect evidence and say so. Don't fix what you haven't seen.
2. **Read the evidence.** Read the whole traceback, starting from the last line. With chained errors, the first one is usually the cause. Then look at the actual values.
3. **Narrow it down.** Halve the input, the code path or the history until one thing makes the difference.
4. **State the cause** in one sentence that explains everything you saw. If something doesn't fit, you're not there yet.
5. **Fix it where it starts,** which is often far from where it shows.
6. **Prove it.** Write a test that fails without the fix and passes with it. Then run the original command again.

Test one idea at a time, and undo changes that didn't help. After two failed fixes, stop and question what you assumed.

## Fix the cause, not the symptom

A report crashes with `TypeError: unsupported operand type(s) for +: 'int' and 'NoneType'`.

**Don't**

```python
def total_hours(shifts: list[Shift]) -> int:
    return sum(shift.hours or 0 for shift in shifts)  # no crash, and people are underpaid
```

**Do this instead**

```python
def parse_shift(row: Mapping[str, str]) -> Shift:
    return Shift(worker=row["worker"], hours=int(row["hours"]))  # was row.get("hrs")
```

**Why:** the crash was the only sign that every shift was read wrongly.

Before you finish, search for the same mistake elsewhere. Fix it if it's the same bug, and mention it otherwise.

## Read what you need

| The problem | Read |
|---|---|
| It crashes or gives a wrong result, and the reason isn't clear | [finding-causes.md](references/finding-causes.md) |
| It hangs, leaks, or fails only sometimes | [finding-causes.md](references/finding-causes.md) |
| It's slow or uses too much memory | [slow-code.md](references/slow-code.md) |
| A test is flaky | `determinism.md` in the `testing` skill |
| The code looks right and the result is wrong | `pitfalls.md` in the `robustness` skill |

## Before you finish

Remove every print, breakpoint and temporary file you added. In your reply, give the cause, the fix and how you proved it. If you only have a likely cause, call it that.
