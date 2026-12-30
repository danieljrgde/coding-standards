# Composition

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

| You want to | Use |
|---|---|
| Share code between classes | A function, or an object they both hold |
| Swap one implementation for another | A protocol |
| Add behavior around an existing object | A wrapper that holds it |
| Represent a closed set of variants | Separate dataclasses in a union |
| Plug into a framework that requires it | Inherit from its class |
| Define an exception | Inherit from the closest one |

Inherit only when every use of the parent also works with the child. A child that turns a method off, or a parent that checks which child it is, shows that they aren't related.

**Unless** you own a small family that shares real behavior and varies in one step. Then an `ABC` with one abstract method is fine. Keep it one level deep.

## Pass dependencies in

**Don't**

```python
class ReportSender:
    def __init__(self) -> None:
        self._mailer = SmtpMailer(os.environ["SMTP_HOST"])
```

**Do this instead**

```python
class ReportSender:
    def __init__(self, mailer: Mailer, archive: Path) -> None:
        self._mailer = mailer
        self._archive = archive
```

**Why:** the class says what it needs, the caller decides which one, and a test can pass a fake.

- Pass the thing itself, not a container or settings object to look it up in.
- For one operation, pass a function: `notify: Callable[[str], None]`.
- If only one method needs it, pass it to that method.

**Unless** it has no effects and no alternatives, such as `json` or `math`. Import those.

## Build everything in one place

Only the entry point knows the concrete classes.

**Don't**

```python
class ReportSender:
    def send_daily(self) -> None:
        mailer = container.resolve(Mailer)  # needs a library to follow
```

**Do this instead**

```python
def main() -> None:
    settings = load_settings()
    mailer = SmtpMailer(settings.smtp_host)
    sender = ReportSender(mailer, settings.archive)
    sender.send_daily()
```

Plain constructor calls are enough, so don't add a dependency injection library. If the framework has its own mechanism, use that at the edge and keep the classes behind it unaware of it.

## Describe a dependency with a small protocol

**Don't**

```python
class MailerBase(ABC):  # every implementation and fake must inherit
    @abstractmethod
    def send(self, recipient: str, body: str) -> None: ...

    @abstractmethod
    def verify_domain(self, domain: str) -> bool: ...  # nobody here calls it
```

**Do this instead**

```python
class Mailer(Protocol):
    def send(self, recipient: str, body: str) -> None: ...
```

Define it next to the code that needs it, with only the methods that code calls. It also works with classes you don't own.

**Unless** there's one implementation and tests can use it directly. Then name the class itself. You can add the protocol later without changing callers.

## Choose a variant once

**Don't**

```python
def send_alert(kind: str, alert: Alert) -> None:
    if kind == "email": ...
    elif kind == "sms": ...


def accepts(kind: str, recipient: str) -> bool:
    if kind == "email": ...  # the same decision, written again
    elif kind == "sms": ...
```

**Do this instead**

```python
def channel_for(kind: ChannelKind) -> Channel:
    match kind:
        case ChannelKind.EMAIL:
            return EmailChannel()
        case ChannelKind.SMS:
            return SmsChannel()
```

Call this where the kind first becomes known, and pass the `Channel` on. Later code calls `channel.send(alert)` and `channel.accepts(recipient)`, and never asks which kind it is.

**Why:** with two `if` chains, a new kind will be forgotten in one of them.

If the kinds differ only in values, one dict from kind to a frozen dataclass is enough.

## Avoid shared global state

**Don't**

```python
client = ApiClient()  # at the top of the module


def fetch_orders() -> list[Order]:
    return client.get("/orders")
```

**Do this instead**

```python
def fetch_orders(client: ApiClient) -> list[Order]:
    return client.get("/orders")
```

Create it in `main` and pass it on. Otherwise tests leak into each other.

**Unless** it's constant, or truly belongs to the process, such as a logger. For a value that follows one request through deep calls, use `ContextVar`.

## Don't reach through objects

**Don't**

```python
country = order.customer.address.country  # knows three classes
```

**Do this instead**

```python
country = order.shipping_country
```

Ask the nearest object, or pass the value in.

**Unless** it's plain nested data, such as a parsed file. There the path is the point.
