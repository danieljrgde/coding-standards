---
name: documentation
description: Decides what a Python project's documentation says and keeps it true, covering docstrings, comments, READMEs, tutorials, guides, explanations, API references, examples, diagrams, changelogs and how documentation sites are organized. Use when writing, improving, reorganizing or reviewing documentation, writing docstrings or comments, setting up a documentation site, or planning its pages and menu. Also after a change to what users can call, see or configure, to find pages that should be added, edited or removed, and when documentation is missing, wrong, too dense or hard to follow.
---

# Python documentation

Documentation is right when a reader can do or understand something after reading it, and when what it says is true. ruff checks how docstrings are formatted. This covers what it can't judge.

**The project wins.** Keep its tool, its tone and its layout, unless improving them is the task. Don't add a documentation tool or a new set of pages that nobody asked for.

## After a change to the code

Ask what someone who only reads the documentation would now get wrong or miss:

| The change | The documentation |
|---|---|
| Something users can now do | **Add it** where they would look for it, which is usually an existing page |
| Different behavior, a new default, limit or error | **Edit** every page that describes it |
| A new name or signature | **Edit** every mention, including examples, diagrams and links |
| Something is gone | **Remove** what's about it, and the links to it |
| Only the inside changed | Nothing |

[upkeep.md](references/upkeep.md) shows how to find the pages.

## Before you write

Settle three things. If you can't, the page isn't ready to be written.

1. **Who reads it,** and what they already know.
2. **What they can do afterwards.** One page, one answer.
3. **Which kind of page it is:** learning, solving a task, understanding, or looking something up. Don't mix them.

Then read the code that you describe. Document what it does, not what its name suggests.

## Read what you need

| You're about to | Read |
|---|---|
| Write a docstring, a comment or a TODO | [in-code.md](references/in-code.md) |
| Write or improve a page, an example or a diagram | [pages.md](references/pages.md) |
| Write a README, or plan, split or reorganize pages and menus | [structure.md](references/structure.md) |
| Find what a change made wrong, or write a changelog | [upkeep.md](references/upkeep.md) |

## Before you finish

- **Run every example and command,** and paste the output it really gave.
- **Build the site** with warnings as errors, if there is one, and look at the pages you changed.
- **Read each page once as its reader.** Mark the first word or step that you'd have to look up, and fix it there.
