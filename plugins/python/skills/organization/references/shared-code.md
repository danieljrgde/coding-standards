# Shared code

Each piece of logic exists once, in the module where a reader would look for it. Everything else imports it.

## Search before you write

A duplicate rarely has the same name. Before adding a function, search for what it does:

- **the verb and noun, and their synonyms:** `late_fee`, `penalty`, `surcharge`
- **what the body must contain:** a constant, a field name, a library call such as `perf_counter(`
- **the likely homes:** the modules that own the idea, and `utils/`

Two functions are the same if they give the same result for the same values. Different names, argument order, types or modules don't make them different.

In the examples below, `billing.py` already has this:

```python
def late_fee(amount: Decimal, days_late: int) -> Decimal:
    return amount * DAILY_RATE * days_late
```

## The same logic exists: use it

**Don't**

```python
# loans.py
def loan_penalty(days: int, principal: Decimal) -> Decimal:
    return principal * DAILY_RATE * days
```

**Do this instead**

```python
# loans.py
from shop.billing import late_fee

penalty = late_fee(principal, days_overdue)
```

If its name or arguments are too specific for both uses, generalize it and update its callers.

## Only a value differs: make it a parameter

**Don't**

```python
def late_fee(amount: Decimal, days: int) -> Decimal:
    return amount * LATE_RATE * days


def storage_fee(amount: Decimal, days: int) -> Decimal:
    return amount * STORAGE_RATE * days
```

**Do this instead**

```python
def daily_fee(amount: Decimal, days: int, *, rate: Decimal) -> Decimal:
    return amount * rate * days
```

## There's an extra step: call it and add yours

**Don't**

```python
def capped_late_fee(amount: Decimal, days_late: int) -> Decimal:
    return min(amount * DAILY_RATE * days_late, MAX_FEE)
```

**Do this instead**

```python
def capped_late_fee(amount: Decimal, days_late: int) -> Decimal:
    return min(late_fee(amount, days_late), MAX_FEE)
```

If two functions share only a part, extract that part and let both call it.

## The bodies differ: keep two functions

Merging doesn't mean adding a flag that switches between two bodies. That's still two functions, now harder to read.

**Don't**

```python
def fee(amount: Decimal, days: int, *, is_storage: bool) -> Decimal:
    if is_storage:
        return FLAT_FEE + days * SHELF_PRICE
    return amount * DAILY_RATE * days
```

**Do this instead**

```python
def late_fee(amount: Decimal, days_late: int) -> Decimal:
    return amount * DAILY_RATE * days_late


def storage_fee(days: int) -> Decimal:
    return FLAT_FEE + days * SHELF_PRICE
```

## The rules only match today: keep both

If you can name a change that would affect one and not the other, they're different rules. Keep both, and say so.

**Don't**

```python
def member_price(price: Decimal) -> Decimal:
    return price - vat(price)  # both happen to be 10%
```

**Do this instead**

```python
# Marketing sets this. It only happens to equal the VAT rate.
MEMBER_DISCOUNT = Decimal("0.10")


def member_price(price: Decimal) -> Decimal:
    return price * (1 - MEMBER_DISCOUNT)
```

## Decide where it belongs

Take the first that fits:

1. **It's about one idea.** Put it in the module that owns the idea. That may be the module that has it now, or the one you're writing.
2. **It's about an idea neither module owns.** Create a module named after it, such as `late_fees.py`, and import it in both.
3. **It isn't about this project at all.** Put it in `utils/`.

Then check the direction of the import. If it would be circular, or a basic module would import a feature, the function belongs lower down. That's usually option 2.

Move it, update every caller and delete the old copy in the same change. Never leave a second copy "for now".

## What belongs in `utils/`

`utils/` holds code that would make sense in an unrelated project: timing, retries, text, dates, files. Put such a function there from the start, even with one caller, so the next module finds it.

```text
src/shop/utils/
├── __init__.py      empty
├── timing.py        log_duration
├── retrying.py      retry
└── text.py          slugify, truncate
```

**Don't**

```python
# utils/invoices.py
def invoice_label(invoice: Invoice) -> str:  # knows about invoices
    return f"{invoice.number}: {invoice.total}"


def is_empty(items: Sequence[object]) -> bool:  # `not items` is clearer
    return len(items) == 0
```

**Do this instead**

```python
# utils/timing.py
@contextmanager
def log_duration(label: str) -> Generator[None]:
    start = time.perf_counter()
    try:
        yield
    finally:
        logger.info("%s took %.3f s", label, time.perf_counter() - start)
```

This one works in a `with` block and as a decorator, `@log_duration("import")`, so it doesn't need a second version.

- **One topic per module,** named after the topic, even if it holds one function. Never `helpers.py`, `common.py` or `misc.py`: they collect whatever nobody placed.
- **No project vocabulary.** A function that mentions an invoice belongs with invoices, however many modules use it.
- **No imports from the rest of the project.** Everything may import `utils`. `utils` imports only itself and libraries.
- **Nothing that already exists** in the standard library or an installed package.
- **Annotated, documented and tested.** More code depends on it than on anything else.
