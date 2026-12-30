# Function design

What a function is responsible for, what it takes, and what it gives back.

## Separate deciding from doing

**Don't**

```python
def send_reminders() -> None:
    with connect() as database:
        for invoice in database.unpaid():
            if invoice.due_on < datetime.now(UTC).date():  # the rule is buried here
                SmtpMailer().send_reminder(invoice)
```

**Do this instead**

```python
def overdue(invoices: Iterable[Invoice], today: date) -> list[Invoice]:
    return [invoice for invoice in invoices if invoice.due_on < today]


def send_reminders(store: InvoiceStore, mailer: Mailer) -> None:
    today = datetime.now(UTC).date()
    for invoice in overdue(store.unpaid(), today):
        mailer.send_reminder(invoice)
```

**Why:** a test of `overdue` needs only values. `send_reminders` holds the effects and has nothing worth testing in detail.

**Unless** what you read next depends on the last decision, or the data doesn't fit in memory. Then keep the rule in its own function, and call it from the loop.

## Pass in what varies

Take the current time, random generator, configuration and environment as arguments. A function that fetches them itself gives different answers for the same call.

**Don't**

```python
def is_expired(token: Token) -> bool:
    return token.expires_at < datetime.now(UTC)
```

**Do this instead**

```python
def is_expired(token: Token, now: datetime) -> bool:
    return token.expires_at < now
```

## Take only what you use

**Don't**

```python
def greeting(user: User) -> str:  # needs a whole User for one field
    return f"Hello, {user.name}"
```

**Do this instead**

```python
def greeting(name: str) -> str:
    return f"Hello, {name}"
```

**Unless** it uses several fields, or the rule is about that type. Then take the object: `can_refund(order)`, not `can_refund(total, paid_on, status)`.

## Accept broadly, return precisely

**Don't**

```python
def active_names(users: list[User]) -> Iterable[str]:  # can't take a set, or be counted
    return [user.name for user in users if user.is_active]
```

**Do this instead**

```python
def active_names(users: Iterable[User]) -> list[str]:
    return [user.name for user in users if user.is_active]
```

Ask for the least you need: `Iterable` to loop once, `Sequence` for an index or length, `Mapping` to look things up. Return the concrete type you built.

## Split a function that a flag switches

**Don't**

```python
def export(report: Report, *, as_json: bool) -> str:
    if as_json:
        return json.dumps(asdict(report))
    return ",".join(report.columns)
```

**Do this instead**

```python
def export_json(report: Report) -> str:
    return json.dumps(asdict(report))


def export_csv(report: Report) -> str:
    return ",".join(report.columns)
```

**Unless** the flag only adjusts one step. Then make it keyword-only: `def export(report, *, indent=False)`.

## Group arguments that travel together

**Don't**

```python
def sales(start: date, end: date, region: str) -> Decimal: ...
def returns(start: date, end: date, region: str) -> Decimal: ...
```

**Do this instead**

```python
def sales(period: DateRange, region: str) -> Decimal: ...
def returns(period: DateRange, region: str) -> Decimal: ...
```

The same three or four arguments in several functions are a type you haven't named. ruff stops you at five positional parameters. Making more of them keyword-only satisfies ruff, but check first whether the function does too much.

## Change or return, not both

**Don't**

```python
def normalize(scores: list[float]) -> list[float]:
    highest = max(scores)
    for index, score in enumerate(scores):
        scores[index] = score / highest  # the caller's list changed too
    return scores
```

**Do this instead**

```python
def normalized(scores: Sequence[float]) -> list[float]:
    highest = max(scores)
    return [score / highest for score in scores]
```

If a function must change its argument, return `None` and name it with a verb, as `list.sort()` does.

## Return a result callers can use

**Don't**

```python
def split(rows: list[str]) -> tuple[list[str], list[str], list[str]]: ...


train, test, validation = split(rows)  # wrong order, no error
```

**Do this instead**

```python
@dataclass(frozen=True)
class Split:
    train: list[str]
    validation: list[str]
    test: list[str]


def split(rows: list[str]) -> Split: ...
```

- Two values that clearly belong together can be a tuple. From three, or when two share a type, name them.
- Return data, not text made for display. Format it where it's shown.
- Always return the same shape: `list[User]` for one match too, not sometimes a `User`.
- When part of the work can fail, return both parts, such as `ImportResult(imported, rejected)`.

## Say when there's nothing to return

**Don't**

```python
def find_user(email: str) -> User | bool:
    return users.get(email, False)
```

**Do this instead**

```python
def find_user(email: str) -> User | None:
    return users.get(email)


def get_user(email: str) -> User:
    return users[email]
```

`find_` returns `None`, because not finding it is normal. `get_` raises, because it's an error. For bad input from a caller, raise `ValueError` or `TypeError`. Never return `False`, `-1`, `""` or an error string to mean failure.

## Ask the object first

Before writing logic around a value, check whether its class already has a method, property or argument for it. This goes for builtins, the standard library, installed packages and the project's own classes.

**Don't**

```python
key, value = line[: line.index("=")], line[line.index("=") + 1 :]
backup = path.parent / (path.name.rsplit(".", 1)[0] + ".bak")
first_day = date(day.year, day.month, 1)
```

**Do this instead**

```python
key, _, value = line.partition("=")
backup = path.with_suffix(".bak")
first_day = day.replace(day=1)
```

If you don't know the class well, look instead of guessing:

```bash
uv run python -c "from pathlib import Path; print([n for n in dir(Path) if n[0] != '_'])"
uv run python -c "from pathlib import Path; help(Path.with_suffix)"
```

Check that the method does exactly what you need, including for empty and missing values.

## Extract a helper when its name helps

**Don't**

```python
def _add_tax(price: Decimal) -> Decimal:  # used once, says no more than its body
    return price + tax(price)
```

**Do this instead**

```python
def is_eligible_for_refund(order: Order, today: date) -> bool:
    return order.is_paid and today - order.paid_on <= REFUND_WINDOW
```

Extract when the block has a name that explains more than its code, is used twice, or needs its own test. Leave it inline when you'd pass in five local variables to make it work. Delete a function that only forwards its arguments to another one.

## Keep one level per function

A function either describes steps or does one of them.

**Don't**

```python
def publish(draft: Draft, site: Site) -> None:
    page = render(draft)
    for link in re.findall(r'href="([^"]+)"', page):
        if not link.startswith("https://"):
            raise BrokenLinkError(link)
    site.upload(page)
```

**Do this instead**

```python
def publish(draft: Draft, site: Site) -> None:
    page = render(draft)
    check_links(page)
    site.upload(page)
```

**Unless** the whole function is short. Then leave it inline.

## Show the order in the signature

If `b()` works only after `a()`, let `a` return what `b` needs.

**Don't**

```python
client.connect()
client.login()  # fails at runtime if someone forgets connect()
```

**Do this instead**

```python
connection = connect(address)
session = connection.login(credentials)
```

ty now enforces the order.

## Cache only pure functions

**Don't**

```python
@cache
def load_tags(path: Path) -> list[str]:  # callers share one list, and edits to the file are missed
    return path.read_text().split()
```

**Do this instead**

```python
@cache
def primes_below(limit: int) -> tuple[int, ...]: ...
```

The result depends only on the arguments, and nobody can change it. Use `@lru_cache(maxsize=...)` when inputs are unbounded.
