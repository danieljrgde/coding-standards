# What to test

## Pick cases that could break

**Don't**

```python
def test_shipping():
    assert shipping_price(200) == 5
    assert shipping_price(300) == 5  # the same path again
    assert shipping_price(400) == 5
```

**Do this instead**

```python
def test_shipping_price_changes_just_over_the_limit():
    assert shipping_price(1000) == 5
    assert shipping_price(1001) == 9


def test_shipping_rejects_a_negative_weight():
    with pytest.raises(ValueError, match="weight"):
        shipping_price(-1)
```

For each behavior, take one typical case and the edges that apply:

| Kind | Cases |
|---|---|
| A limit | Just below, exactly on, just above |
| A collection | Empty, one item, several, duplicates |
| Text | Empty, only spaces, accents or emoji, very long |
| A number | Zero, negative, and rounding halves |
| Something optional | Missing, and present but empty |
| A date | End of month, leap day, a clock change |
| A failure | The error the caller will see, and that nothing was half saved |

## Skip what can't break

**Don't**

```python
def test_order_stores_its_customer():
    assert Order(customer="Ada").customer == "Ada"  # tests dataclasses, not you
```

Also leave out:

- What the language, a library or the framework already guarantees
- Private functions, when a public one already covers them
- Log wording, unless something depends on it
- What ty already proves, such as passing the wrong type

## Test through the public side

**Don't**

```python
def test_add():
    cart = Cart()
    cart.add(apple)
    assert cart._items == [apple]  # breaks when the inside changes
```

**Do this instead**

```python
def test_adding_an_item_raises_the_total():
    cart = Cart()

    cart.add(apple)

    assert cart.total == apple.price
```

Call what other code calls, and check what it can see: the return value, the raised error, the stored row, the file.

**Unless** a private function holds a tricky rule with many cases. That usually means it deserves its own module and a public name.

## How many of each

| Test | How many | Uses |
|---|---|---|
| Rules and calculations | Most, covering every edge | Plain values |
| Code that touches files, databases or services | A few per module | The real thing where possible |
| The whole program | One or two for the main path | The real entry point |

## Read coverage backwards

Use coverage to find important code that no test reaches. Don't chase a number: a line can run without anything checking its result.
