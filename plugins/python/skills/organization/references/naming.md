# Naming

A good name lets the reader skip the definition. ruff checks the letter case, so this is about the words.

## Learn the project's words first

Names come from the subject, not from programming. Read the README, the main classes and the tests, and note the word for each main idea and what it means there. If the field has an established term, use it with its exact meaning: a library lends `loans`, not `borrow_items`.

Then look for the two ways a vocabulary breaks:

| Problem | Example | Fix |
|---|---|---|
| Two words for one idea | `Customer` here, `client` there | Pick the one the field uses, and rename the other |
| One word for two ideas | `Loan` is a request in one module, and a book that's out in another | Give each its own: `LoanRequest`, `Loan` |

## Judge names as a set

Write the names of a module or family below each other, and read only that list.

**Don't**

```python
class FixedShipping(ShippingRate): ...
class ShippingByWeight(ShippingRate): ...
class ZoneRateCalculator(ShippingRate): ...
```

**Do this instead**

```python
class FixedRate(ShippingRate): ...
class WeightRate(ShippingRate): ...
class ZoneRate(ShippingRate): ...
```

- **Members of a family share a pattern:** what makes each one different, then what they all are.
- **Opposites match:** `open` and `close`, `start` and `stop`, not `start` and `finish_up`.
- **The call reads well.** Judge a name where it's used: `rates.cheapest(parcel)`, not at its definition.
- **The name covers all of it.** If a class outgrew its name, rename the class or move the extra work out.
- **A module is named for what's in it.** Someone looking for `Loan` should guess the file. `base.py`, `core.py` and `types.py` say where code sits in the design, not what it is.

A rename is worth it when the old name misleads or breaks the pattern, not when yours is only a little nicer.

## Name values for what they mean

**Don't**

```python
data = load(path)
invoice_list = [row for row in data if row.due_on < today]
user_dict = {user.id: user for user in users}
timeout = 30
```

**Do this instead**

```python
invoices = load(path)
overdue_invoices = [invoice for invoice in invoices if invoice.due_on < today]
users_by_id = {user.id: user for user in users}
timeout_seconds = 30
```

- **Collections** are the plural of their items.
- **Dicts** say what's in them and what the key is.
- **Numbers** carry their unit, unless the type already does, as `timedelta` does.
- **Constants** name the rule: `MAX_LOGIN_ATTEMPTS`, not `FIVE`.

## Ask a question with a boolean

**Don't**

```python
status = user.last_login > cutoff
not_ready = not queue.loaded
```

**Do this instead**

```python
is_active = user.last_login > cutoff
is_ready = queue.loaded
```

Start with `is_`, `has_`, `can_` or `should_`, and state it positively. `if not not_ready` takes two reads.

## Start a function with a verb

**Don't**

```python
def receipt(order: Order) -> None: ...
def handle(order: Order) -> None: ...
def validate_and_save(order: Order) -> None: ...
```

**Do this instead**

```python
def send_receipt(order: Order) -> None: ...
def cancel_order(order: Order) -> None: ...
def validate(order: Order) -> None: ...
def save(order: Order) -> None: ...
```

Each verb makes a promise. Use the same one for the same meaning everywhere:

| Verb | Promises |
|---|---|
| `get_` | Returns it, or raises if it's missing |
| `find_` | Returns it, or `None` |
| `list_` | Returns all matches, possibly none |
| `load_`, `save_` | Reads or writes a file or database |
| `fetch_` | Calls the network |
| `parse_` | Turns raw text or data into a typed value, or raises |
| `build_` | Assembles an object from parts |
| `to_`, `from_` | Converts between forms |
| `validate_` | Raises if invalid, and returns nothing |
| `is_`, `has_`, `can_` | Returns a `bool` and changes nothing |

If the project already uses another verb for one of these, use the project's.

## Name a class for the thing it is

**Don't**

```python
class InvoiceManager: ...
class InvoiceData: ...
class IClock(Protocol): ...
class PaymentException(Exception): ...
```

**Do this instead**

```python
class Invoice: ...
class InvoiceStore: ...
class Clock(Protocol): ...
class PaymentDeclinedError(Exception): ...
```

`Manager`, `Handler`, `Processor` and `Helper` usually mean the class has no single job. A property is a noun, like an attribute: `invoice.total`, not `invoice.get_total`.

Name a module after the idea it owns: `invoicing.py`, not `misc.py` or `invoice_functions.py`.

## Keep related functions alike

A reader who knows one should be able to guess the next.

**Don't**

```python
def copy_file(source: Path, target: Path) -> None: ...
def move_file(target: Path, source: Path) -> None: ...


def to_json(order: Order) -> str: ...
def parse(text: str) -> Order: ...
```

**Do this instead**

```python
def copy_file(source: Path, target: Path) -> None: ...
def move_file(source: Path, target: Path) -> None: ...


def to_json(order: Order) -> str: ...
def from_json(text: str) -> Order: ...
```

**Why:** swapped arguments of the same type pass every check, and then overwrite the wrong file.

- **One word per idea.** If it's a `customer` here, it isn't a `client` or `user` elsewhere.
- **The same answer to the same situation.** Functions that share a verb all raise when something is missing, or all return `None`.

## Don't repeat the context

**Don't**

```python
invoice.invoice_total
billing.BillingClient(url)
```

**Do this instead**

```python
invoice.total
billing.Client(url)
```

## Name each step for what changed

**Don't**

```python
data = read(path)
data2 = [row for row in data if row.is_valid]
final_data = sorted(data2, key=by_date)
```

**Do this instead**

```python
rows = read(path)
valid_rows = [row for row in rows if row.is_valid]
rows_by_date = sorted(valid_rows, key=by_date)
```

If you can only think of `temp`, `obj`, `item` or `info`, you haven't decided what it is yet.

## Choose the length by distance

A name used three lines away can be short. A name used across the project must stand alone. `i`, `x` and `row` are fine in a two-line loop.

Write words in full. The exceptions are those better known short (`id`, `url`, `html`, `db`, `min`, `max`) and the field's own notation, such as `lr` or `X_train` in machine learning. A type parameter can be `T` when it could be anything. Otherwise name it: `Event`, `Key`.

## Start private

Prefix with one underscore anything that callers outside the module or class shouldn't use. Make it public when something needs it. Don't use two underscores.

To avoid clashing with a builtin or keyword, find a more precise name: `invoice_id` rather than `id_`.
