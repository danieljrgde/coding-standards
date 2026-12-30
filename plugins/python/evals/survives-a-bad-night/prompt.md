---
tags: [robustness]
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

Write src/tides/history.py with `record_tides(url, path)`. It downloads the day's tides as JSON, such as {"date": "2026-05-04", "high_m": 3.9, "low_m": 0.6}, and adds them to the history at path, a JSON list with one entry per day. The history goes back twenty years and exists nowhere else. A scheduler runs this every night, and runs it again if it fails. Use only the standard library.
