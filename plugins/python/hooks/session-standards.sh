#!/bin/sh
# When a session starts, resumes or is compacted: load the core standards, if the project uses Python.
# turn-start.sh loads them later if Python comes up in another project.

command -v uvx >/dev/null ||
    echo "The python plugin needs uv, which isn't installed. Tell the user that its checks are off or incomplete."

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

if [ -f "$state.loaded" ] || has_python; then
    load_standards
fi
