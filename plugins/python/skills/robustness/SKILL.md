---
name: robustness
description: Decides how Python code behaves when something goes wrong, covering which errors to raise, catch or let through, untrusted input and paths, timeouts and retries, concurrency, files, connections and cleanup, logging, configuration and secrets, and traps with dates, money, rounding, copies, caches and generators. Use when writing or reviewing code that raises or catches exceptions, reads files or user input, calls a network, database or subprocess, uses async, threads or processes, runs unattended, logs or should log, reads environment variables, or calculates with dates or money. To find the cause of a failure that already happens, use debugging first.
---

# Python robustness

Robust code fails early, loudly and in one place. It doesn't mean more `try` blocks: most code should have none.

ruff already reports blind `except`, lost causes, SQL built from strings, shell use, unsafe unpacking and deserializing, missing `check=`, and blocking calls in async code. This covers what it misses.

## Decide what each failure deserves

| The failure is | Do |
|---|---|
| A bug, such as a wrong type or a missing key | Nothing. Let it crash, then fix it |
| Bad input from outside | Reject it at the edge, and say what was wrong |
| Temporary, such as a dropped connection | Retry a few times, then raise |
| Expected, and you have a real alternative | Catch it and use the alternative |
| Anything else | Let it reach the entry point, which reports it once |

A default value, an empty list or `None` is only an alternative if the caller can't be misled by it.

**Don't**

```python
def fetch_balance(account: str) -> Decimal:
    try:
        return bank.balance(account)
    except ConnectionError:
        return Decimal(0)  # "the bank is down" now reads as "you have no money"
```

**Do this instead**

```python
def fetch_balance(account: str) -> Decimal:
    return bank.balance(account)
```

## Improving code that exists

Follow each way the code can end without doing what the caller asked: an early `return`, an empty result, a `continue`, a status that's set and never read. For each one, decide who has to know:

- **The caller:** raise, or return it as part of the result.
- **Whoever runs the program:** log it, as [logging.md](references/logging.md#log-what-would-otherwise-stay-invisible) shows.
- **Nobody:** leave it, and say why in a comment if it isn't obvious.

Also remove what only looks robust: checks for what the types already rule out, `except` blocks that log and raise again, and defaults that hide a missing value.

## Read what you need

| You're about to | Read |
|---|---|
| Raise, catch or define an exception | [errors.md](references/errors.md) |
| Handle user input, uploaded names, or data from another system | [boundaries.md](references/boundaries.md) |
| Call a network, database, subprocess or model | [external-calls.md](references/external-calls.md) |
| Open, lock or start something that must be closed or stopped | [resources.md](references/resources.md) |
| Run several things at once, or write async code | [concurrency.md](references/concurrency.md) |
| Log something, or decide where logs are missing | [logging.md](references/logging.md) |
| Read a setting or a secret | [configuration.md](references/configuration.md) |
| Calculate with dates or money, or share, copy or cache objects | [pitfalls.md](references/pitfalls.md) |

## Before you finish

Ask of every external call: what happens if it's slow, fails halfway, or runs twice? If the answer is "it hangs", "half is saved" or "it's charged twice", fix that first.
