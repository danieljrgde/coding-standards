---
name: design
description: Decides how Python code is shaped, both new code and code that should get better, covering which classes should exist, what each function and class is responsible for, how data is modeled, which types to use, how parts depend on each other, and what callers can see. Use when improving, simplifying, redesigning or reviewing the structure of existing code, removing or merging classes, or fixing a class hierarchy. Also when adding a feature, module, class or public function, modeling data, choosing between a class, a dataclass, a dict and a plain function, or between inheritance, composition and protocols, annotating non-trivial code, passing in dependencies, or when code is hard to test, change or type.
---

# Python design

Good design here means that a change touches one place, and wrong use fails early. ruff and ty check the details, so this covers what they can't judge.

## Work in this order

1. **Data.** Write the types first. Once they rule out wrong states, much of the code disappears.
2. **Decisions.** Write plain functions that take that data and return a result.
3. **Effects.** Put files, network, database, clock and randomness in a thin layer around the decisions.
4. **Surface.** Expose the least that callers need.

## Improving code that exists

Read [improving-code.md](references/improving-code.md) first. It starts from the whole: which classes to remove, merge, add or keep. Then use the rest of this skill for each part. Load `organization` for names and files, and `robustness` for errors and logging.

Be as thorough as the request. "Improve the design" means changing the structure where it's weak, not only polishing lines.

## Read what you need

| You're deciding | Read |
|---|---|
| What fields exist, which can be missing, and what counts as valid | [data-modeling.md](references/data-modeling.md) |
| Whether to write a class, a dataclass, an enum or a dict, and how | [classes.md](references/classes.md) |
| What a function does, takes and returns, whether to extract one, or whether an object already does it | [functions.md](references/functions.md) |
| Whether to inherit, and what belongs in a base class | [inheritance.md](references/inheritance.md) |
| How parts get and use each other | [composition.md](references/composition.md) |
| How to make a function shorter, clearer or cheaper | [simplifying.md](references/simplifying.md) |
| How to annotate something that isn't obvious | [typing.md](references/typing.md) |
| What other code may call, or how to change it safely | [api-surface.md](references/api-surface.md) |

## Add structure only when you can point to the reason

Start with functions and dataclasses in one module.

**Don't**

```python
class GreeterBase(ABC):  # one implementation, one method, no state
    @abstractmethod
    def greet(self, name: str) -> str: ...


class PoliteGreeter(GreeterBase):
    def greet(self, name: str) -> str:
        return f"Hello, {name}"
```

**Do this instead**

```python
def greeting(name: str) -> str:
    return f"Hello, {name}"
```

| Add | When you have |
|---|---|
| A function | A step with a name, a second use, or its own test |
| A class | State that several methods share and change |
| A protocol | Two implementations, counting a test fake |
| A parameter | Two callers that need different values |
| A generic type | An output type that depends on an input type |
| A base class | Children that share real behavior, users who add their own, or a framework that requires one |
| A registry | Cases that are looked up by name, and added by code you don't control |

Never write the same logic twice, even in two modules: `shared-code.md` in the `organization` skill shows how to merge it and where to put it.

## Warning signs

| Sign | Likely fix |
|---|---|
| A test needs three patches to run | [Separate deciding from doing](references/functions.md#separate-deciding-from-doing) |
| A base class that's empty, or that no code asks for | [Remove the level](references/inheritance.md#keep-the-tree-shallow) |
| Tuples read by position, or dicts with the same keys | [Add the missing class](references/improving-code.md#look-for-the-classes-that-are-missing) |
| The same `if kind == ...` in a second place | [Choose a variant once](references/composition.md#choose-a-variant-once) |
| A field that only means something when another is set | [Make wrong states impossible](references/data-modeling.md#make-wrong-states-impossible) |
| Changing one rule touches several files | Move the rule to one owner |
| A parameter passed through three functions unused | Build the object that needs it higher up |
| A type that's hard to write | The function accepts or returns too many things |
