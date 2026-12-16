#!/usr/bin/env bash
# find_python.sh — Emit the path to a working Python 3 interpreter.
# Tests each candidate with a real import to skip MS Store stubs.
# Source or call: PY=$(bash tools/ai_docs/find_python.sh)

# Honor an explicit interpreter from machine config (the documented escape hatch).
# config.sh lives next to this script and is git-ignored.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f "$SCRIPT_DIR/config.sh" ] && . "$SCRIPT_DIR/config.sh" 2>/dev/null

CANDIDATES=(
    # Explicit override from config.sh (checked first when set)
    "$PYTHON_BIN"

    # Standard PATH lookups (fastest — try these first)
    "python3"
    "python"
    "py"

    # Windows: standard user installs (generic paths — no hardcoded username)
    "$LOCALAPPDATA/Programs/Python/Python315/python.exe"

    # Windows: system-wide installs
    "/c/Python315/python.exe"

    # Conda / Miniconda / Miniforge
    "$HOME/miniconda3/bin/python3"
    "$HOME/anaconda3/bin/python3"
    "$HOME/miniforge3/bin/python3"
    "$USERPROFILE/miniconda3/python.exe"
    "$USERPROFILE/anaconda3/python.exe"

    # pyenv
    "$HOME/.pyenv/shims/python3"
    "$HOME/.pyenv/shims/python"

    # Homebrew (macOS)
    "/opt/homebrew/bin/python3"
    "/usr/local/bin/python3"

    # System Python (Linux / macOS)
    "/usr/bin/python3"
)

for PY in "${CANDIDATES[@]}"; do
    [ -z "$PY" ] && continue
    # Require Python >= 3.15 and verify the interpreter actually runs
    # (skips Microsoft Store stubs and broken installs)
    if "$PY" -c "import sys; assert sys.version_info >= (3, 15)" >/dev/null 2>&1; then
        echo "$PY"
        exit 0
    fi
done

# No working Python 3.15+ found.
# Add PYTHON_BIN to tools/ai_docs/config.sh to point to your interpreter.
exit 1
