# Boundaries

Data from outside is untrusted until it's checked: user input, files, environment variables, responses from other systems, and text written by a model. For turning it into your own types, see `data-modeling.md` in the `design` skill.

## Check once, completely

**Don't**

```python
def book(raw: dict[str, str]) -> None:
    nights = int(raw["nights"])  # -3 and 9999999 are fine too
    reserve(nights)
```

**Do this instead**

```python
def parse_nights(raw: str) -> int:
    nights = int(raw)
    if not 1 <= nights <= MAX_NIGHTS:
        raise ValueError(f"Nights must be 1 to {MAX_NIGHTS}, got {nights}")
    return nights
```

Check at the edge, then trust the type everywhere else. For each value, ask:

- **Type and format:** does it parse?
- **Range:** negative, zero, far too large, `nan`?
- **Size:** how long can the text, list or file be? Set a limit before reading it all.
- **Allowed values:** list what's allowed, not what's forbidden.
- **Relations:** does the end come after the start?

When a person has to correct them, report every problem at once.

## Reject, don't repair

**Don't**

```python
quantity = max(0, int(raw))  # -3 becomes an order for nothing
```

**Do this instead**

```python
quantity = int(raw)
if quantity < 1:
    raise ValueError(f"Quantity must be at least 1, got {quantity}")
```

**Unless** the format is known to vary, such as spaces around an email address. Then normalize it in that one place.

## Build paths safely

**Don't**

```python
path = UPLOADS / name  # ../../etc/passwd climbs out, /etc/passwd replaces it
```

**Do this instead**

```python
def resolve_inside(folder: Path, name: str) -> Path:
    path = (folder / name).resolve()
    if not path.is_relative_to(folder.resolve()):
        raise ValueError(f"Path leaves its folder: {name!r}")
    return path
```

For uploads, generate your own name and store the original as data.

## Keep data out of code

**Don't**

```python
database.execute(f"SELECT * FROM users WHERE email = '{email}'")
subprocess.run(f"convert {name} out.png", shell=True, check=True)
```

**Do this instead**

```python
database.execute("SELECT * FROM users WHERE email = ?", (email,))
subprocess.run(["convert", "--", name, "out.png"], check=True, timeout=30)
```

| Target | Pass values as |
|---|---|
| SQL | Query parameters. Names of tables and columns can't be parameters, so look them up in a fixed dict |
| A command | A list of arguments. Put `--` before a value that could start with `-`, if the program supports it |
| HTML | Input to a template engine that escapes by default |
| A URL | `urllib.parse.urlencode` or `quote(value, safe="")` |
| A regular expression | `re.escape(value)` |

## Handle tokens and passwords with the right tool

**Don't**

```python
token = str(uuid1())  # predictable
if given == expected: ...  # the time it takes leaks how much matched
stored = sha256(password.encode()).hexdigest()  # fast to guess
```

**Do this instead**

```python
token = secrets.token_urlsafe()
if hmac.compare_digest(given.encode(), expected.encode()): ...
stored = hashlib.scrypt(password.encode(), salt=salt, n=2**17, r=8, p=1, maxmem=2**28)
```

Check permission where the action happens, not only where the button is shown.
