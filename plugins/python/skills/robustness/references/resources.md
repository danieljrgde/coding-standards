# Resources

## Whoever opens it closes it

**Don't**

```python
def count_lines(path: Path) -> int:
    file = path.open()
    total = sum(1 for _ in file)
    file.close()  # skipped if reading fails
    return total
```

**Do this instead**

```python
def count_lines(path: Path) -> int:
    with path.open() as file:
        return sum(1 for _ in file)
```

A function that receives an open file or connection doesn't close it.

If an object keeps one open, make that object a context manager too, and let its creator use `with`. Don't rely on `__del__`, which may run late or never.

## Know what `with` does

**Don't**

```python
with sqlite3.connect(path) as connection:  # commits, but never closes
    connection.execute(query)
```

**Do this instead**

```python
with closing(sqlite3.connect(path)) as connection, connection:
    connection.execute(query)
```

| Object | At the end of `with` |
|---|---|
| `sqlite3.Connection` | Commits or rolls back, but doesn't close |
| `Lock` | Releases it |
| `ThreadPoolExecutor` | Waits for all tasks |
| `subprocess.Popen` | Waits for the process, without stopping it |
| `TemporaryDirectory` | Deletes everything inside |

Database drivers differ, so check yours.

## Undo what you set up, even after an error

**Don't**

```python
site.pause()
migrate(site)  # if this fails, the site stays down
site.resume()
```

**Do this instead**

```python
@contextmanager
def maintenance_mode(site: Site) -> Generator[None]:
    site.pause()
    try:
        yield
    finally:
        site.resume()


with maintenance_mode(site):
    migrate(site)
```

Set up just before `try`. Inside it, a failed setup would run the cleanup for something that never started. For changing folder, the standard library already has `contextlib.chdir`.

## Replace files in one step

**Don't**

```python
path.write_text(text)  # a crash here leaves half a file
```

**Do this instead**

```python
def write_atomically(path: Path, text: str) -> None:
    temporary = path.with_name(f"{path.name}.{uuid4().hex}.tmp")
    try:
        temporary.write_text(text)
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)
```

Readers see the old content or the new, never a mix. The unique name keeps two writers from sharing one temporary file. Keep it in the same folder, because replacing across disks fails.

**Unless** the file is disposable, such as a report you can generate again.

## Hold less

**Don't**

```python
for line in path.read_text().splitlines():  # the whole file in memory
    handle(line)
```

**Do this instead**

```python
with path.open() as file:
    for line in file:
        handle(line)
```

- Close things as soon as you're done. Don't keep a transaction or lock open during slow work.
- Reuse one client for many calls. Creating one per call wastes connections.
- Give every queue and cache a maximum size.
