# Shared by the other hooks, which source it. Reads the event and goes to the project's folder.

input=$(cat)

# Print a text field of the event: field session_id
# Quotes inside a JSON string are escaped, so text that looks like a field doesn't match.
field() {
    printf '%s\n' "$input" | grep -oE "\"$1\" *: *\"([^\"\\\\]|\\\\.)*\"" | head -n 1 |
        sed -e 's/^"[^"]*" *: *"//' -e 's/"$//' |
        awk '{
            while (match($0, /\\./)) { # undo the escapes, from left to right
                next_char = substr($0, RSTART + 1, 1)
                if (next_char ~ /[nrt]/) next_char = " "
                printf "%s%s", substr($0, 1, RSTART - 1), next_char
                $0 = substr($0, RSTART + 2)
            }
            print
        }'
}

# Print standard input as a JSON string, with its quotes.
json_string() {
    printf '"'
    tr -d '\000-\010\013-\037' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' |
        awk '{ gsub(/\t/, "    "); printf "%s%s", separator, $0; separator = "\\n" }'
    printf '"'
}

state=${TMPDIR:-/tmp}/python-standards-$(field session_id)
standard=$CLAUDE_PLUGIN_ROOT/skills/setup/assets/pyproject.toml # configuration for projects that have none
cd "$CLAUDE_PROJECT_DIR" || exit 0
snapshot=$state-$(pwd | cksum | cut -d " " -f 1) # one per folder, because a session can move to a worktree

# Whether the project contains Python, or has no files yet.
has_python() {
    [ -n "$(find . -maxdepth 6 -name '.?*' -prune -o -name node_modules -prune -o \
        \( -name '*.py' -o -name '*.pyi' -o -name '*.ipynb' -o -name pyproject.toml \) -print | head -n 1)" ] ||
        [ -z "$(find . -mindepth 1 -maxdepth 1 ! -name '.*' ! -name 'README*' ! -name 'LICENSE*' | head -n 1)" ]
}

# Print the core standards, and note that this session has them.
load_standards() {
    touch "$state.loaded"
    cat "$CLAUDE_PLUGIN_ROOT/core.md"
}

# Whether the project configures a tool itself: configures ruff
configures() {
    find "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" -maxdepth 4 \
        \( -name node_modules -o -name .venv -o -name .git \) -prune -o \
        \( -name "$1.toml" -o -name ".$1.toml" \) -print -o \
        -name pyproject.toml -exec grep -l "^\[tool\.$1[].]" {} + | grep -q .
}

# Print the command for a tool, preferring the project's version. Fails if it can't run.
command_for() {
    if [ -x ".venv/bin/$1" ]; then
        echo ".venv/bin/$1"
    elif uvx --quiet "$1" --version >/dev/null 2>&1; then
        echo "uvx --quiet $1"
    else
        return 1
    fi
}

# Find ruff, and set the options that make it use this standard if the project doesn't configure it.
# Call this before run_ruff or is_safe_to_format. Fails if ruff can't run.
prepare_ruff() {
    if configures ruff; then
        ruff=$(command_for ruff)
        return
    fi
    # The project's own ruff may be too old to read this standard, so use the current one.
    uvx --quiet ruff --version >/dev/null 2>&1 || return 1
    ruff="uvx --quiet ruff"
    ruff_config=$standard
    # ruff applies `requires-python` only to configuration it finds itself, so pass it on.
    ruff_target=$(sed -n 's/^requires-python *= *"[^0-9]*3\.\([0-9]*\).*/--target-version=py3\1/p' pyproject.toml 2>/dev/null)
    return 0
}

run_ruff() {
    subcommand=$1
    shift
    $ruff "$subcommand" --force-exclude ${ruff_config:+--config "$ruff_config"} $ruff_target "$@"
}

# Run git on a private repository in the temporary folder, so the project's own is never touched.
snapshots() {
    git --git-dir="$snapshot.git" --work-tree=. -c core.quotePath=false -c core.autocrlf=false "$@"
}

# Save the project's Python files and settings as they are now, and print the snapshot's id.
take_snapshot() (
    umask 077 # it holds a copy of the code
    if [ ! -d "$snapshot.git" ]; then
        git init --quiet --bare "$snapshot.git" && mkdir -p "$snapshot.git/info" || exit 1
        printf '%s\n' '*' '!*/' '!*.py' '!*.pyi' '!*.toml' '.*/' node_modules/ > "$snapshot.git/info/exclude"
        printf '%s\n' '*.py diff=python' '*.pyi diff=python' > "$snapshot.git/info/attributes" # names the function
    fi
    snapshots add --all --ignore-errors . 2>/dev/null
    snapshots write-tree
)

# Compare the snapshots from before and after Claude's work: changes [git options] [-- patterns]
changes() {
    snapshots diff --no-color --no-ext-diff --find-renames "$@"
}

# Print the Python files that changed, each as "old path<tab>new path". The paths differ if it moved.
changed_python() {
    changes --name-status --diff-filter=d "$before" "$after" -- '*.py' '*.pyi' |
        awk -F '\t' -v OFS='\t' '{ print $2, $NF }'
}

# Whether formatting a file keeps the diff small: it's new, or it was formatted before Claude's work.
# is_safe_to_format <old path> <new path>
is_safe_to_format() {
    grep -q '^\[tool\.black' pyproject.toml 2>/dev/null && return 1
    snapshots show "$before:$1" 2>/dev/null |
        run_ruff format --check --quiet --stdin-filename "$2" - >/dev/null 2>&1
    [ $? -ne 1 ]
}

# Print the findings on standard input that aren't in the given file, ignoring line numbers.
new_findings() {
    awk '
        { key = $0; sub(/:[0-9]+:[0-9]+: /, ": ", key) }
        FILENAME != "-" { known[key]++; next }
        known[key] > 0 { known[key]--; next }
        { print }
    ' "$1" -
}
