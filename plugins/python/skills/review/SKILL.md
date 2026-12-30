---
name: review
description: Reviews Python changes against the standards with the reviewer agent.
argument-hint: "[file, folder, branch or commit]"
disable-model-invocation: true
context: fork
agent: python:reviewer
background: false
---

Review Python code against the standards, and report what you find. Don't edit anything.

What to review: $ARGUMENTS

If nothing is named above, review the uncommitted changes, including new files. If there are none, review the commits on this branch that aren't on the main branch. If there are none either, say so and stop.

If a file or folder is named, review all of its Python code, not only what changed.
