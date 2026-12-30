# Slow code

## Measure first

The slow part is rarely where you'd expect. Agree on what's fast enough, measure with realistic data, and write the number down.

| You want to know | Use |
|---|---|
| Where the time goes, on 3.15 and later | `python -m profiling.sampling run script.py` |
| The same, on older versions | `uvx py-spy record -o profile.svg -- python script.py` |
| Where a running process spends it | `python -m profiling.sampling attach PID`, or `uvx py-spy top --pid PID` |
| How long one small piece takes | `python -m timeit -s "setup" "code"` |
| Where memory goes | `tracemalloc` |

Compare total time with processor time. If the program mostly waits, faster Python won't help: look at its queries and requests.

## Fix the biggest cause first

Take the first that applies:

1. **Don't do it.** Skip work whose result nobody uses.
2. **Do it once.** Move it out of the loop.
3. **Do it together.** Send one query or request for many items.
4. **Use the right structure.** A set or dict for lookups, a `deque` for a queue.
5. **Let a library do it.** Use vectorized operations for arrays and tables.
6. **Do several at once.** See `concurrency.md` in the `robustness` skill.
7. **Cache it.** This is last, because now it can be out of date.

## Watch for work hidden in a loop

**Don't**

```python
for order in orders:
    customer = store.find_customer(order.customer_id)  # one query per order
    if order.sku in discontinued:  # a list, searched from the start each time
        notify(customer, order)
```

**Do this instead**

```python
discontinued_skus = set(discontinued)
affected = [order for order in orders if order.sku in discontinued_skus]
customers = store.customers_by_id({order.customer_id for order in affected})
for order in affected:
    notify(customers[order.customer_id], order)
```

The same goes for `list.pop(0)`, adding to a dataframe row by row, compiling or connecting inside the loop, and a lazy ORM field that runs a query when read.

## Stop when it's fast enough

Measure again with the same data, and give both numbers in your reply. If a change made no clear difference, undo it. Keep code that's harder to read only when the gain matters, with a comment that says how much it saved.
