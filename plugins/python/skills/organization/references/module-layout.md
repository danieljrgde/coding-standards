# Module layout

A reader should get the main idea from the top of the file, and find details by scrolling down.

## Put the main thing first

**Don't**

```python
def _tax(invoice: Invoice) -> Decimal: ...


def _discount(invoice: Invoice) -> Decimal: ...


def total(invoice: Invoice) -> Decimal: ...  # what the module is for
```

**Do this instead**

```python
"""Calculate and send invoices."""

from dataclasses import dataclass
from decimal import Decimal

TAX_RATE = Decimal("0.21")


@dataclass(frozen=True)
class Invoice:
    subtotal: Decimal
    is_exempt: bool


def total(invoice: Invoice) -> Decimal:
    return invoice.subtotal + _tax(invoice)


def _tax(invoice: Invoice) -> Decimal:
    if invoice.is_exempt:
        return Decimal(0)
    return invoice.subtotal * TAX_RATE
```

The full order:

1. Docstring, if the module needs one
2. Imports
3. Constants
4. Types: aliases, enums, exceptions, dataclasses
5. Public classes and functions, most important first
6. Private helpers, each below the first function that uses it
7. `main()` and the `if __name__ == "__main__":` guard, in modules that can be run

**Unless** Python needs something earlier. Decorators, base classes, default values and module-level calls must be defined above their use.

## Order a class the same way

1. Docstring
2. Class constants
3. Fields
4. `__init__` or `__post_init__`
5. Alternative constructors, as class methods
6. Other special methods, such as `__iter__`
7. Properties
8. Public methods, most important first
9. Private methods, each below the first method that uses it

Keep related methods together, even if that bends the order: `open` next to `close`.

## Do nothing on import

Importing a module should only define things. Don't read files, call the network, parse arguments or configure logging at the top level.

**Don't**

```python
settings = load_settings()  # runs in every test that imports this
run(settings)
```

**Do this instead**

```python
def main() -> int:
    settings = load_settings()
    run(settings)
    return 0


if __name__ == "__main__":
    sys.exit(main())
```

**Unless** a framework expects a module-level object, such as an app or a router. Create it there, and keep slow setup in its startup hook.

## Name constants that need explaining

**Don't**

```python
SECONDS_PER_MINUTE = 60  # everyone knows this
minutes = seconds / SECONDS_PER_MINUTE

if attempts > 5:  # why 5?
    lock(account)
```

**Do this instead**

```python
MAX_LOGIN_ATTEMPTS = 5

minutes = seconds / 60

if attempts > MAX_LOGIN_ATTEMPTS:
    lock(account)
```

- Keep a constant in the module that uses it, not in a project-wide `constants.py`.
- Use a tuple, `frozenset`, `frozendict` or enum, so nothing can change it.
- A value that differs between environments is a setting, not a constant.

## Replace section comments with functions

**Don't**

```python
def import_orders(path: Path) -> None:
    # --- Read ---
    ...
    # --- Validate ---
    ...
```

**Do this instead**

```python
def import_orders(path: Path) -> None:
    orders = read_orders(path)
    validate(orders)
    save(orders)
```

Separate steps inside a function with one blank line. If you want a heading there, extract a function.

## Use a heading only for what the names don't say

Between classes or methods, a heading has to add something. Most repeat the code below them, and then go stale when someone adds a class in the wrong place.

**Don't**

```python
# ------------------------------ #
# --- ENUMS -------------------- #
# ------------------------------ #


class Status(Enum): ...


# ------------------------------ #
# --- INTERNAL ----------------- #
# ------------------------------ #


def _parse(line: str) -> Status: ...
```

**Do this instead**

```python
class Status(Enum): ...


def _parse(line: str) -> Status: ...
```

A heading is worth keeping when it says who may call the methods below it, or groups the many small methods of one large class:

```python
class Library:
    # --- FOR MEMBERS ---

    def borrow(self, book: Book) -> Loan: ...

    # --- FOR STAFF ---

    def write_off(self, book: Book) -> None: ...
```

- **One line each,** in the same style across the project.
- **Label every public group, or none.** Otherwise code seems to belong to the heading above it. Private members need no heading, because the underscore says it.
- **Many headings in one file are a hint.** If a section could be a module with a name of its own, split it off.

In an existing project, keep useful headings in its own style, and remove the others when you improve the file.
