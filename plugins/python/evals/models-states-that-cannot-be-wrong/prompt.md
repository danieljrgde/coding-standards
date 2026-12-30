---
tags: [design]
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

In src/lockers/locker.py, record what a locker is doing. It can be free, reserved with a pickup code until some moment, occupied by a parcel since some moment, or out of order for a reason. Add `status_line(locker)`, which returns one line of text for the display.
