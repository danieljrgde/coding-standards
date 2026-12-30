#!/bin/bash
# Create the project Claude starts from.
set -euo pipefail

mkdir -p src/radio tests
touch src/radio/__init__.py

cat > pyproject.toml <<'EOF'
[project]
name = "radio"
version = "0.1.0"
requires-python = ">=3.15"
EOF

cat > src/radio/playlist.py <<'EOF'
"""Summarize what was played."""


def summarize(plays):
    first_played = {}
    for i in range(len(plays)):
        p = plays[i]
        if p["song"] not in first_played:
            first_played[p["song"]] = p["at"]
    by_artist = {}
    for p in plays:
        a = p.get("artist")
        if a == None or a == "":
            a = "Unknown artist"
        if a in by_artist:
            if p["song"] not in by_artist[a]:
                by_artist[a].append(p["song"])
        else:
            by_artist[a] = [p["song"]]
    badges = []
    for p in plays:
        if p["kind"] == "request":
            b = "Requested"
        elif p["kind"] == "premiere":
            b = "New"
        elif p["kind"] == "live":
            b = "Live session"
        else:
            b = None
        if b is not None:
            badges.append((p["song"], b))
    longest = None
    for p in plays:
        if longest is None:
            longest = p
        elif p["seconds"] > longest["seconds"]:
            longest = p
    return {
        "first_played": first_played,
        "by_artist": by_artist,
        "badges": badges,
        "longest": longest["song"] if longest else None,
    }
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "Start"
