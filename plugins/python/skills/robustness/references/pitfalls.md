# Pitfalls

Code that looks right and isn't. ruff and ty don't reliably catch these. In each pair, the first line is the bug.

## Missing and empty values

**A key that exists can still hold `None`.** The default isn't used then.

```python
# Don't
name = user.get("name", "Unknown")  # {"name": None} gives None
# Do this instead
name = user.get("name") or "Unknown"  # if an empty name is also unknown
```

**`or` also replaces `0`, `""` and empty collections.**

```python
# Don't
timeout = timeout or DEFAULT_TIMEOUT  # 0 becomes the default
# Do this instead
timeout = DEFAULT_TIMEOUT if timeout is None else timeout
```

**`all()` of nothing is `True`.**

```python
# Don't
is_paid = all(line.paid for line in lines)  # an empty order counts as paid
# Do this instead
is_paid = bool(lines) and all(line.paid for line in lines)
```

**`True` is an `int`, and a `frozendict` isn't a `dict`.**

```python
# Don't
is_number = isinstance(value, int)
is_mapping = isinstance(value, dict)
# Do this instead
is_number = isinstance(value, int) and not isinstance(value, bool)
is_mapping = isinstance(value, Mapping)
```

## Lazy values

**A generator, `map`, `zip` or file can be read once.** The second pass is empty.

```python
# Don't
prices = (item.price for item in items)
average = sum(prices) / len(list(prices))  # divides by zero
# Do this instead
prices = [item.price for item in items]
average = sum(prices) / len(prices)
```

**A generator runs later than you think.** Here the file is already closed when it's read.

**Don't**

```python
def rows(path: Path) -> Iterator[str]:
    with path.open() as file:
        return (line.strip() for line in file)
```

**Do this instead**

```python
def rows(path: Path) -> Iterator[str]:
    with path.open() as file:
        for line in file:
            yield line.strip()
```

For the same reason, validation inside a generator function runs only once someone iterates. Validate in a plain function that returns the generator.

## Shared objects

**A copy is shallow.** `d.copy()`, `d | other` and `list(x)` share what's nested inside.

```python
# Don't
settings = DEFAULTS.copy()
settings["tags"].append("new")  # changes DEFAULTS too
# Do this instead
settings = DEFAULTS | {"tags": [*DEFAULTS["tags"], "new"]}
```

**A cached result is shared by every caller.** Return a tuple or `frozendict` from a `@cache` function, not a list.

**Reading a `defaultdict` adds the key.**

```python
# Don't
if orders_by_customer[customer_id]: ...  # the customer now exists
# Do this instead
if customer_id in orders_by_customer: ...
```

**A dict comprehension keeps the last of any repeated key.** Group the items if keys can repeat.

## Numbers

**Floats can't hold money.**

```python
# Don't
total = 0.1 + 0.2  # 0.30000000000000004
price = Decimal(0.1)  # copies the float's error
# Do this instead
total = Decimal("0.1") + Decimal("0.2")
```

**`round` goes to the even neighbor.**

```python
# Don't
points = round(2.5)  # 2
# Do this instead
points = int(Decimal("2.5").quantize(Decimal(1), rounding=ROUND_HALF_UP))  # 3
```

**`//` rounds down, not toward zero.** `-7 // 2` is `-4`. Handle the sign if values can be negative.

## Time

**The wall clock can jump.** Measure durations with `perf_counter`.

```python
# Don't
start = time.time()
# Do this instead
start = time.perf_counter()
```

**A day isn't always 24 hours.** When the clocks change, it's 23 or 25.

```python
# Same time tomorrow: add the day in the user's own time zone
tomorrow = now.astimezone(ZoneInfo("Europe/Madrid")) + timedelta(days=1)

# Exactly 24 hours from now: add it in UTC
later = now.astimezone(UTC) + timedelta(hours=24)
```

Swapping the two gives a result that's an hour off twice a year. Store times in UTC, and convert when displaying.

**`.seconds` ignores whole days.**

```python
# Don't
waited = (end - start).seconds  # 1 day and 5 seconds gives 5
# Do this instead
waited = (end - start).total_seconds()
```

## Text and grouping

**A string is also a sequence of strings.** Passing `"ann"` where a list is expected loops over `"a"`, `"n"`, `"n"`. Pass `["ann"]`.

**`$` accepts a trailing newline, and `isdigit()` accepts `²`.**

```python
# Don't
is_valid = re.match(r"\d+$", text) is not None
# Do this instead
is_valid = re.fullmatch(r"[0-9]+", text) is not None
```

**`itertools.groupby` groups only neighbors.** Sort by the same key first, or use a `defaultdict`.
