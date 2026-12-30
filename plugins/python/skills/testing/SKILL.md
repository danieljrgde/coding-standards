---
name: testing
description: Decides what to test in Python and how to write tests that catch real bugs and survive refactoring, covering which cases matter, structure and names, assertions, parametrization, fixtures and test data, fakes and mocks, and flaky tests. Use when writing, fixing, reviewing or reorganizing tests, adding a feature or fixing a bug that needs a test, choosing what to mock, or when tests are slow, flaky, repetitive or break on every refactor.
---

# Python testing

A good test fails when the behavior breaks, and only then. Judge every test by the bug it would catch. If you can't name one, don't write it.

ruff checks pytest style, and pytest's strict settings turn warnings, unknown marks and leaked files into failures. This covers what they can't judge. If the project uses `unittest`, keep it, and apply the same ideas.

## Work in this order

1. **Fixing a bug?** Write the test that shows it, and watch it fail before you fix the code.
2. **List the behaviors,** not the functions: what should happen, at the edges, and when it can't work.
3. **Test the rules directly.** They're plain functions, so they need no setup.
4. **Test each edge of the program once or twice** with the real thing: a real file, a real database.

## Read what you need

| You're deciding | Read |
|---|---|
| Which cases deserve a test | [what-to-test.md](references/what-to-test.md) |
| How to name, arrange and assert, or whether to parametrize | [writing-tests.md](references/writing-tests.md) |
| How to share setup and build test data | [fixtures.md](references/fixtures.md) |
| Whether to use the real thing, a fake or a mock | [fakes.md](references/fakes.md) |
| How to handle time, randomness, order or a flaky test | [determinism.md](references/determinism.md) |

## When a test is hard to write, change the code

**Don't**

```python
@patch("shop.reminders.datetime")
@patch("shop.reminders.connect")
@patch("shop.reminders.SmtpMailer")
def test_reminders(mailer, connect, clock): ...
```

**Do this instead**

```python
def test_invoice_is_overdue_the_day_after_it_is_due():
    invoice = make_invoice(due_on=date(2026, 3, 1))

    assert overdue([invoice], today=date(2026, 3, 2)) == [invoice]
```

Three patches or a long setup mean that decisions and effects are mixed. Separate them first, as `functions.md` in the `design` skill shows.

## When a test fails

Find out which side is wrong before changing either. Never delete, skip or loosen a test to get a pass. If the behavior changed on purpose, update the test and say so in your reply.

## Before you finish

Break the code on purpose: flip a comparison, or return early. If no test fails, the tests don't cover it. Then undo it.
