---
name: design
description: Decides how Python code is shaped before it's written, covering what each function and class is responsible for, how data is modeled, which types to use, how parts depend on each other, and what callers can see. Use when adding a feature, module, class or public function, modeling data, choosing between a class, a dataclass, a dict and a plain function, or between inheritance, composition and protocols, annotating non-trivial code, passing in dependencies, or when code is hard to test, change or type.
---

# Python design

Good design here means that a change touches one place, and wrong use fails early. ruff and ty check the details, so this covers what they can't judge.

## Work in this order

1. **Data.** Write the types first. Once they rule out wrong states, much of the code disappears.
2. **Decisions.** Write plain functions that take that data and return a result.
3. **Effects.** Put files, network, database, clock and randomness in a thin layer around the decisions.
4. **Surface.** Expose the least that callers need.

## Read what you need

| You're deciding | Read |
|---|---|
| What fields exist, which can be missing, and what counts as valid | [data-modeling.md](references/data-modeling.md) |
| Whether to write a class, a dataclass, an enum or a dict, and how | [classes.md](references/classes.md) |
| What a function does, takes and returns, whether to extract one, or whether an object already does it | [functions.md](references/functions.md) |
| How parts use each other, or whether to inherit | [composition.md](references/composition.md) |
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
| A base class | A framework that requires one |
| A plugin system or registry | Code you don't control adding cases |

Never write the same logic twice, even in two modules: `shared-code.md` in the `organization` skill shows how to merge it and where to put it.

## Warning signs

| Sign | Likely fix |
|---|---|
| A test needs three patches to run | [Separate deciding from doing](references/functions.md#separate-deciding-from-doing) |
| The same `if kind == ...` in a second place | [Choose a variant once](references/composition.md#choose-a-variant-once) |
| A field that only means something when another is set | [Make wrong states impossible](references/data-modeling.md#make-wrong-states-impossible) |
| Changing one rule touches several files | Move the rule to one owner |
| A parameter passed through three functions unused | Build the object that needs it higher up |
| A type that's hard to write | The function accepts or returns too many things |
