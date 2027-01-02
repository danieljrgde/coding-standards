# Writing a page

## Show it, then explain it

**Don't**

```markdown
The `Retry` class encapsulates a configurable retry policy. It supports several
backoff strategies, which can be combined with a predicate to determine …
```

**Do this instead**

````markdown
Some requests fail once and work the next time. `Retry` tries them again:

```python
retry = Retry(attempts=3)
retry.call(download, url)
```

It waits longer after each attempt: 1 second, then 2, then 4.
````

Start with the problem the reader has, then the smallest thing that solves it, then what just happened. Options and special cases come after that.

## Add one idea at a time

Each example builds on the one before and adds one thing. The reader should be able to say what's new in it.

- Explain a word where it first appears, in the same sentence. Link to the glossary if there is one.
- Use one scenario through the whole page, with the same names and numbers.
- If a step needs something from a later page, the order of the pages is wrong.

## Use plain words

**Don't**

```markdown
Utilizing the aforementioned parameter facilitates mitigation of adverse price movement.
```

**Do this instead**

```markdown
With `stop`, you sell automatically when the price falls too far.
```

- Short sentences, and "you" for the reader.
- The same word for the same thing everywhere, and it's the word in the code.
- Leave out "simply", "just" and "easy". They only hurt the reader who is stuck.
- Don't praise the project. Say what it does, and what it doesn't.

## Write examples that run

**Don't**

```python
result = process(data, ...)  # data: your data
```

**Do this instead**

```python
orders = [Order(price=20), Order(price=5)]
print(total(orders))
```

```text
25
```

- Include the imports and the data, so that a copy of it works.
- Show the real output, copied from a run. Never write it from memory.
- Use made-up data that gives the same result every time.
- Let a test run the examples if there are more than a few. They go out of date first.

## Draw what has a shape

| To show | Use |
|---|---|
| Steps with branches, or a life cycle | A flow chart or state diagram |
| Who asks whom, in which order | A sequence diagram |
| How a number moves or compares | A plot, made by the code it documents |
| Options and when to use each | A table |
| A formula | The formula, then the same with real numbers |

Say in the text what the reader should see in it. Keep a diagram to about eight boxes, and split it if it needs more. If one sentence says the same, write the sentence.

## State the limits

Say what doesn't work, what's only approximate, and which mistake is easy to make. Put it next to the thing itself, because nobody reads a page called "Limitations" in time.
