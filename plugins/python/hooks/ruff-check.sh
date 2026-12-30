#!/bin/sh
# Print what ruff finds in the Python files that aren't pushed yet, except what was there before.
# before-finish.sh runs it.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"
prepare_ruff || exit 0

check() {
    run_ruff check --quiet --output-format concise "$@" 2>&1
}

before=$(mktemp)
trap 'rm -f "$before"' EXIT
base=$(pushed_commit)

unpushed_python | while IFS= read -r file; do
    git show "$base:./$file" 2>/dev/null | check --stdin-filename "$file" - > "$before"
    check "$file" | new_findings "$before"
done

edited_python | while IFS= read -r file; do
    if is_safe_to_format "$file" && ! run_ruff format --check --quiet "$file" >/dev/null 2>&1; then
        echo "${file#./}: not formatted. Run: $ruff format ${ruff_config:+--config '$ruff_config' }'$file'"
    fi
done
