# Contributing

## Where a rule goes

Take the first that fits:

1. **Configuration.** If ruff or ty can enforce it, add it to the [configuration template](plugins/python/skills/setup/assets/pyproject.toml). Check the rule against the current versions, not from memory.
2. **A hook,** if a script can check it and it must happen every time.
3. **A skill,** if it takes judgment. Put details that only some tasks need in `references/`.
4. **[core.md](plugins/python/core.md),** only if it matters for nearly every line of Python. Every session pays for its length, and hook output over 10,000 characters is cut off.

Keep rules independent of frameworks. Each one lives in one place, and the others link to it.

## How to write one

Show the mistake, then what to do instead, in the smallest example that makes the point. Add "Unless" where the rule has real exceptions. Skip what Claude already does well without being told.

## Checking a change

```bash
claude plugin validate .
claude plugin validate plugins/python
```

To try it, start Claude Code with `claude --plugin-dir plugins/python`, with Astral's plugin installed.

The evals in [plugins/python/evals](plugins/python/evals) compare Claude with and without the plugin. They're optional, because they use your Claude plan or API credit. Run one case at a time:

```bash
plugins/python/evals/run.sh --case finds-the-cause --runs 1
```

Don't reuse an example from the skills in an eval case. It would only show that Claude can copy it.
