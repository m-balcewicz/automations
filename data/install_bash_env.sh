#!/bin/bash
# ---------------------------------------
# Script: install_bash_env.sh
# Author: Martin Balcewicz
# Date: December 2026
# Description: Installs the bash environment on Linux HPC clusters
#              (e.g. JUSUF at JSC). Sources shared aliases and a
#              p10k-style prompt from ~/.bashrc. Idempotent.
# ---------------------------------------

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BASHRC="$HOME/.bashrc"
MARKER="# >>> automations bash env >>>"
MARKER_END="# <<< automations bash env <<<"

# Simple logging
log()  { echo "$(date '+%Y-%m-%d %H:%M:%S') - $1"; }
ok()   { log "✓ $1"; }
warn() { log "⚠ $1"; }
err()  { log "✗ $1" >&2; }

# --- Check bash version ---
check_bash() {
    local ver="${BASH_VERSION}"
    local major="${ver%%.*}"
    if [ -z "$major" ] || [ "$major" -lt 3 ]; then
        err "bash 3.2+ required (found: ${ver:-unknown})"
        return 1
    fi
    ok "bash $ver detected"
    return 0
}

# --- Check required files exist ---
check_files() {
    local missing=0
    for f in "$REPO_DIR/personal/bash/bashrc" \
             "$REPO_DIR/personal/bash/bash_prompt.sh" \
             "$REPO_DIR/personal/aliases/system.zsh" \
             "$REPO_DIR/personal/aliases/navigation.zsh" \
             "$REPO_DIR/personal/aliases/dev.zsh" \
             "$REPO_DIR/personal/aliases/remote.zsh" \
             "$REPO_DIR/personal/aliases/python.zsh"; do
        if [ ! -f "$f" ]; then
            err "Missing: $f"
            missing=1
        fi
    done
    [ "$missing" -eq 0 ] && ok "All required files present"
    return "$missing"
}

# --- Backup existing .bashrc ---
backup_bashrc() {
    if [ -f "$BASHRC" ]; then
        local backup="$HOME/.bashrc.bak.$(date +%Y%m%d_%H%M%S)"
        cp "$BASHRC" "$backup"
        ok "Backed up ~/.bashrc to $backup"
    else
        touch "$BASHRC"
        ok "Created empty ~/.bashrc"
    fi
}

# --- Install: append source line to .bashrc (idempotent) ---
install_source_line() {
    # Remove any previous automations block (between markers, inclusive)
    if grep -qF "$MARKER" "$BASHRC" 2>/dev/null; then
        warn "Previous automations block found - replacing"
        local tmp
        tmp="$(mktemp)"
        awk -v start="$MARKER" -v end="$MARKER_END" '
            index($0, start) { skip=1; next }
            index($0, end)   { skip=0; next }
            !skip { print }
        ' "$BASHRC" > "$tmp" && mv "$tmp" "$BASHRC"
        ok "Removed previous block"
    fi

    # Append new block
    {
        echo ""
        echo "$MARKER"
        echo "export AUTOMATIONS_DIR=\"$REPO_DIR\""
        echo "source \"\$AUTOMATIONS_DIR/personal/bash/bashrc\""
        echo "$MARKER_END"
    } >> "$BASHRC"
    ok "Added source line to ~/.bashrc"
}

# --- Verify installation ---
verify() {
    if grep -qF "$MARKER" "$BASHRC" 2>/dev/null; then
        ok "Installation verified in ~/.bashrc"
    else
        err "Verification failed - source line not found in ~/.bashrc"
        return 1
    fi
}

# --- Main ---
main() {
    echo "========================================"
    echo "Bash Environment Installation (HPC)"
    echo "========================================"
    echo ""

    check_bash || exit 1
    check_files || exit 1
    backup_bashrc
    install_source_line
    verify

    echo ""
    ok "Bash environment installed!"
    echo ""
    echo "Next steps:"
    echo "  1. Restart your shell or run: source ~/.bashrc"
    echo "  2. On JUSUF: activate your project with 'jutil env activate -p <project>'"
    echo "  3. Install miniconda in \$HOME for Python (no root needed)"
    echo ""
}

main "$@"