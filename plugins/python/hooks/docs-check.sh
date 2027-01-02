#!/bin/sh
# Print a request to check the documentation, if a page names the code that Claude changed, or if there's a
# new public name. Names that are gone from the code but still documented are always reported. Otherwise it
# stays silent when Claude already edited the documentation. before-finish.sh runs it once per user message.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

# Print the documentation files. Changelogs are left out, because they may name what's gone.
documentation() {
    snapshots ls-files --others --exclude-per-directory=.gitignore --exclude='.*/' --exclude=node_modules/ \
        -- '*.md' '*.rst' | grep -viE '(^|/)(changelog|changes|history|news|releases?|licen[cs]e)\.(md|rst)$'
}

# Print the lines of code that changed, and each place's surrounding function. Tests, comments and the
# documentation's own scripts don't count.
changed_code() {
    changes --unified=0 "$before" "$after" -- '*.py' '*.pyi' | awk '
        /^diff --git / { in_header = 1; next }
        in_header && /^--- / { old = $0; next }
        in_header && /^\+\+\+ / {
            file = ($0 ~ /\/dev\/null/) ? old : $0
            skip = file ~ /\/(tests?|docs?)\/|\/(test_[^\/]*|[^\/]*_test|conftest)\.pyi?$/
            next
        }
        /^@@ / { in_header = 0; if (!skip) { sub(/^@@[^@]*@@/, "@"); print } next }
        !in_header && !skip && !/^[-+][ \t]*(#|$)/
    '
}

# Print the public names that the given lines define: functions, classes, parameters and fields.
# The parameters of a private function are private too.
names() {
    awk '
        { is_def = match($0, /^.[ \t]*(async +)?(def|class) +[A-Za-z0-9_]+/) }
        is_def { name = substr($0, 1, RLENGTH); sub(/.* /, "", name); print name; $0 = substr($0, RLENGTH + 1) }
        is_def && name ~ /^_[^_]/ { next }
        /^@/ { next } # the surrounding function did not change its parameters
        is_def || /^.[ \t]*[A-Za-z0-9_]+ *: *[A-Za-z"]/ {
            while (match($0, /[A-Za-z0-9_]+ *: *[A-Za-z"]/)) {
                name = substr($0, RSTART, RLENGTH); sub(/ *:.*/, "", name); print name
                if (!is_def) break
                $0 = substr($0, RSTART + RLENGTH)
            }
        }
    ' | grep -vE '^(_.*|[0-9].*|.{1,2}|else|try|finally|except|self)$' | sort -u
}

# Print where the documentation uses the names in a file as code: "file:line: name".
# Ordinary words in a sentence don't count, because "add" is also just a word.
mentions_of() {
    while IFS= read -r file; do
        awk -v file="$file" '
            NR == FNR { wanted[$0] = 1; next }
            /^[ \t]*(```|~~~)/ { in_code = !in_code; next }
            {
                line = $0
                if (!in_code && !(file ~ /\.rst$/ && /^[ \t]/)) {
                    gsub(/``/, "`", line)
                    count = split(line, part, "`")
                    line = ""
                    for (i = 2; i <= count; i += 2) line = line " " part[i]
                }
                count = split(line, word, /[^A-Za-z0-9_]+/)
                for (i = 1; i <= count; i++) if (word[i] in wanted) print file ":" FNR ": " word[i]
            }
        ' "$1" "$file"
    done < "$scratch/documentation" | sort -u
}

documentation > "$scratch/documentation"
[ -s "$scratch/documentation" ] || exit 0
changed_code > "$scratch/code"
grep -q '^[-+]' "$scratch/code" || exit 0

grep '^-' "$scratch/code" | names | while IFS= read -r name; do
    snapshots grep --quiet --word-regexp --fixed-strings -e "$name" "$after" -- '*.py' '*.pyi' || echo "$name"
done > "$scratch/gone"
[ -s "$scratch/gone" ] && mentions_of "$scratch/gone" > "$scratch/stale"
if [ -s "$scratch/stale" ]; then
    echo "The documentation still mentions names that are gone from the code:"
    head -n 20 "$scratch/stale"
fi

while IFS= read -r file; do
    [ "$file" -nt "$snapshot.before" ] && edited=yes
done < "$scratch/documentation"
if [ ! -s "$scratch/stale" ]; then
    [ -z "$edited" ] || exit 0
    new=$(grep '^+' "$scratch/code" | names | while IFS= read -r name; do
        snapshots grep --quiet --word-regexp --fixed-strings -e "$name" "$before" -- '*.py' '*.pyi' || echo "$name"
    done)
fi
names < "$scratch/code" > "$scratch/names"
mentions_of "$scratch/names" > "$scratch/mentions"
[ -s "$scratch/stale" ] || [ -s "$scratch/mentions" ] || [ -n "$new" ] || exit 0

if [ -z "$edited" ]; then
    echo "The code changed, and the documentation didn't. Check whether it should."
    # A name that few pages mention says more about a page than a common one.
    pages=$(sed -E 's/^(.*):[0-9]+: /\1	/' "$scratch/mentions" | sort -u | awk -F '\t' '
        { page[NR] = $1; name[NR] = $2; pages_with[$2]++ }
        END {
            for (i = 1; i <= NR; i++) score[page[i]] += 1 / pages_with[name[i]]
            for (file in score) printf "%.4f\t- %s\n", score[file], file
        }' | sort -rn | head -n 8 | cut -f 2)
    [ -n "$pages" ] && printf '%s\n' "These pages name what changed. Others may describe it in words, so search for those too:" "$pages"
fi
grep -qxF python:documentation "$state.skills" 2>/dev/null ||
    echo "Load python:documentation with the Skill tool first."
cat <<'END'
If the work is finished, decide what to add, edit or remove so that readers aren't misled, and do it.
Most changes need nothing. Then say so in one line, and don't edit only to show that you looked.
If the work isn't finished, or the user wanted the documentation left alone, leave it.
END
