#!/bin/sh
# Run the evals: evals/run.sh [claude plugin eval options]
# This uses your Claude plan or API credit: each case starts Claude several times, with and without the plugin.
#
# Claude Code disables this plugin when Astral's plugin is missing, and evals load no
# other plugins. So this evaluates a temporary copy that doesn't declare the dependency.
set -eu

plugin=$(cd "$(dirname "$0")/.." && pwd)
copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT

cp -R "$plugin/." "$copy"
rm -rf "$copy/evals/results"
uv run --no-project --quiet python -c '
import json, sys
manifest = json.load(sys.stdin)
del manifest["dependencies"]
print(json.dumps(manifest))
' < "$plugin/.claude-plugin/plugin.json" > "$copy/.claude-plugin/plugin.json"

"${CLAUDE:-claude}" plugin eval "$copy" --trust-plugin --scaffold --no-publish \
    --output-dir "$plugin/evals/results/$(date +%Y-%m-%dT%H-%M-%S)" \
    --allow-tools Write Edit Bash "$@"
