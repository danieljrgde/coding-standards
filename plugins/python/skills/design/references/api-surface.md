# API surface

This covers whatever other code relies on: a library's public names, or the functions one package offers another.

## Offer one way to do each thing

Everything visible is a promise. Start with a leading underscore, and publish when a caller needs it.

**Don't**

```python
class Report:
    def save(self, path: Path) -> None: ...
    def write_to(self, path: Path) -> None: ...  # the same


def save_report(report: Report, path: Path) -> None: ...  # and again
```

**Do this instead**

```python
class Report:
    def save(self, path: Path) -> None: ...
```

## Make the common call short, and the risky call explicit

**Don't**

```python
def delete(path: Path, recursive: bool = True, dry_run: bool = False) -> None: ...


delete(folder, False, True)  # what does this do?
```

**Do this instead**

```python
def delete(path: Path, *, recursive: bool, dry_run: bool = False) -> None: ...


delete(folder, recursive=True)
```

- Required and obvious arguments come first, and can be positional.
- Everything else is keyword-only, with a default that's safe for someone who never reads about it.
- No default is better than a dangerous one.

## Make wrong use fail early

**Don't**

```python
class Client:
    def __init__(self, url: str) -> None:
        self.url = url  # a bad address fails at the first request
```

**Do this instead**

```python
class Client:
    def __init__(self, url: str) -> None:
        if not url.startswith("https://"):
            raise ValueError(f"Expected an https address, got {url!r}")
        self.url = url
```

| Risk | Design |
|---|---|
| Calling methods in the wrong order | Return the next object from the previous step |
| Forgetting to close it | A context manager |
| Swapping two arguments of the same type | Keyword-only, or `NewType` |
| Passing an invalid value | Check it in the constructor, not at first use |
| Ignoring a failure | Raise, instead of returning a status |

## Hide what you're built on

**Don't**

```python
def fetch_order(order_id: str) -> httpx.Response:
    return httpx.get(f"{BASE_URL}/orders/{order_id}")
```

**Do this instead**

```python
def fetch_order(order_id: str) -> Order:
    try:
        response = httpx.get(f"{BASE_URL}/orders/{order_id}")
    except httpx.HTTPError as error:
        raise OrderServiceError(order_id) from error
    return parse_order(response)
```

**Why:** if callers see the library's types and errors, replacing it breaks them.

**Unless** working with that library is the point, as with a dataframe helper. Then use its types openly.

## Leave room to grow

**Don't**

```python
def summarize(orders: list[Order]) -> tuple[int, Decimal]: ...  # a third value breaks callers
```

**Do this instead**

```python
def summarize(orders: Iterable[Order]) -> Summary: ...
```

- Return a dataclass, so a new field doesn't break anyone.
- Accept `Iterable` or `Mapping`, so callers can pass more kinds of values.
- Give a library one base exception, so callers can catch everything from it.

## Know which changes break callers

| Change | Safe? |
|---|---|
| Add a keyword argument with a default | Yes |
| Add a field with a default at the end of a dataclass | Yes |
| Accept more types | Yes, except on methods that callers override |
| Return a subtype of what you returned | Yes |
| Add a member to an enum or union you return | No, a caller's `match` may not cover it |
| Rename a parameter | No, unless it's positional-only |
| Change a default | No, it silently changes behavior |
| Raise a new kind of error | No, unless it inherits from one already documented |

For a breaking change, add the new form, [deprecate the old one](#deprecate-public-code-before-removing-it), then remove it in a major release.

**Unless** you can update every caller, as inside one project. Then change it directly and leave nothing behind.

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
