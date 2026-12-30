# Determinism

A test gives the same answer every time, alone, in any order and on any machine.

## Pass in the time

**Don't**

```python
def test_trial_expires():
    account = Account(created_on=date(2026, 1, 1))
    assert is_expired(account)  # depends on the day you run it
```

**Do this instead**

```python
def test_trial_expires_after_30_days():
    account = Account(created_on=date(2026, 1, 1))

    assert not is_expired(account, today=date(2026, 1, 31))
    assert is_expired(account, today=date(2026, 2, 1))
```

## Wait for the event, not for a while

**Don't**

```python
worker.start()
time.sleep(2)  # slow when it works, flaky when it doesn't
assert worker.is_done
```

**Do this instead**

```python
worker.start()
assert worker.done.wait(timeout=5)  # a threading.Event
```

## Other sources of change

| Source of change | Fix |
|---|---|
| Randomness | Pass in `random.Random(7)`, or check a property that always holds |
| Generated IDs | Pass in the function that creates them, or don't compare them |
| The network | A fake. Keep the few real calls in tests with their own mark |
| Order of sets, folder listings, or rows without `ORDER BY` | Sort before comparing |
| Local time zone or language | Use explicit time zones and formats |
| State left by another test | Create it per test. Clear a module's `@cache` with `cache_clear()` |

## Fix a flaky test, don't retry it

**Don't**

```python
@pytest.mark.flaky(reruns=3)
def test_sync(): ...
```

**Do this instead**

1. Run it alone, then repeatedly, then after the test that ran before it.
2. If it fails alone, look for time, randomness or waiting. If it fails only with others, look for shared state.
3. Fix the cause. It may be a real bug in the code, such as a race.

If it can't be fixed now, tell the user, and let them decide whether to skip it.

## Check a rule that always holds

When many inputs should obey one rule, test the rule:

```python
@pytest.mark.parametrize("text", ["", "plain", "ünï 🎉", 'a "quoted" one'])
def test_decoding_an_encoded_text_returns_the_original(text):
    assert decode(encode(text)) == text
```

If the project has a property testing library, let it generate the inputs.

## Keep the suite fast

People skip slow tests. Find the slowest with `pytest --durations=10`. Mark those that need a service or take more than a second, register the mark, and make them easy to leave out.
