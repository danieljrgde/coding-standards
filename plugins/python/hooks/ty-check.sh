#!/bin/sh
# Print the type problems ty finds. before-finish.sh runs it.
# If the project configures ty, this checks every file, because a change can break callers elsewhere.
# Otherwise it checks only the files that aren't pushed yet, using this standard.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"
ty=$(command_for ty) || exit 0

check() {
    $ty check --no-progress --output-format concise "$@" 2>&1 | grep -v -e '^Found [0-9]* diagnostic' -e '^All checks passed'
}

if configures ty; then
    check
    exit 0
fi

set --
while IFS= read -r file; do
    [ -n "$file" ] && set -- "$@" "$file"
done <<FILES
$(unpushed_python)
FILES
[ $# -gt 0 ] || exit 0

# Without the project's environment, ty can't find the installed packages.
[ -d .venv ] || [ -n "$VIRTUAL_ENV" ] || set -- --ignore import-not-found "$@"

# ty accepts only a ty.toml here, so make one from the [tool.ty] tables.
ty_config=$(mktemp)
trap 'rm -f "$ty_config"' EXIT
awk '/^\[/ { is_ty = sub(/^\[tool\.ty\./, "[") } is_ty' "$standard" > "$ty_config"
check --config-file "$ty_config" "$@"
exit 0
