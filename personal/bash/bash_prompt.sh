# ---------------------------------------
# Filename: bash_prompt.sh
# Author: Martin Balcewicz
# Date: December 2026
# Description: Bash prompt mimicking the Powerlevel10k "pure" style
#              used on macOS/zsh. Same color palette (see personal/colorcode.md):
#              purple user, dark-blue host, orange dir (basename only),
#              green conda env + git branch, red ❯ on error.
#              Compatible with bash 3.2 (macOS) through bash 5.x (Linux HPC).
# Usage: source this file from ~/.bashrc
# ---------------------------------------

# Guard: only run in interactive shells
case $- in
    *i*) ;;
    *) return 0 2>/dev/null || exit 0 ;;
esac

# --- Color palette (256-color codes, matching p10k.zsh) ---
# Built with literal ESC bytes (\033) so they work in bash 3.2 printf too.
# \[ \] wrappers are added only in static PS1 parts below.
_MY_ESC="$(printf '\033')"
_MY_C_PURPLE="${_MY_ESC}[38;5;140m"    # ~#BD8BBE - user
_MY_C_DARK_BLUE="${_MY_ESC}[38;5;75m"  # ~#649CD3 - host
_MY_C_ORANGE="${_MY_ESC}[38;5;215m"    # ~#F4A261 - directory
_MY_C_GREEN="${_MY_ESC}[38;5;107m"     # ~#74975A - conda env / git branch
_MY_C_RED="${_MY_ESC}[38;5;180m"       # ~#C7947B - error prompt char
_MY_C_RESET="${_MY_ESC}[0m"

# --- Track last exit status for the prompt char color ---
_MY_PROMPT_LAST_EXIT=0
_my_prompt_track_exit() {
    _MY_PROMPT_LAST_EXIT=$?
}
trap '_my_prompt_track_exit' DEBUG

# --- Git branch (pure-style: branch name only) ---
_my_prompt_git_branch() {
    local branch=""
    branch=$(git branch --show-current 2>/dev/null)
    if [ -z "$branch" ]; then
        branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
    fi
    case "$branch" in
        ""|HEAD) return 0 ;;
        *) printf ' %s%s%s' "$_MY_C_GREEN" "$branch" "$_MY_C_RESET" ;;
    esac
}

# --- Conda environment segment ---
_my_prompt_conda() {
    if [ -n "${CONDA_DEFAULT_ENV:-}" ]; then
        printf ' %s(%s)%s' "$_MY_C_GREEN" "$CONDA_DEFAULT_ENV" "$_MY_C_RESET"
    fi
}

# --- Directory: basename only (like p10k truncate_to_last) ---
_my_prompt_dir() {
    local dir="${PWD/#$HOME/~}"
    case "$dir" in
        */*) dir="${dir##*/}" ;;
    esac
    printf '%s%s%s' "$_MY_C_ORANGE" "$dir" "$_MY_C_RESET"
}

# --- Prompt char: ❯ (red when last command failed) ---
_my_prompt_char() {
    if [ "$_MY_PROMPT_LAST_EXIT" -ne 0 ]; then
        printf '%s❯%s' "$_MY_C_RED" "$_MY_C_RESET"
    else
        printf '❯%s' "$_MY_C_RESET"
    fi
}

# --- Assemble PS1 ---
# Static color codes are embedded directly (literal ESC bytes).
# \\u / \\H expand to user/hostname; \\$( ... ) runs at each prompt.
PS1="\n${_MY_C_PURPLE}\\u${_MY_C_RESET}${_MY_C_DARK_BLUE}@\\H${_MY_C_RESET} \\$( _my_prompt_dir )\\$( _my_prompt_conda )\\$( _my_prompt_git_branch )\n\\$( _my_prompt_char ) "