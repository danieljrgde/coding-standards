# Finding causes

## Look at values, not at code

Reading code shows what it should do. Print what it does.

**Don't**

```python
print("here")
print(order_id)  # 42, or "42"?
```

**Do this instead**

```python
print(f"{order_id=} {type(order_id)=} {len(rows)=}")
```

`=` prints the name and uses `repr`, so strings, spaces and `None` show. To see the values where it crashes:

```bash
uv run python -m pdb -c continue -c where -c 'p order' -c quit script.py < /dev/null
uv run pytest tests/test_orders.py -x --showlocals
```

Give pdb every command in advance and close its input, as above. A prompt that waits for you to type never returns.

## Check what you're really running

When a change has no effect, or an error makes no sense, check these first:

| Check | How |
|---|---|
| The right interpreter | `uv run python -c "import sys; print(sys.version, sys.executable)"` |
| The right copy of a module | `uv run python -c "import shop; print(shop.__file__)"` |
| The version of a package | `uv pip show httpx` |
| The settings in use | Print them at startup, without secrets |

## Halve it

| It broke | Halve |
|---|---|
| With one large input | The input, until the smallest one that still fails |
| Somewhere in a pipeline | The steps: check the value in the middle, then in the wrong half |
| Since some change | The history, with `git bisect run uv run pytest tests/test_orders.py` |
| On one machine only | The differences: version, environment, data, time zone, language |

`git bisect` checks out old commits, so commit or stash your work first, and run `git bisect reset` afterwards.

## See where it hangs

Look at the stack of the running process instead of guessing. Attaching may need `sudo`, so ask first.

| Python | Command |
|---|---|
| 3.15 and later | `python -m profiling.sampling dump PID` |
| 3.14 and later, for asyncio | `python -m asyncio pstree PID` |
| Older | `uvx py-spy dump --pid PID` |

If you can start it again, this prints every thread's stack after 10 seconds, on any version:

```python
faulthandler.dump_traceback_later(10)
```

Usual causes are a call without a timeout, two locks taken in opposite order, a queue nobody reads, and a subprocess whose output nobody reads.

## Catch a failure that comes and goes

Make it frequent before you fix it. Otherwise you can't tell a fix from luck.

1. **Repeat it** in a loop, and count: 7 failures in 200 runs.
2. **Raise the odds:** more threads or tasks, a short `sleep` between the check and the change you suspect, slower replies from a fake.
3. **Fix it, then run it as often again.** With 7 in 200 before, 20 clean runs prove nothing.

If it happens only in production, add a log line that would tell your two best explanations apart, and wait for the next one.

## Find a leak

**Memory:** compare two moments, after the program has warmed up.

```python
tracemalloc.start()
run_once()
before = tracemalloc.take_snapshot()
run_many()
for change in tracemalloc.take_snapshot().compare_to(before, "lineno")[:10]:
    print(change)
```

Look for a cache without a limit, a list at the top of a module, or a callback that's never removed.

**Files and connections:** `uv run python -X dev script.py` warns about each one that was never closed.
