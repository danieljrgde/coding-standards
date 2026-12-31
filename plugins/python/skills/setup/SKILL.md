---
name: setup
description: Adds the ruff, ty and pytest configuration of this Python standard to a project.
disable-model-invocation: true
---

# Set up the Python standard

Until a project has its own configuration, the plugin's hooks check it with the settings below. Its editor, CI and other people don't have the plugin, so each project needs its own copy. Astral's `uv`, `ruff` and `ty` skills cover how to run the tools.

## 1. Set the Python version

In `pyproject.toml`:

```toml
requires-python = ">=3.15"
```

ruff and ty read the version from there. If the project already allows an older version, ask before raising it. If there's no `pyproject.toml`, create it with `uv init`.

## 2. Add the tools to the project

```bash
uv add --dev "ruff>=0.17.8" "ty>=1.5.0" "pytest>=9.2"
```

You, the hooks and CI then all run the same versions. Older versions can't read the settings below. Leave out pytest if you don't copy its configuration.

## 3. Add the configuration to `pyproject.toml`

Copy the sections of [assets/pyproject.toml](assets/pyproject.toml) to the end of the project's `pyproject.toml`. Keep each heading, so it's clear where the settings of each tool start:

```toml
# ============================================================================
# ruff: linting and formatting (Python coding standard)
# ============================================================================
```

Copy the pytest section only if the project uses pytest or has no tests yet. Don't create a `ruff.toml`, `ty.toml` or `pytest.toml`.

What to do with configuration that's already there:

| You find | Do |
|---|---|
| A section with `(Python coding standard)` in its heading | It's an older copy. Show the user what changed in the standard, then update it. Keep the settings and exceptions the project added |
| The project's own `[tool.ruff]`, `[tool.ty]` or `[tool.pytest]` tables | Show the user what would change, and ask before replacing them. Carry over what describes the project, such as excluded folders. Never leave the same table twice, because the file then can't be read |
| `[tool.pytest.ini_options]` | It's the older form, and can't be used together with `[tool.pytest]`. Move what the project needs into the new table |
| `ruff.toml`, `.ruff.toml`, `ty.toml`, `pytest.toml` or `pytest.ini` | Move what the project needs into `pyproject.toml`, then delete the file, because it would override these sections. Ask first if the settings are the project's own |
| black, isort, flake8, pylint, mypy or pyright | Remove their configuration. Ask first if CI still runs them |

## 4. Clean up old caches

Caches now go in `.cache/`, one folder per tool. Delete the old `.ruff_cache` and `.pytest_cache` folders, and `.mypy_cache` if mypy is gone. If CI saves the old folders between runs, update those paths.

## 5. Check the project

```bash
uv run ruff check
uv run ruff format --check
uv run ty check
uv run pytest
```

Report the number of problems by rule.

## 6. Offer a CI check

The hooks only run in Claude Code. If the project has CI, offer to add the four commands above to it. If it's on GitHub without any, offer this as `.github/workflows/checks.yml`:

```yaml
name: Checks

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  checks:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: astral-sh/setup-uv@v10.4.2
      - run: uv sync --locked
      - run: uv run ruff check
      - run: uv run ruff format --check
      - run: uv run ty check
      - run: uv run pytest
```

Use the project's main branch, and check that the versions of both actions are current. Leave out pytest if there are no tests, because it fails when it finds none.

## 7. Ask before fixing existing code

Fixes and formatting can touch every file, so they belong in a commit of their own.

Never loosen a rule to make existing code pass. If a rule doesn't suit the project, tell the user and let them decide.
