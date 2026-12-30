# Writing tests

## Name the behavior

**Don't**

```python
def test_shipping_2(): ...
def test_calculate(): ...
```

**Do this instead**

```python
def test_shipping_is_free_above_minimum(): ...
def test_total_is_zero_for_an_empty_cart(): ...
```

A failure then explains itself. Use plain functions, and group them in a class only when they share a long prefix.

## Arrange, act, assert

**Don't**

```python
def test_order():
    order = make_order()
    assert order_total(order) == 100
    order = apply_discount(order, 10)
    assert order_total(order) == 90
    assert cancel(order).is_cancelled  # a third behavior
```

**Do this instead**

```python
def test_order_total_includes_discount():
    order = make_order(subtotal=Decimal(200), discount_percent=10)

    total = order_total(order)

    assert total == Decimal(180)
```

Three steps, separated by blank lines, with one action. Every value that matters to the result is visible here. Everything else stays in `make_order`.

## Write the expected value by hand

**Don't**

```python
assert total == subtotal * (1 - discount / 100)  # repeats the code, and its bug
```

**Do this instead**

```python
assert total == Decimal(180)
```

For the same reason, don't paste the current output as the expected value without checking that it's right. Don't use `if`, loops or `try` in a test either, because they hide which case ran.

## Assert the whole result

**Don't**

```python
line = parse_line("A1;3")
assert line.sku == "A1"  # says nothing about the quantity
```

**Do this instead**

```python
assert parse_line("A1;3") == OrderLine(sku="A1", quantity=3)
```

One comparison catches fields you didn't think of, and pytest shows the difference.

**Unless** parts vary or don't matter here, such as a generated ID. Then assert the fields this test is about.

| Comparing | Use |
|---|---|
| Floats | `pytest.approx(0.3)` |
| Order that doesn't matter | `sorted(...)` or `set(...)`, or `Counter` if duplicates matter |
| An error | `pytest.raises(ConfigError, match="retries")`, plus its attributes if callers use them |
| Large text output | A stored file that people review when it changes |

## Parametrize the same behavior

**Don't**

```python
@pytest.mark.parametrize(
    ("weight", "price", "should_fail"),
    [(0, 5, False), (-1, None, True)],
)
def test_price(weight, price, should_fail):
    if should_fail: ...  # two tests in one
```

**Do this instead**

```python
@pytest.mark.parametrize(
    ("weight_grams", "price"),
    [
        pytest.param(0, 5, id="empty parcel"),
        pytest.param(1000, 5, id="at the limit"),
        pytest.param(1001, 9, id="just over the limit"),
    ],
)
def test_price_depends_on_weight(weight_grams, price):
    assert shipping_price(weight_grams) == price
```

Use it when only the values differ. Add an `id` when the values don't explain why the case exists.

## Repeat values, not setup

Repeating a few values is fine, because each test then reads on its own. Repeating setup isn't: move it to a builder or fixture, as [fixtures.md](fixtures.md) shows.
