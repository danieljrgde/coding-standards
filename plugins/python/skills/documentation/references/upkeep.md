# Keeping documentation true

## Find every page a change touches

A search for the function's name finds only the easy ones. Search for:

1. **The names:** old and new, also of parameters, settings, commands and files.
2. **What it does, in the reader's words.** A page about "late fees" may never mention `overdue_penalty`.
3. **Values:** the old default, limit, unit or error message, and outputs shown under examples.
4. **Pictures:** diagrams, plots and screenshots that show the old behavior.

Look in the README, the documentation folder, docstrings, example scripts, `--help` texts, and instructions for coding agents, such as `CLAUDE.md`.

## Add where people already look

**Don't** add a page called "New retry options".

**Do this instead,** put the option into the page about failed requests, at the point where a reader would need it.

Give something a page of its own when it's a new idea, or when it would interrupt the page it's on. Add it to the menu, and link to it from the page that leads there.

## Describe how it is, not how it changed

**Don't**

```markdown
`fetch` now waits 10 seconds instead of 30.
```

**Do this instead**

```markdown
`fetch` waits 10 seconds for an answer.
```

The reader of a page doesn't know the old version. What changed belongs in the changelog.

## Remove what no longer helps

Delete text about things that are gone, and workarounds for problems that are fixed. If two pages say the same, keep the better one and link to it. Tell the user when you delete a whole page.

## Write a changelog for users

Only if the project keeps one. Say what users notice and what they have to do, and leave out the inside:

**Don't**

```markdown
- Refactored RetryPolicy and bumped dependencies
```

**Do this instead**

```markdown
- `fetch` waits 10 seconds by default, not 30. Pass `timeout=30` to keep the old behavior.
```

## Know when to leave it

Most changes need no edit. Don't document private code, don't repeat a docstring on a page, and don't add a sentence only to show that you looked.
