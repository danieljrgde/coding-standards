# Concurrency

Doing several things at once makes bugs that appear once a week. Start with one thing at a time, and add concurrency when the waiting is measurable.

## Choose the kind

| The work is | Use |
|---|---|
| Many network calls, with async libraries | `asyncio` |
| Several network or file calls, with ordinary libraries | `ThreadPoolExecutor` |
| Heavy calculation in Python | `ProcessPoolExecutor` |
| Heavy calculation inside a library such as NumPy | Usually nothing: it may already use every core |

Follow the project if it already uses one. Make a function `async` only if it awaits something.

## Limit how much runs at once

**Don't**

```python
async with asyncio.TaskGroup() as group:
    for name in names:  # 5,000 names, 5,000 requests at the same moment
        group.create_task(client.get(name))
```

**Do this instead**

```python
async def fetch_all(client: Client, names: Sequence[str]) -> list[Report]:
    slots = asyncio.Semaphore(10)

    async def fetch(name: str) -> Report:
        async with slots:
            return await client.get(name)

    async with asyncio.TaskGroup() as group:
        tasks = [group.create_task(fetch(name)) for name in names]
    return [task.result() for task in tasks]
```

In a thread pool, `max_workers` is the limit. For work that keeps arriving, use a queue with a `maxsize`, so a fast producer has to wait.

## Give every task an owner

**Don't**

```python
asyncio.create_task(send_receipt(order))  # can disappear, and its error with it
```

**Do this instead**

```python
async with asyncio.TaskGroup() as group:
    group.create_task(send_receipt(order))
    group.create_task(update_stock(order))
```

A `TaskGroup` waits for all of them, and cancels the rest when one fails. To keep going when one item fails, catch that item's error inside its own task, and return it as a result.

A thread you start yourself needs a way to stop, and someone who calls `join()`.

## Catch errors from a group with `except*`

**Don't**

```python
try:
    await fetch_all(client, names)
except ReportError:  # never matches: a group raises an ExceptionGroup
    show_partial()
```

**Do this instead**

```python
try:
    await fetch_all(client, names)
except* ReportError as errors:
    log_failures(errors.exceptions)
```

## Read every result of a thread pool

**Don't**

```python
with ThreadPoolExecutor() as pool:
    for path in paths:
        pool.submit(upload, path)  # errors vanish
```

**Do this instead**

```python
with ThreadPoolExecutor(max_workers=8) as pool:
    uploaded = list(pool.map(upload, paths))
```

An error stays hidden until something asks for the result. `list(...)` asks for all of them.

## Let cancellation through

Timeouts and task groups work by raising `CancelledError` inside your code.

**Don't**

```python
try:
    await listen(connection)
except asyncio.CancelledError:
    connection.close()  # swallowed, so the timeout around this never fires
```

**Do this instead**

```python
try:
    await listen(connection)
finally:
    connection.close()
```

Cancelling doesn't stop a thread. After a timeout around `asyncio.to_thread(...)`, the function still runs to its end, so give the call inside it a timeout too.

## Protect the whole decision

First, try not to share: pass each task its own immutable input, and collect what it returns. When something must be shared, lock the check and the change together.

**Don't**

```python
async def withdraw(self, amount: int) -> None:
    if amount > self._balance:
        raise InsufficientFundsError(amount)
    await self._bank.send(amount)  # another withdrawal passes the check here
    self._balance -= amount
```

**Do this instead**

```python
async def withdraw(self, amount: int) -> None:
    async with self._lock:
        if amount > self._balance:
            raise InsufficientFundsError(amount)
        await self._bank.send(amount)
        self._balance -= amount
```

**Why:** without the lock, two withdrawals of 80 from 100 both go through. In async code this can happen at every `await`. In threads it can happen between any two steps, even inside `count += 1`.

- Use `asyncio.Lock` between tasks and `threading.Lock` between threads. Neither replaces the other.
- Keep the lock in the object whose data it protects.
- Hold it as briefly as correctness allows. The lock above covers a slow call, so use one per account, not one for the whole bank.

**Unless** several processes or servers change the same data. A lock in memory can't see them, so use a database transaction.
