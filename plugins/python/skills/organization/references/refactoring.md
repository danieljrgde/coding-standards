# Refactoring

Refactoring changes the structure and nothing else. Whoever calls the code shouldn't notice.

## Pin the behavior first

Old code does things nobody remembers deciding. Before changing it, write tests that record what it does today, through the functions that other code calls.

**Don't**

```python
def test_price_rounds_correctly():
    assert ticket_price(7.125) == 7.13  # what you think it should do
```

**Do this instead**

```python
@pytest.mark.parametrize(
    ("base", "current"),
    [(7.125, 7.12), (0, 0), (-1, -1)],  # recorded, not judged
)
def test_price_stays_the_same(base, current):
    assert ticket_price(base) == current
```

Run the code to get the values, including for empty, missing and invalid input. If one looks wrong, keep it and tell the user: other code may depend on it. Once the refactoring is done, replace these tests with ones that name a behavior, or delete those that add nothing.

**Unless** good tests already cover it. Then run them before you start, so you know they pass.

## Take steps that each leave it working

1. Make one kind of change: rename, move, extract or inline.
2. Run the tests.
3. Repeat.

If a step breaks something and the reason isn't clear within minutes, undo it and take a smaller one. Never mix in a fix or a feature: finish one, then start the other, so each can be reviewed alone.

## Untangle in this order

1. **Delete** code that nothing reaches. Search for the name in strings, config and entry points too.
2. **Rename** what misleads, so the rest becomes readable.
3. **Separate deciding from doing,** as `functions.md` in the `design` skill shows. Most of the value is here.
4. **Merge duplicates,** as [shared-code.md](shared-code.md) shows. Check first that they really do the same, including at the edges.
5. **Move** pieces to the module that owns them.

Stop when the code is clear enough for the task at hand. It doesn't have to be perfect.

## Replace large parts gradually

**Don't** rewrite a big module in one go and switch over at the end. Nobody can review it, and the old one keeps changing meanwhile.

**Do this instead:** put the new version behind the function that callers already use, move one case at a time, and delete the old path for each case as you go.

## Ask before you widen it

Clean up the code the task names. If the real problem is elsewhere, or a public name or file format would have to change, say so and let the user decide.
