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
uvx pytest
claude plugin validate .
claude plugin validate plugins/python
```

The [tests](tests) are free, because no model runs. They send the hooks the same events as Claude Code, from a throwaway project, and run ruff on every "Do this instead" example. They also run on GitHub, on Linux and macOS.

When you fix a hook, first add a test that fails. To try a change yourself, start Claude Code with `claude --plugin-dir plugins/python`, with Astral's plugin installed.
