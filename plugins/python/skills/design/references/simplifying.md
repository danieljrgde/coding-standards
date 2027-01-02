# Simplifying functions

Simpler means less to keep in mind, not fewer characters. The result has to stay the same, so have tests in place first.

Go through a function in this order, because each step makes the next one easier.

## 1. Remove what does nothing

- A branch that can't happen, because the types or an earlier check rule it out
- A parameter that every caller leaves alone, or gives the same value
- A variable that's assigned and returned on the next line, unless its name or type explains something
- A copy, conversion or sort whose effect nobody uses

## 2. Merge branches that mirror each other

**Don't**

```python
def is_out_of_range(reading: Reading, limit: float) -> bool:
    if reading.kind is Kind.MAXIMUM:
        if reading.value > limit:
            return True
        return False
    if reading.value < limit:
        return True
    return False
```

**Do this instead**

```python
def is_out_of_range(reading: Reading, limit: float) -> bool:
    if reading.kind is Kind.MAXIMUM:
        return reading.value > limit
    return reading.value < limit
```

When the same pair of branches returns in several functions, move the difference to the type that decides it, as [improving-code.md](improving-code.md#look-for-the-classes-that-are-missing) shows.

**Unless** merging needs a trick, such as multiplying by -1 to flip a comparison. Two clear branches beat one clever line.

## 3. Flatten it

Return early for special cases, so the main path isn't indented. Replace a flag that's set in a loop and read afterwards with `any`, `all`, `next` or a function that returns.

**Don't**

```python
found = None
for shelf in shelves:
    if found is None:
        if shelf.has_room:
            found = shelf
```

**Do this instead**

```python
free_shelf = next((shelf for shelf in shelves if shelf.has_room), None)
```

## 4. Split it by step, not by length

Extract a step when its name says more than its code, as [functions.md](functions.md#extract-a-helper-when-its-name-helps) explains. Undo extractions that failed: a private function with one caller, five parameters and a vague name reads better inline.

## 5. Remove waste you can see

Some costs need no measuring, because the better version is as clear:

| You see | Use |
|---|---|
| `in` on a list, inside a loop | A set or dict built once |
| The same call with the same arguments, twice in a function | A variable |
| Work inside a loop that doesn't depend on the loop | The same line, above it |
| A list built only to be summed or searched | A generator |
| A total recomputed from the start at each step | A running total |
| A Python loop over an array or dataframe | The library's own operation |

If a change makes the code harder to read, measure first, as `slow-code.md` in the `debugging` skill shows.
