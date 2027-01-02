# Classes

## Know what a class is for

**Don't**

```python
class PriceFormatter:
    def __init__(self, currency: str) -> None:
        self.currency = currency

    def format(self, amount: Decimal) -> str:
        return f"{amount:.2f} {self.currency}"
```

**Do this instead**

```python
def format_price(amount: Decimal, currency: str) -> str:
    return f"{amount:.2f} {currency}"
```

| You have | Use |
|---|---|
| Data with named fields | A dataclass |
| One method besides `__init__` | A function, or `functools.partial` to fix its settings |
| Only static methods | Functions in a module |
| State that several methods share and change | A class |
| A family of interchangeable parts, each with its own settings | A class for each, with a shared parent or protocol |

**Unless** a framework expects a class.

## Hold data in a frozen dataclass

**Don't**

```python
invoice = {"number": "A1", "total": Decimal(90), "lines": []}
print(invoice["totl"])  # fails only when it runs
```

**Do this instead**

```python
@dataclass(frozen=True, slots=True, kw_only=True)
class Invoice:
    number: str
    total: Decimal
    lines: tuple[InvoiceLine, ...] = ()
```

- **`frozen=True` by default.** Drop it only when the object really changes over time. It stops reassignment, but a list inside can still change, so use a tuple.
- **`slots=True`** catches misspelled attributes. It doesn't work with `cached_property`.
- **`kw_only=True`** from about three fields, or when two share a type.

**Unless** it must stay a dict, such as a JSON payload. Then use a `TypedDict`. For keys you don't know in advance, use a plain `dict[K, V]`.

## Check the rules when the object is built

**Don't**

```python
@dataclass(frozen=True)
class DateRange:
    start: date
    end: date

    def is_valid(self) -> bool:  # someone forgets to call it
        return self.start <= self.end
```

**Do this instead**

```python
@dataclass(frozen=True)
class DateRange:
    start: date
    end: date

    def __post_init__(self) -> None:
        if self.start > self.end:
            raise ValueError(f"Range ends before it starts: {self.start} to {self.end}")
```

An invalid `DateRange` now can't exist, so no other code has to check.

## Name a closed set of choices

**Don't**

```python
if order.status == "shiped":  # never true, and nothing complains
    notify(order)
```

**Do this instead**

```python
class Status(StrEnum):
    NEW = "new"
    SHIPPED = "shipped"


if order.status is Status.SHIPPED:
    notify(order)
```

Use `StrEnum` when the values are stored or sent as text, and `Enum` otherwise. For a few options of one parameter, `Literal["asc", "desc"]` is enough.

Convert text to the enum where it enters the program, with `Status(raw)`. That also rejects unknown values.

## Keep work out of `__init__`

**Don't**

```python
class Catalog:
    def __init__(self, path: Path) -> None:  # tests now need a file
        self.products = json.loads(path.read_text())
```

**Do this instead**

```python
@dataclass(frozen=True)
class Catalog:
    products: tuple[str, ...]

    @classmethod
    def from_file(cls, path: Path) -> Self:
        return cls(products=tuple(json.loads(path.read_text())))
```

## Expose attributes, not getters

**Don't**

```python
class Order:
    def get_total(self) -> Decimal:
        return self._total
```

**Do this instead**

```python
class Order:
    total: Decimal
```

If reading it later needs logic, turn it into a `@property`. No caller changes. A property is cheap and predictable: if it does I/O or slow work, make it a method with a verb in its name.

## Vary behavior by type in one place

**Don't**

```python
def area(shape: object) -> float:
    if isinstance(shape, Circle):
        return pi * shape.radius**2
    elif isinstance(shape, Square):
        return shape.side**2
    raise TypeError(shape)
```

**Do this instead**

```python
def area(shape: Circle | Square) -> float:
    match shape:
        case Circle(radius=radius):
            return pi * radius**2
        case Square(side=side):
            return side**2
```

ty now reports a shape someone adds and forgets here. If the behavior belongs to the type itself, write a method on each type instead. For types you don't own, use `functools.singledispatch`.

When the cases arrive as a string or enum, see [Choose a variant once](composition.md#choose-a-variant-once).
