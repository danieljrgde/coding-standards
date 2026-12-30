# Typing

ruff requires annotations and ty checks them. This is about choosing types that are useful and true.

## Don't let `Any` travel

`Any` switches checking off for everything it touches.

**Don't**

```python
def load_config(path: Path) -> Any:
    return json.loads(path.read_text())
```

**Do this instead**

```python
def load_config(path: Path) -> Config:
    raw = json.loads(path.read_text())
    return Config(name=str(raw["name"]), retries=int(raw["retries"]))
```

Convert it to a real type in the function where it appears. If a value truly could be anything and you only pass it on or print it, use `object`, because ty then checks every use.

## Return one type

**Don't**

```python
def tags(post: Post) -> str | list[str] | None: ...  # every caller has to check
```

**Do this instead**

```python
def tags(post: Post) -> list[str]: ...
```

Split the function, or always return the general form. Use `@overload` only when an existing API must keep such a signature.

## Use a type parameter only to link things

**Don't**

```python
def show[T](value: T) -> None:  # appears once, links nothing
    print(value)
```

**Do this instead**

```python
def show(value: object) -> None:
    print(value)


def first[T](items: Sequence[T]) -> T:  # links what goes in to what comes out
    return items[0]
```

## Keep types through a decorator

**Don't**

```python
def logged(function: Callable[..., Any]) -> Callable[..., Any]: ...
```

**Do this instead**

```python
def logged[**P, R](function: Callable[P, R]) -> Callable[P, R]:
    @wraps(function)
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        logger.info("Calling %r", function)
        return function(*args, **kwargs)

    return wrapper
```

With the first version, every decorated function loses its checking.

## Tell ty what you know

**Don't**

```python
user = cast(User, find_user(email))
assert user is not None  # disappears under python -O
```

**Do this instead**

```python
user = find_user(email)
if user is None:
    raise UnknownUserError(email)
```

Take the first that works:

1. **Restructure,** so the question doesn't come up. Often a separate type or an early return is enough.
2. **Narrow** with `is None`, `isinstance` or `match`.
3. **Write a check** that returns `TypeIs[...]`, if you need the same test in several places.
4. **`cast`,** with a comment on why it's true. Nothing verifies it.
5. **`ty: ignore[rule]`,** when ty or a library's types are wrong.

## Annotate variables rarely

**Don't**

```python
name: str = user.name
count: int = len(names)
```

**Do this instead**

```python
name = user.name
errors: list[str] = []
```

ty infers most of them. Annotate a variable when it starts empty, or when the inferred type is too narrow or too wide.

## Less common cases

| Situation | Use |
|---|---|
| A method returns its own instance | `Self` |
| A callback with a simple signature | `Callable[[Event], None]` |
| A callback with keyword or optional arguments | A `Protocol` with `__call__` |
| Dict-shaped data with known keys | `TypedDict`, with `NotRequired` for keys that may be absent |
| A long type used repeatedly | `type Rates = dict[Currency, Decimal]` |
| A module-level value that must not be reassigned | `Final` |
