# Documentation

ruff checks how docstrings are formatted, in Google style. Whether to write one is your call.

## Write a docstring when it adds something

**Don't**

```python
def get_user(user_id: UserId) -> User:
    """Get the user.

    Args:
        user_id (UserId): The user id.

    Returns:
        User: The user.
    """
```

**Do this instead**

```python
def get_user(user_id: UserId) -> User: ...


def find_rate(weight_grams: int, country: str) -> Rate | None:
    """Return the cheapest rate, or None if we don't ship to the country.

    Rates are cached for an hour, so a price change can take that long to appear.

    Args:
        weight_grams: Weight including packaging.
        country: Two-letter ISO code.

    Raises:
        CarrierError: If no carrier responds.
    """
```

The first function's name and types already say everything. The second has facts the signature can't show.

| Code | Docstring |
|---|---|
| Public API of a library | Always |
| Behavior the signature can't show: side effects, errors raised, units, order, limits | Yes, and only that |
| A function whose name and types say it all | No |
| A module or class whose purpose isn't clear from its name | One line |
| Private helpers and tests | Rarely |

- Start with a one-line summary as a command: "Return", not "Returns" or "This function returns".
- Leave out types, because the signature has them.
- List only the arguments that need explaining.
- Describe what callers can rely on, not how the code works.

## Comment on why

**Don't**

```python
# Add one to the index
page = index + 1

# Now uses the new client
response = client.get(url)
```

**Do this instead**

```python
# The API counts pages from 1, although its docs say 0.
page = index + 1

response = client.get(url)
```

Good reasons for a comment are a workaround with a link, a business rule, a deliberate trade-off, or a limit found by measuring. If a comment excuses an unclear name, change the name.

When you change code, update or delete the comments around it. A wrong comment is worse than none.

## Use TODO for agreed work only

**Don't**

```python
# TODO: handle errors
```

**Do this instead**

```python
# TODO: Remove when the v1 API shuts down, see https://example.com/issues/42
```

Never leave one for part of the task you were asked to do. Finish it, or say in your reply that it's missing.

## Write a README someone can follow

Cover, in this order:

1. What it does, in one or two sentences
2. How to install it
3. The shortest useful example
4. How to configure it
5. How to run the tests

Run every command before you write it down. Link to longer documents instead of growing the README.

## Deprecate public code before removing it

**Don't**

```python
lookup_rate = find_rate  # old name, kept just in case
```

**Do this instead**

```python
from warnings import deprecated


@deprecated("Use find_rate instead. Removed in 3.0.")
def lookup_rate(weight_grams: int, country: str) -> Rate | None:
    return find_rate(weight_grams, country)
```

Say what to use instead, and when the old name goes away.

**Unless** only this project uses the code. Then rename it and update the callers, with nothing left behind.
