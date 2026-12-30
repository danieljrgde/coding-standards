# Fakes and mocks

## Take the first that works

1. **The real thing.** Plain functions and dataclasses never need replacing.
2. **The real thing, locally.** `tmp_path` for files, or the same database engine in a container. A different engine has different behavior.
3. **A fake:** a small working version you write.
4. **A mock,** when you need a failure or a call that's hard to produce otherwise.

Replace only what's slow, costly, random or outside your control. Every replacement is a guess about how the real one behaves.

## Prefer a fake to a mock

**Don't**

```python
@patch("shop.reminders.SmtpMailer")
def test_remind(mailer):
    remind({"ada@example.com": 3})

    mailer.return_value.connect.assert_called_once()  # how, not what
    mailer.return_value.send.assert_called_once_with("ada@example.com", ANY)
```

**Do this instead**

```python
class FakeMailer:
    def __init__(self) -> None:
        self.sent: list[tuple[str, str]] = []

    def send(self, recipient: str, body: str) -> None:
        self.sent.append((recipient, body))


def test_reminder_goes_to_late_customers_only():
    mailer = FakeMailer()

    remind({"ada@example.com": 3, "bob@example.com": 0}, mailer)

    assert [recipient for recipient, _ in mailer.sent] == ["ada@example.com"]
```

The test checks what was sent, not how. If the fake is annotated with the protocol, ty also checks that it still matches.

When a fake has logic of its own, run the same few tests against the fake and the real one.

## If you must mock, keep the real shape

**Don't**

```python
rates = Mock()
rates.fecth.return_value = 1  # the typo passes, and so does the test
```

**Do this instead**

```python
rates = create_autospec(RateClient, instance=True)
rates.fetch.side_effect = TimeoutError
```

Making the real thing fail is the best use of a mock. Check what the caller gets when it does.

- **Patch where it's used:** `monkeypatch.setattr("shop.reports.fetch_rates", ...)`, not where it's defined.
- **Mock your own wrapper,** not the library's classes. Then a change in the library breaks one integration test, not every mock.
- **Check calls only if the call is the result,** as with sending an email. Otherwise check the outcome.

If the test mostly repeats the code's calls in order, delete it. It can only fail when someone refactors.
