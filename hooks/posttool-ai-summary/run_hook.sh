#!/usr/bin/env bash
# run_hook.sh — PostToolUse AI_SUMMARY Generator
# Wrapper universel pour Claude Code / Codex PostToolUse hook.
# Lit stdin une fois, trouve un Python, délègue à update_on_edit.py.

INPUT=$(cat)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STACK_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Chemin vers le script Python de AI Native Dev Stack
UPDATE_SCRIPT="$STACK_ROOT/tools/ai_docs/update_on_edit.py"
PYTHON_BIN=""

# Trouver un Python 3.15+ disponible
for py in python3 python python3.15; do
    if command -v "$py" &>/dev/null &&
       "$py" -c "import sys; sys.exit(0 if sys.version_info >= (3, 15) else 1)" >/dev/null 2>&1; then
        PYTHON_BIN=$py
        break
    fi
done

if [ -n "$PYTHON_BIN" ] && [ -f "$UPDATE_SCRIPT" ]; then
    echo "$INPUT" | PYTHONIOENCODING=utf-8 "$PYTHON_BIN" "$UPDATE_SCRIPT" 2>&1
else
    # Silent skip — ne pas bloquer l'agent
    :
fi

exit 0
