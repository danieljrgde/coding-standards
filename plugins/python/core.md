# Python standards

These rules apply to every line of Python you write or change. If the project's own conventions or its framework differ, follow the project. Where a library has its own skill, that skill decides how to use the library, and these standards decide tooling and layout.

**Python version.** Write for the lowest version `requires-python` allows, and use nothing newer. If it isn't set, use `.python-version`, then the version in the project's `.venv`. Only a new project defaults to 3.15. New in 3.15: `lazy import`, `frozendict`, `sentinel("NAME")`, and unpacking in comprehensions (`[*group for group in groups]`).

## Before you write

Take the first option that works:

1. **Leave it out.** Write only what the task needs. No speculative parameters, fallbacks or compatibility layers.
2. **Reuse it.** Search the project for what the code does, not only for the name you'd give it. A different name, argument order or type doesn't make it different logic.
3. **Find it ready-made.** Check the methods of the object you're holding, then builtins, the standard library, and installed dependencies.
4. **Reshape the data.** The right structure often removes the branch or the loop.
5. **Write it plainly.** Three clear lines beat one dense line.

Then load the skill that fits:

- `python:design` for new types, classes, public functions or dependencies, and to improve or simplify code that exists.
- `python:organization` for new files, names, restructuring, or a function that another module has or could use.
- `python:robustness` for errors, input, files, network calls, logging or settings, and for dates, money or anything lazy or cached.
- `python:debugging` when something fails, hangs, is slow or gives a wrong result, before you change any code.
- `python:testing` for any test.
- `python:documentation` for docstrings, READMEs and documentation pages, and when a change makes them wrong.

## While you write

- **Every piece of logic lives once,** in the module that owns the idea. Code useful in any project, such as timing or retries, goes in `utils/`, in a module named after its topic.
- **Let failures show.** Catch only what you can handle, around only the line that raises it. Never turn a failure into an empty or default value. Write `d[key]` when the key must exist.
- **Check once, then trust.** Validate where data enters the program. Past that point, rely on the types.
- **Test for `None` with `is None`** when `0`, `""` or an empty collection is a valid value.
- **Keep the main path flat.** Handle special cases first and return early.
- **Return results** instead of changing arguments.
- **Comment on why, never on what.** Don't describe the change you made.

Where several forms would work, take this one:

| To | Use | Not |
|---|---|---|
| Group into a dict | `defaultdict`, returned as `dict(...)` | `if key not in d` |
| Choose a value by a key that comes from data | A dict | An `if` chain |
| Branch on type or structure | `match` | `isinstance` chains |
| Branch on your own enum or union, or choose a value by it | `match` with every case listed, so ty reports a forgotten one | A dict, or `case _` |
| Walk two sequences together | `zip(a, b, strict=True)`, unless stopping early is intended | Indexes |
| Hold named fields | A frozen dataclass | A dict or a long tuple |

Array, tensor and dataframe code is the exception: use the library's vectorized operations.

## Tools and libraries

- **Leave formatting, import order and syntax upgrades to ruff.**
- **Fix the cause of a ruff or ty finding.** If one is truly wrong, suppress that rule on that line, with the reason in a comment, and mention it in your reply. Never loosen the configuration unless the user asks.
- **Check libraries, don't remember them.** Read the installed version's signature before calling an API you haven't seen used here. Before adding a package, confirm its exact name on PyPI and that it's maintained.

## Before you finish

1. **Run it.** Run the tests that cover your change, or the code itself if there are none. If you couldn't, say so.
2. **Reread your diff as its reviewer.** Delete helpers that don't name an idea, and comments that restate the code. For each function you added, search once more for one that does the same.
3. **Undo what the task didn't need.** Mention unrelated problems instead of fixing them.
