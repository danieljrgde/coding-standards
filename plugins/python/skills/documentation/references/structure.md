# Organizing documentation

## Separate the four kinds of page

| Kind | The reader wants to | Written as |
|---|---|---|
| Tutorial or course | Learn, without knowing what to ask | Steps in a fixed order, each one working |
| Guide | Finish one task they already know | The steps for that task, nothing else |
| Explanation | Understand how or why it works | Text, diagrams, numbers to check by hand |
| Reference | Look up a name or an option | Complete, short, the same layout on every page |

**Don't** explain the theory in the middle of a tutorial, or teach in the reference. Link from one to the other.

A small project needs only a README. Add a kind when readers ask for it, not to fill the table.

## Let a course progress

**Don't** sort lessons by feature or by module:

```text
Backoff
Client
Errors
Sessions
```

**Do this instead,** sort them by what the reader can do next:

```text
1. Your first request
2. When a request fails
3. Many requests at once
4. A complete downloader
```

- Start with the smallest thing that gives a result, and with the basic ideas that everything else uses.
- Each lesson uses only what came before. End with complete, realistic cases that combine it all.
- Give each part an overview: what you'll learn, and what you need to know first.

## Make the menu readable on its own

Someone who reads only the menu should understand what the project does and where to start.

- **Name pages after what the reader looks for:** "When a request fails", not "RetryPolicy overview". In the reference, use the names from the code.
- **Group by the reader's idea, not by the folder in the code.** A class belongs with the topic people use it for.
- **About seven entries on each level.** Then add a level, or merge pages.
- **Folders follow the menu,** so a page is as easy to find in the repository.
- **Each topic has one home.** Other pages link there.

## Keep the reference light

One page with every signature is complete, and nobody can read it.

- Start with an overview: a table of names, one line each.
- Give each class or function its own page or section, with its signature, arguments and a short example.
- Generate it from the docstrings, so there's only one text to keep true.
- Include optional parts, and say what to install for them. What isn't listed doesn't exist for the reader.

## Write a README someone can follow

Cover, in this order:

1. What it does, in one or two sentences
2. How to install it
3. The shortest useful example
4. How to configure it
5. How to run the tests

Link to longer documents instead of growing the README.

## Moving pages

Update the menu, and every link to the old address, including those in docstrings and the README. If the site is public, redirect the old address when the tool can. Before you delete a page, check that each thing it says still has a home.
