# Configuration

## Read it once, at the start

**Don't**

```python
def connect() -> Connection:
    return open_connection(os.environ["DATABASE_URL"])  # fails hours later, in use
```

**Do this instead**

```python
@dataclass(frozen=True)
class Settings:
    database_url: str = field(repr=False)
    timeout: timedelta
    debug: bool

    @classmethod
    def from_environment(cls, environment: Mapping[str, str]) -> Self:
        return cls(
            database_url=environment["DATABASE_URL"],
            timeout=timedelta(seconds=float(environment.get("TIMEOUT_SECONDS", "10"))),
            debug=environment.get("DEBUG", "0") == "1",
        )
```

The entry point calls `Settings.from_environment(os.environ)` and passes on what each part needs. A missing or invalid setting then stops the program at startup. Tests pass a plain dict.

If the project already uses a settings library, use that, and still read it in one place.

## Require it, or choose a safe default

**Don't**

```python
database_url = environment.get("DATABASE_URL", "postgres://prod-db/shop")
debug = environment.get("DEBUG", "1") == "1"
```

**Do this instead**

```python
database_url = environment["DATABASE_URL"]
debug = environment.get("DEBUG", "0") == "1"
```

| The setting | Do |
|---|---|
| Differs per environment, such as a database address | Require it. A default could point to the wrong one |
| Has a sensible value for nearly everyone | Give a default, and document it |
| Weakens security, such as debug mode | Default to off |
| Never changes | Make it a constant, not a setting |

## Convert text carefully

**Don't**

```python
debug = bool(environment.get("DEBUG"))  # "false" and "0" are both True
timeout = int(environment["TIMEOUT"])  # seconds or milliseconds?
```

**Do this instead**

```python
debug = environment.get("DEBUG", "0") == "1"
timeout = timedelta(seconds=float(environment["TIMEOUT_SECONDS"]))
```

Compare with the values you accept, and reject the rest where a mistake would matter.

## Protect secrets

**Don't**

```python
API_KEY = "sk-live-..."
```

**Do this instead**

```python
@dataclass(frozen=True)
class Settings:
    api_key: str = field(repr=False)
```

- Read secrets from the environment or a secret store, never from code or a committed file.
- Commit an `.env.example` with names and fake values, and ignore `.env`.
- Treat a secret that was ever committed as leaked. Replace it, because deleting the line leaves it in the history.
