# Data modeling

This is about which fields and types to choose. For how to write the class itself, see [classes.md](classes.md).

## Make wrong states impossible

**Don't**

```python
@dataclass(frozen=True)
class Payment:
    status: str
    due_on: date | None = None
    paid_on: date | None = None
    receipt_id: str | None = None
```

**Do this instead**

```python
@dataclass(frozen=True)
class Pending:
    due_on: date


@dataclass(frozen=True)
class Paid:
    paid_on: date
    receipt_id: str


type Payment = Pending | Paid
```

**Why:** the first version allows a paid payment without a receipt. The second can't express it. Callers `match` on the type, and ty reports a case they forget.

**Unless** the optional fields are independent, so every combination is valid. Then optional fields are right.

## Convert once, at the edge

**Don't**

```python
def is_hot(raw: dict[str, str]) -> bool:  # every function parses again
    return float(raw["temp"]) > 30
```

**Do this instead**

```python
@dataclass(frozen=True)
class Reading:
    sensor_id: str
    taken_at: datetime
    celsius: float


def parse_reading(raw: Mapping[str, str]) -> Reading:
    return Reading(
        sensor_id=raw["sensor"],
        taken_at=datetime.fromisoformat(raw["time"]),
        celsius=float(raw["temp"]),
    )


def is_hot(reading: Reading) -> bool:
    return reading.celsius > 30
```

Turn raw input into your own type where it arrives, and pass only that type on. If the project already has a validation library, use it for this step.

## Give each meaning a type

**Don't**

```python
def cancel(order_id: int, user_id: int, wait: int) -> None: ...


cancel(user.id, order.id, 30)  # swapped, and 30 what?
```

**Do this instead**

```python
UserId = NewType("UserId", int)
OrderId = NewType("OrderId", int)


def cancel(order_id: OrderId, *, requested_by: UserId, wait: timedelta) -> None: ...
```

ty now rejects swapped IDs, and nothing changes at runtime.

| The value is | Use |
|---|---|
| Money or another exact decimal | `Decimal`, with the currency when there can be several |
| A length of time | `timedelta`, not a number of seconds |
| A moment | A timezone-aware `datetime` |
| A calendar day | `date` |
| A file location | `Path` |
| One of a few options | `Enum` or `Literal` |
| An ID that could be mixed up with another | `NewType` |
| Text or a number with rules of its own | A small frozen dataclass that checks them |

**Unless** the value never leaves one function, or nothing similar exists to confuse it with. Then the plain type is enough.

## Decide what missing means

Allow `None` in a field only when you can say what it means, such as "not shipped yet".

**Don't**

```python
@dataclass
class Report:
    title: str
    body: str | None = None  # filled in later by render()
    tags: list[str] | None = None
```

**Do this instead**

```python
@dataclass(frozen=True)
class Report:
    title: str
    body: str
    tags: tuple[str, ...] = ()
```

If a value isn't known yet, build the object later, or in two types. Prefer an empty collection to `None`. Use both only when "none found" and "not checked" really differ.

## Store each fact once

**Don't**

```python
@dataclass
class Order:
    lines: list[Line]
    total: Decimal  # disagrees with lines one day
```

**Do this instead**

```python
@dataclass(frozen=True)
class Order:
    lines: tuple[Line, ...]

    @property
    def total(self) -> Decimal:
        return sum((line.price for line in self.lines), Decimal(0))
```

**Unless** the value must stay as it was, such as the price on an issued invoice. Then storing it is correct, because it's a fact of its own: `price_at_purchase`.

## Separate outside shapes from your own

Use one type for what you send or receive and another for your own logic, as soon as they differ. Put the conversion next to the outside one.

**Don't**

```python
class ApiOrder(TypedDict):
    ord_no: str
    amt_c: int


def is_large(order: ApiOrder) -> bool:  # their names, all over your code
    return order["amt_c"] > 100_000
```

**Do this instead**

```python
def to_order(raw: ApiOrder) -> Order:
    return Order(number=raw["ord_no"], amount=Decimal(raw["amt_c"]) / 100)
```

**Why:** when they rename a field, only `to_order` changes.

**Unless** the shapes are identical and you own both sides.

## Let one object own what changes

Data is frozen by default. When something must change over time, change it only through its owner's methods.

**Don't**

```python
cart.items.append(item)  # skips every rule the cart has
```

**Do this instead**

```python
class Cart:
    def __init__(self) -> None:
        self._items: list[Item] = []

    @property
    def items(self) -> Sequence[Item]:
        return tuple(self._items)

    def add(self, item: Item) -> None:
        if len(self._items) >= MAX_ITEMS:
            raise CartFullError(MAX_ITEMS)
        self._items.append(item)
```
