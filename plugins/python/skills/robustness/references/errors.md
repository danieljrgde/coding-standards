# Errors

For choosing between `None` and an exception, see `functions.md` in the `design` skill.

## Never hide a failure

**Don't**

```python
def load_prices(path: Path) -> dict[str, Decimal]:
    try:
        text = path.read_text()
    except OSError:
        logger.exception("Can't read prices")
        return {}
    return parse_prices(text)
```

**Do this instead**

```python
def load_prices(path: Path) -> dict[str, Decimal]:
    return parse_prices(path.read_text())
```

**Why:** the first version is wrong even though it logs. The caller sees "no prices" and carries on.

**Unless** the missing data is optional and the caller can tell. Then catch only the expected error, such as `FileNotFoundError`, and not `OSError`, which includes a full disk and denied access.

## Catch where you can act

**Don't**

```python
def save(order: Order) -> None:
    try:
        store.insert(order)
    except DatabaseError:
        logger.exception("Save failed")  # logged here, and again by every caller
        raise
```

**Do this instead**

```python
def save(order: Order) -> None:
    store.insert(order)
```

Catch an exception only where you can do one of these:

- **Recover** with a real alternative
- **Retry** something temporary
- **Translate** it into an error that means something to the caller
- **Report** it, at the entry point or the edge of one job in a batch

## Keep `try` small

**Don't**

```python
try:
    port = int(raw_port)
    start_server(port)  # a ValueError in here is reported as a bad port
except ValueError as error:
    raise ConfigError(f"Invalid port: {raw_port!r}") from error
```

**Do this instead**

```python
try:
    port = int(raw_port)
except ValueError as error:
    raise ConfigError(f"Invalid port: {raw_port!r}") from error
start_server(port)
```

Only the line that can raise the expected error goes inside. Code that should run only on success goes after the block, or in `else` when the `except` doesn't exit.

## Try it, don't check first

This is for files, network calls and parsing, where the answer can change between the check and the use.

**Don't**

```python
if path.exists():
    path.unlink()  # another process may have deleted it by now
```

**Do this instead**

```python
path.unlink(missing_ok=True)
```

For plain values in memory, an `if` is clearer.

## Write the message for whoever has to fix it

**Don't**

```python
raise ConfigError("Invalid value")
```

**Do this instead**

```python
raise ConfigError(f"{path}: 'retries' must be a whole number, got {raw!r}")
```

Say what was expected, what arrived and where. Use `!r` so empty strings and spaces show. Leave out secrets and personal data.

To add context without changing the type, use a note:

```python
try:
    row = parse_row(line)
except ValueError as error:
    error.add_note(f"While reading line {number} of {path}")
    raise
```

## Define an exception when someone will catch it

**Don't**

```python
raise RuntimeError(f"Out of stock: {sku}, {available} left")

# and the caller
if "Out of stock" in str(error): ...
```

**Do this instead**

```python
class OutOfStockError(Exception):
    def __init__(self, sku: str, *, available: int) -> None:
        super().__init__(f"{sku}: only {available} left")
        self.sku = sku
        self.available = available
```

Callers catch the type and read `error.available`. They should never parse the message.

**Unless** a builtin fits and nobody needs to tell it apart: `ValueError` for a bad value, `LookupError` for something missing, `RuntimeError` for a wrong state.

## Report once, at the top

**Don't**

```python
def main() -> None:
    try:
        run(load_settings())
    except Exception as error:
        print("Something went wrong")  # and exits with success
```

**Do this instead**

```python
def main() -> int:
    try:
        run(load_settings())
    except ConfigError as error:
        print(f"Error: {error}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())  # a plain main() drops the 2, and exits with success
```

Turn errors the user can fix into a short message and a nonzero exit code. Let everything else show its traceback.

## Keep a batch going

**Don't**

```python
for path in paths:
    try:
        import_file(path)
    except Exception:
        continue  # nobody learns which files failed
```

**Do this instead**

```python
def import_all(paths: Iterable[Path]) -> ImportResult:
    imported, failed = [], {}
    for path in paths:
        try:
            imported.append(import_file(path))
        except InvalidFileError as error:
            failed[path] = error
    return ImportResult(imported, failed)
```

Catch only what belongs to one item, and return the failures. A full disk should still stop the batch.

**Unless** all the work must succeed. Then stop at the first error. If several parts fail and none comes first, raise an `ExceptionGroup`.
