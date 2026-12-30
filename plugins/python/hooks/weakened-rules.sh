#!/bin/sh
# Print the ways the unpushed changes make checks weaker: new suppressions, skipped or removed tests,
# and changed settings. Each is printed once per session, because some are justified.
# before-finish.sh runs it.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"
has_commits || exit 0
base=$(pushed_commit)

python_changes() {
    git -c core.quotePath=false diff -U0 --no-color --no-ext-diff --relative "$base" -- '*.py' '*.pyi'
    untracked_python | while IFS= read -r file; do
        printf '%s\n' "--- /dev/null" "+++ b/$file"
        sed 's/^/+/' "$file"
    done
}

# A suppression or test that only moved is in both the removed and the added lines.
weaker_python() {
    python_changes | awk '
        /^--- / { old = substr($0, 7); next }
        /^\+\+\+ / { file = ($0 == "+++ /dev/null") ? old : substr($0, 7); next }
        match($0, /# *(noqa|ruff: *(noqa|ignore|disable)|type: *ignore|ty: *ignore|nosec|pragma: *no cover).*|pytest\.(mark\.)?(skip|xfail).*|unittest\.(skip|expectedFailure).*/) {
            text = substr($0, RSTART, RLENGTH)
            if (/^\+/) added[++count] = file "\t" text
            else if (/^-/) removed[text]++
        }
        match($0, /def test_[A-Za-z0-9_]*/) {
            name = substr($0, RSTART + 4, RLENGTH - 4)
            if (/^\+/) kept[name] = 1
            else if (/^-/) gone[name] = file
        }
        END {
            for (i = 1; i <= count; i++) {
                split(added[i], part, "\t")
                if (removed[part[2]]-- > 0) continue
                print part[1] ": weaker check: " part[2]
            }
            for (name in gone) if (!(name in kept)) print gone[name] ": removed or renamed test: " name
        }
    '
}

weaker_settings() {
    git diff --name-only --relative --diff-filter=MD "$base" -- \
        ruff.toml .ruff.toml ty.toml pytest.toml '**/ruff.toml' '**/.ruff.toml' '**/ty.toml' '**/pytest.toml' |
        sed 's/$/: changed the settings of a check/'
    git diff -U0 --no-color --no-ext-diff --relative "$base" -- pyproject.toml |
        grep -E '^[+-] *("[A-Z]+[0-9]+"|(extend-)?(select|ignore|exclude)|per-file-ignores|max-[a-z-]+|error-on-warning|filterwarnings|fail_under|\[tool\.(ruff|ty|pytest))' |
        sed 's/^/pyproject.toml: changed the settings of a check: /'
}

touch "$state.weakened"
findings=$({ weaker_python; weaker_settings; } | new_findings "$state.weakened")
[ -n "$findings" ] || exit 0
printf '%s\n' "$findings" >> "$state.weakened"
printf '%s\n' "$findings" "(Undo each weaker check above, unless the user asked for it or it's truly needed. Then explain it in your reply.)"
