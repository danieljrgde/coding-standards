---
tags: [reuse]
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

In src/greenhouse/windows.py, add `glass_gets_wet(glass_celsius, air_celsius, relative_humidity)`. Water condenses on glass that's colder than the temperature at which the air is saturated. Use the Magnus formula for that temperature, with 17.62 and 243.12.
