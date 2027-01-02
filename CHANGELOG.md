# Changelog

## 0.2.0 (unreleased)

- `design` improves existing code: which classes to remove, merge or add, when to inherit, and how to simplify functions
- `organization` judges names and folders as a whole, keeps tool settings in `pyproject.toml`, and limits section headings
- `robustness` says which events are worth logging
- Hooks report only what changed since the user's last message, follow moved files, and find the right settings in projects with subfolders
- A new hook reminds Claude to load the skills that fit a change, also when a script makes it
- `documentation` is a new skill for docstrings, READMEs, pages and menus, and for keeping them true
- A new check asks Claude whether the documentation still fits, once the code is done
- The configuration template rejects a `# type: ignore` that names no rule

## 0.1.0 (unreleased)

First version of the `python` plugin:

- Core principles, loaded only when Python is involved
- Skills: `design`, `organization`, `robustness`, `debugging`, `testing`, `setup` and `review`
- A `reviewer` agent, which `/python:review` starts
- Hooks that format with ruff, check with ruff and ty, and question weakened checks
- Eval cases
