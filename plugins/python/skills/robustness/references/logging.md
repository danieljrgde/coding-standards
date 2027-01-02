# Logging

## Log, print or raise

| You want to | Use |
|---|---|
| Give the user the program's result | `print`, or the framework's output |
| Tell an operator what happened | `logger` |
| Tell the caller it failed | An exception, without logging it as well |

## Log what would otherwise stay invisible

Go through the code and ask at each decision: if this surprised someone, could they find out why?

**Don't**

```python
def assign(job: Job, workers: Sequence[Worker]) -> None:
    free = [worker for worker in workers if worker.can_take(job)]
    if not free:
        job.status = JobStatus.SKIPPED  # someone will spend an hour on this
        return
    free[0].take(job)
```

**Do this instead**

```python
def assign(job: Job, workers: Sequence[Worker]) -> None:
    free = [worker for worker in workers if worker.can_take(job)]
    if not free:
        job.status = JobStatus.SKIPPED
        logger.warning("Skipped job: job=%s reason=no_free_worker", job.id)
        return
    free[0].take(job)
```

| Worth a line | Not worth a line |
|---|---|
| Work that was refused, skipped, cut short or retried | A function that was entered or left |
| The start and end of a run, with its main numbers | A result the caller gets back anyway |
| A choice made for the user, such as a fallback | A pure calculation |
| A call to another system that failed or was slow | Each step of a loop, above `DEBUG` |

In a loop that runs millions of times, even a `DEBUG` line that's switched off costs time. Log the decisions in it, not the steps.

## Set it up once

**Don't**

```python
# in every module
logging.basicConfig(level=logging.DEBUG)
logging.info("Started")
```

**Do this instead**

```python
# in every module
logger = logging.getLogger(__name__)


# only in the entry point
def main() -> None:
    logging.basicConfig(level=logging.INFO)
```

Only the entry point sets levels, formats and destinations. A library only creates loggers, and mentions in its README how to switch them on. Its users decide what they see, so keep normal events at `DEBUG` there.

## Write lines you can search

**Don't**

```python
for row in rows:
    logger.info("Processing row %s", row.id)  # 50,000 lines
logger.info("Done!")
```

**Do this instead**

```python
logger.info("Imported orders: file=%s rows=%d skipped=%d", path, row_count, skipped)
```

- Keep the wording fixed and put what varies in the arguments, so equal events group together.
- Include the IDs needed to follow one request or job.
- Log an outcome once, with its numbers, not every step on the way. For long loops, log progress at intervals.

## Choose the level by who must act

**Don't**

```python
logger.error("Invalid email in the form")  # wakes someone up for a typo
```

**Do this instead**

```python
logger.info("Rejected form: field=email")
```

| Level | Means |
|---|---|
| `DEBUG` | Useful only while investigating |
| `INFO` | A normal event worth a record: started, finished, imported 312 rows |
| `WARNING` | Handled, but someone should look if it keeps happening, such as a retry that then worked |
| `ERROR` | An operation failed, and someone should look |
| `CRITICAL` | The program can't continue |

## Log an exception only where you handle it for good

**Don't**

```python
try:
    sync(account)
except SyncError as error:
    logger.exception("Sync failed: %s", error)  # the traceback already has it
    raise  # and now it's reported twice
```

**Do this instead**

```python
try:
    sync(account)
except SyncError:
    logger.exception("Sync failed, trying again tonight: account=%s", account.id)
```

## Keep private things out

**Don't**

```python
logger.info("Login: %s", request.body)
logger.info("Calling %s", url)  # https://api.example.com/?key=...
```

**Do this instead**

```python
logger.info("Login: user=%s", user.id)
logger.info("Calling rates API: currency=%s", currency)
```

Never log passwords, tokens, keys, full request bodies or personal data. Log the ID. Watch for objects whose `repr` contains them.
