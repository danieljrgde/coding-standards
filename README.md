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
| Claude edits a Python file | ruff formats it, unless it wasn't formatted before |
| Claude adds classes, functions, tests, files or error handling without loading the skill that covers it | Claude is reminded to load it, at most once per message. Small edits don't trigger this |
| Claude is about to finish | ruff and ty check what changed since your message. Problems that were already there are left out. New suppressions, skipped tests and changed settings are questioned |
| A page names code that changed, or there's a new public name, and the checks pass | Claude is asked once per message whether the documentation still fits, with the pages to look at. It isn't asked if it already edited the documentation, unless that still mentions names that are gone |

If the checks find something, Claude goes back to fix it, at most twice. After that, you see what's left.

A project without ruff or ty configuration is checked with the plugin's own, so every project gets both. The project's configuration always wins.

## Skills

Claude loads these when they fit the task:

| Skill | Covers |
|---|---|
| `design` | Data, functions, classes, types, dependencies, public interfaces |
| `organization` | Names, files, shared code, imports, refactoring |
| `robustness` | Errors, input, network calls, concurrency, logging, settings |
| `debugging` | Finding the cause of crashes, hangs, wrong results and slow code |
| `testing` | What to test, and how |
| `documentation` | Docstrings, READMEs, pages and menus, and keeping them true after a change |

You start the other two yourself:

- `/python:setup` configures a project.
- `/python:review` looks for duplicated logic, misplaced code and hidden failures in your current changes, or in what you name, such as `/python:review src/billing`. It only reports.

New projects start on Python 3.15. Existing ones keep their version.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Licensed under [MIT](LICENSE).
