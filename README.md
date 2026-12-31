# coding-standards

Coding standards for [Claude Code](https://code.claude.com), as plugins. There's one so far: `python`. It makes Claude write Python the way a careful senior engineer would, and checks the result with ruff and ty.

## Install

You need [uv](https://docs.astral.sh/uv/). In Claude Code, add Astral's marketplace first, because this plugin depends on theirs and won't load without it:

```text
/plugin marketplace add astral-sh/agent-plugins
/plugin marketplace add danieljrgde/coding-standards
/plugin install python@coding-standards
```

Then, in each Python project, run `/python:setup` once. It adds the ruff, ty and pytest configuration to `pyproject.toml`, each in its own marked section, and offers a CI check.

## What it does

| When | What happens |
|---|---|
| A session starts, or Python first comes up | Claude gets a [short set of principles](plugins/python/core.md) |
| Claude edits a Python file | ruff formats it, unless the committed version wasn't formatted |
| Claude is about to finish | ruff and ty check the work that isn't pushed yet. New suppressions, skipped tests and changed settings are questioned |

If the checks find something, Claude goes back to fix it, at most twice. After that, you see what's left.

A project without ruff or ty configuration is checked with the plugin's own, so every project gets both. The project's configuration always wins.

## Skills

Claude loads these when they fit the task:

| Skill | Covers |
|---|---|
| `design` | Data, functions, classes, types, dependencies, public interfaces |
| `organization` | Names, files, shared code, imports, docs, refactoring |
| `robustness` | Errors, input, network calls, concurrency, logging, settings |
| `debugging` | Finding the cause of crashes, hangs, wrong results and slow code |
| `testing` | What to test, and how |

You start the other two yourself:

- `/python:setup` configures a project.
- `/python:review` looks for duplicated logic, misplaced code and hidden failures in your current changes, or in what you name, such as `/python:review src/billing`. It only reports.

New projects start on Python 3.15. Existing ones keep their version.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Licensed under [MIT](LICENSE).
