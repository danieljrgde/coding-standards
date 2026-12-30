# External calls

This applies to anything outside your process: HTTP, databases, queues, subprocesses, model APIs.

## Always set a timeout

Many clients wait forever by default, including `urllib`, `socket` and `subprocess`.

**Don't**

```python
with urlopen(url) as response:  # can hang all night
    body = response.read()
```

**Do this instead**

```python
with urlopen(url, timeout=10) as response:
    body = response.read()
```

A client's timeout often limits each read, not the whole call. In async code, `asyncio.timeout` limits the total:

```python
async with asyncio.timeout(30):
    report = await fetch_report(report_id)
```

## Retry only what's safe

A timeout doesn't mean it didn't happen.

**Don't**

```python
for _ in range(3):
    try:
        return bank.charge(card, amount)
    except TimeoutError:
        continue  # may charge three times
```

**Do this instead**

```python
return retry(
    lambda: bank.charge(card, amount, idempotency_key=order.id),
    on=TimeoutError,
)
```

Before retrying a write, make it safe to repeat: send an idempotency key, or insert with a unique key.

| Retry | Don't retry |
|---|---|
| Connection errors and timeouts | Invalid input, or failed login |
| "Too many requests" and "unavailable" responses | Anything that will fail the same way again |
| Reads, and writes that can run twice | Writes that would charge, send or create twice |

## Limit the attempts, and wait longer each time

**Don't**

```python
while True:
    try:
        return fetch(url)
    except ConnectionError:
        time.sleep(1)  # forever, and in step with every other client
```

**Do this instead**

```python
# utils/retrying.py
def retry[R](
    call: Callable[[], R],
    *,
    on: type[Exception] | tuple[type[Exception], ...],
    attempts: int = 3,
    first_delay: timedelta = timedelta(seconds=0.5),
) -> R:
    for attempt in range(1, attempts):
        try:
            return call()
        except on as error:
            logger.warning("Attempt %d of %d failed: %r", attempt, attempts, error)
            delay = first_delay.total_seconds() * 2 ** (attempt - 1)
            time.sleep(delay * random.uniform(0.5, 1.5))
    return call()
```

The varied wait keeps many clients from returning together. The last failure reaches the caller unchanged.

**Unless** the client already retries. Use its own setting then. Two layers of three attempts make nine calls.

## Don't trust the answer

A successful status can carry an error page, an empty body or a missing field.

**Don't**

```python
rates = json.loads(body)
path.write_text(json.dumps(rates))  # {"error": "try later"} is now your rates file
```

**Do this instead**

```python
rates = parse_rates(json.loads(body))  # raises if a rate is missing or isn't a number
save(rates, path)
```

## Show what a failed command said

**Don't**

```python
subprocess.run(["git", "push"], check=True, capture_output=True)
# CalledProcessError: ... returned non-zero exit status 1
```

**Do this instead**

```python
try:
    subprocess.run(
        ["git", "push"], check=True, capture_output=True, text=True, timeout=60
    )
except subprocess.CalledProcessError as error:
    raise PublishError(f"git push failed: {error.stderr.strip()}") from error
```

The message of `CalledProcessError` leaves out what the program printed.

## Survive stopping halfway

**Don't**

```python
store.mark_sent(invoice)  # a crash here means it's never sent
mailer.send(invoice)
```

**Do this instead**

```python
mailer.send(invoice, idempotency_key=invoice.number)
store.mark_sent(invoice)
```

Write the record of the work after the work, so a crash repeats it instead of losing it. That's why the work must be safe to repeat.

- Group database writes that belong together in one transaction.
- Don't call another service inside a transaction. Its effect can't be rolled back.
- In a long job, save progress in steps, and continue from the last one.
