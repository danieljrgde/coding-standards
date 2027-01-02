#!/bin/sh
# Print the type problems ty finds, except what was there before. before-finish.sh runs it.
# If the project configures ty, this checks every file, because a change can break callers elsewhere.
# Otherwise it checks only the files Claude changed, using this standard.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

top=$PWD
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

has_ty_config() {
    [ -f "$1/ty.toml" ] || grep -qs '^\[tool\.ty[].]' "$1/pyproject.toml"
}

# Print the folder ty should run in for a file: the closest with an environment or ty configuration.
# A repository can hold several projects, each with its own packages.
root_of() {
    folder=$(dirname "$1")
    while [ "$folder" != . ] && [ ! -d "$folder/.venv" ] && ! has_ty_config "$folder"; do
        folder=$(dirname "$folder")
    done
    echo "$folder"
}

# Whether ty finds configuration for $root, there or in a parent folder of the same repository.
is_configured() {
    folder=$(cd "$root" 2>/dev/null && pwd) || return 1
    repository=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
    until has_ty_config "$folder"; do
        [ "$folder" = "$repository" ] || [ "$folder" = / ] && return 1
        folder=$(dirname "$folder")
    done
}

# Run ty in $root, inside the given copy of the project: check <copy> [ty options]
# The findings have paths from the project's folder.
check() (
    cd "$1/$root" 2>/dev/null || exit 0
    shift
    if [ -x "$environment/bin/ty" ]; then
        "$environment/bin/ty" check --no-progress --output-format concise "$@"
    else
        uvx --quiet ty check --no-progress --output-format concise "$@"
    fi 2>&1 | grep -v -e '^Found [0-9]* diagnostic' -e '^All checks passed' |
        if [ "$root" = . ]; then cat; else awk -v root="$root/" '{ print root $0 }'; fi
)

# Give files that moved their new path, so their old findings are recognized.
with_new_paths() {
    awk '
        FILENAME != "-" { split($0, path, "\t"); new_path[path[1]] = path[2]; next }
        { end = index($0, ":"); file = substr($0, 1, end - 1) }
        file in new_path { $0 = new_path[file] substr($0, end) }
        { print }
    ' "$scratch/changed" -
}

# Without the project's environment, ty can't find the installed packages. Everything that comes from them
# then has an unknown type, which these rules would report in correct code.
without_packages="--ignore import-not-found --ignore unsound-return --ignore non-exhaustive-match"

# Print the new findings in $root. The code from before is only checked if there are any.
check_root() {
    environment=$top/$root/.venv
    [ -d "$environment" ] || environment=$top/.venv

    set --
    if ! is_configured; then
        while IFS=$(printf '\t') read -r _ file; do
            [ "$(root_of "$file")" = "$root" ] && set -- "$@" "${file#"$root"/}"
        done < "$scratch/changed"
        [ $# -gt 0 ] || return
        set -- --config-file "$scratch/ty.toml" "$@"
        [ -d "$environment" ] || [ -n "$VIRTUAL_ENV" ] || set -- $without_packages "$@"
    fi
    [ -d "$environment" ] && [ ! -d "$root/.venv" ] && set -- --python "$environment" "$@"

    check "$top" "$@" > "$scratch/findings"
    [ -s "$scratch/findings" ] || return

    if [ ! -d "$scratch/before" ]; then
        mkdir "$scratch/before"
        snapshots archive "$before" | tar -xf - -C "$scratch/before"
    fi
    set --
    is_configured || set -- --config-file "$scratch/ty.toml"
    if [ -d "$environment" ]; then
        set -- --python "$environment" "$@"
    elif [ -z "$VIRTUAL_ENV" ]; then
        set -- $without_packages "$@"
    fi
    check "$scratch/before" "$@" | with_new_paths > "$scratch/known"
    new_findings "$scratch/known" < "$scratch/findings"
}

changed_python > "$scratch/changed"
# ty accepts only a ty.toml here, so make one from the [tool.ty] tables.
awk '/^\[/ { is_ty = sub(/^\[tool\.ty\./, "[") } is_ty' "$standard" > "$scratch/ty.toml"

# Deleted files and changed settings count too, because they can break other files.
changes --name-only "$before" "$after" |
    while IFS= read -r file; do root_of "$file"; done | sort -u > "$scratch/roots"
while IFS= read -r root <&3; do
    check_root
done 3< "$scratch/roots"
