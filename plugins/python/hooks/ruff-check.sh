#!/bin/sh
# Print what ruff finds in the Python files Claude changed, except what was there before.
# before-finish.sh runs it.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"
prepare_ruff || exit 0

check() {
    run_ruff check --quiet --output-format concise "$@" 2>&1
}

known=$(mktemp)
trap 'rm -f "$known"' EXIT
tab=$(printf '\t')

changed_python | while IFS=$tab read -r old file; do
    snapshots show "$before:$old" 2>/dev/null | check --stdin-filename "$file" - > "$known"
    check "$file" | new_findings "$known"
    if is_safe_to_format "$old" "$file" && ! run_ruff format --check --quiet "$file" >/dev/null 2>&1; then
        echo "$file: not formatted. Run: $ruff format ${ruff_config:+--config '$ruff_config' }'$file'"
    fi
done
