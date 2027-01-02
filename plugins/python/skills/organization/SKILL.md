---
name: organization
description: Makes the names, files and folders of a Python project fit together. Decides what code is called, where it lives and how a file is laid out, covering names, project and package structure, shared code and utils, order within modules and classes, imports, and circular imports. Use when creating, moving, renaming or splitting Python files, starting a project, naming a function, class or variable, deciding where new code belongs, adding a helper or utility, reusing or merging duplicated logic, cleaning up or restructuring old code, or improving the names or folders of a project.
---

# Python organization

ruff already enforces letter case, import order, absolute imports, private access and docstring format. This skill covers what it can't: which name, which file, which order.

**The project wins.** If the framework prescribes a layout, or the project already has a consistent one, follow it. Two conventions in one project are worse than either alone.

**A name or place is right only in its context.** Each one can follow every rule here, and the set can still make no sense. Before naming or moving anything, learn [the project's words](references/naming.md#learn-the-projects-words-first) and [read its tree](references/project-layout.md#read-the-tree-as-a-whole).

## Where does this code go?

First make sure it doesn't exist yet, under any name. Then take the first place that fits:

1. **The module that already owns the idea.** Search for the noun, such as `invoice`, before creating a file.
2. **`utils/<topic>.py`,** if it would make sense in an unrelated project, such as a timer or a retry.
3. **A new module named after the idea,** when no module owns it.

When another module needs the same logic, import it or move it. Never copy it.

## Read what you need

| You're about to | Read |
|---|---|
| Add a function that something else has or could use, or merge duplicates | [shared-code.md](references/shared-code.md) |
| Name anything, or rename it | [naming.md](references/naming.md) |
| Start a project, add a package, split or move files, or decide where tool settings go | [project-layout.md](references/project-layout.md) |
| Write a new module or class, or reorder one | [module-layout.md](references/module-layout.md) |
| Add imports or exports, or fix a circular import | [imports.md](references/imports.md) |
| Clean up or restructure code that already works | [refactoring.md](references/refactoring.md) |

## Moving and renaming

- **Do it when the task calls for it,** or when you'd otherwise write a second copy. If you only noticed it, mention it.
- **Keep the move separate from behavior changes,** so the diff can be reviewed.
- **Search for the old name everywhere,** including strings, config, docs and tests.
- **Update every caller, and don't leave an alias behind.** If code outside the project imports the old name, deprecate it instead, as `api-surface.md` in the `design` skill shows.
