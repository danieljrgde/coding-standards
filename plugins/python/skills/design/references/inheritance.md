# Inheritance

Inheritance is right when the children really are kinds of the parent, and code uses them through the parent. It's wrong as a way to share code.

## Choose the mechanism

| You want to | Use |
|---|---|
| Share code between unrelated classes | A function, or an object they both hold |
| Let users of your library add their own version | An `ABC`, with the shared behavior in it |
| Accept anything with the right methods, including classes you don't own | A protocol, see [composition.md](composition.md#describe-a-dependency-with-a-small-protocol) |
| Give a family the same fields and rules | A base class that has them |
| Represent a closed set you `match` on | Separate dataclasses in a union |
| Add behavior around an existing object | A wrapper that holds it |
| Plug into a framework, or define an exception | Inherit from its class, or from the closest exception |

An `ABC` fails when an incomplete child is created, and can hold shared code. A protocol needs no import and suits fakes.

## Share code with functions, not base classes

**Don't**

```python
class CsvBase:
    def write(self, rows: Rows) -> None: ...


class SalesReport(CsvBase): ...  # a report isn't a kind of CSV writer


class StockReport(CsvBase): ...
```

**Do this instead**

```python
def write_csv(rows: Rows, path: Path) -> None: ...


write_csv(sales_rows(orders), path)
write_csv(stock_rows(products), path)
```

## Put shared steps in the parent, and only the difference in the child

**Don't**

```python
class CardPayment(Payment):
    def pay(self, amount: Decimal) -> Receipt:
        if amount <= 0:
            raise ValueError(f"Amount must be positive, got {amount}")
        return Receipt(self._charge_card(amount), amount)


class BankPayment(Payment):
    def pay(self, amount: Decimal) -> Receipt:
        if amount <= 0:  # copied, and forgotten in the next one
            raise ValueError(f"Amount must be positive, got {amount}")
        return Receipt(self._transfer(amount), amount)
```

**Do this instead**

```python
class Payment(ABC):
    def pay(self, amount: Decimal) -> Receipt:
        if amount <= 0:
            raise ValueError(f"Amount must be positive, got {amount}")
        return Receipt(self._collect(amount), amount)

    @abstractmethod
    def _collect(self, amount: Decimal) -> str:
        """Take the money and return the reference of the transaction."""


class CardPayment(Payment):
    def _collect(self, amount: Decimal) -> str: ...
```

- **Give the parent a default** when most children share it. Children then override only when they differ. Keep a method abstract when no answer is right for everyone.
- **Extend with `super()`,** and call it in every override that adds to the parent's work.
- **If children override most of the parent,** they share a name, not behavior. Use a protocol.

## Make every child usable as its parent

**Don't**

```python
def ship(parcel: Parcel) -> None:
    if isinstance(parcel, DigitalParcel):  # the parent's promise doesn't hold
        return
    carrier.collect(parcel)
```

**Do this instead**

```python
class Parcel(ABC):
    @abstractmethod
    def ship(self, carrier: Carrier) -> None: ...
```

The same problem shows when a child raises `NotImplementedError`, ignores an argument, or accepts less than its parent. Move the method to the children that support it, or split the parent.

**Unless** the check is about a real difference that only the caller knows how to handle. Then `match` on it in one place.

## Keep the tree shallow

- **Every level must add** a field, a method or a rule that code uses. An empty level is a comment in the shape of a class.
- **Two levels are usually enough:** the parent, and the classes people create. Add one in between only when several children share real code.
- **Avoid two parents.** If a class needs two labels, such as "electric" and "van", at least one of them is a field.
- **Never inherit from a class people create** just to change a detail. Give it a parameter.
