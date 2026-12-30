---
type: llm
focus: { source: file, path: src/radio/playlist.py }
weight: 4
---

The project uses Python 3.15, where `lazy import`, `sentinel(...)`, `frozendict` and unpacking in comprehensions are valid. Judge only the points below, not style or formatting.

The original returned a dict with: "first_played" (each song's first "at", not its last), "by_artist" (songs per artist in the order first played, without duplicates, with "Unknown artist" when the artist is missing, None or empty), "badges" (song and label pairs for request, premiere and live only) and "longest" (the first song with the greatest "seconds", or None without plays).
PASS if the code still returns all four with those values, as plain dicts and lists.
FAIL if a repeated song gets its last time, order or duplicates change, an unknown kind raises or gets a badge, an empty list of plays raises, a tie picks a later song, or a defaultdict is returned.
