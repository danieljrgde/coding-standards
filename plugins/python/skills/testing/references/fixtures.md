# Fixtures and test data

## Function or fixture

| You need | Use |
|---|---|
| An object with a few chosen values | A builder function |
| Something that must be cleaned up | A fixture with `yield` |
| Something slow that tests only read | A fixture with a wider scope |
| A temporary folder, captured output or logs | Built in: `tmp_path`, `capsys`, `caplog` |
| A changed setting, environment variable or attribute | Built in: `monkeypatch`, which undoes it |

## Build data with defaults

**Don't**

```python
@pytest.fixture
def order():
    return Order(customer="Ada", subtotal=Decimal(100), discount_percent=10)


def test_total(order):
    assert order_total(order) == Decimal(90)  # why 90?
```

**Do this instead**

```python
def make_order(*, subtotal: Decimal = Decimal(100), discount_percent: int = 0) -> Order:
    return Order(customer="Ada", subtotal=subtotal, discount_percent=discount_percent)


def test_discount_lowers_the_total():
    order = make_order(subtotal=Decimal(100), discount_percent=10)

    assert order_total(order) == Decimal(90)
```

Each test names only what it's about. When `Order` gets a new field, one function changes instead of forty tests.

## Clean up with `yield`

**Don't**

```python
def test_save():
    connection = sqlite3.connect("test.db")
    save(connection, make_order())
    assert count_orders(connection) == 1
    connection.close()  # skipped when the test fails
```

**Do this instead**

```python
@pytest.fixture
def database(tmp_path):
    with closing(sqlite3.connect(tmp_path / "test.db")) as connection:
        create_tables(connection)
        yield connection


def test_saved_order_is_stored(database):
    save(database, make_order())

    assert count_orders(database) == 1
```

Everything after `yield` runs even when the test fails.

## Choose the scope

Keep the default, one per test. Widen it only when setup is slow and no test changes the result. For a slow resource that tests do change, such as a database server, start it once per session and reset it for each test.

## Keep fixtures visible

**Don't**

```python
@pytest.fixture(autouse=True)
def setup_db(): ...  # runs for every test, and none of them say so
```

**Do this instead**

```python
def test_saved_order_is_stored(database): ...
```

- Use `autouse` only for a safety net, such as blocking network access.
- Give a fixture a noun for what it provides: `database`, not `setup_db`.
- Avoid more than two levels of fixtures built on fixtures.

## Where it lives

In the test file, until a second file needs it. Then move it to the nearest `conftest.py`. A builder that several files need becomes a fixture there that returns the function.

Never import from another test file.
