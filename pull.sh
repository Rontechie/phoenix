#!/usr/bin/env bash
# Phoenix bootstrap: curl -fsSL https://raw.githubusercontent.com/Rontechie/phoenix/main/pull.sh | bash
set -euo pipefail

RAW_URL="https://raw.githubusercontent.com/Rontechie/phoenix/main/pull.py"
tmp_dir="" spin_pid=""

O=$'\033[38;5;208m' G=$'\033[32m' R=$'\033[31m' D=$'\033[2m' N=$'\033[0m'

# Same centred 60-column layout as pull.py.
cols=$( { stty size </dev/tty | cut -d' ' -f2; } 2>/dev/null || true)
pad=$(( (${cols:-80} - 60) / 2 ))
(( pad >= 2 )) || pad=2
printf -v PAD '%*s' "$pad" ''

ok()   { printf '\r\033[K%s%s✔%s %s\n' "$PAD" "$G" "$N" "$1"; }
fail() { printf '\r\033[K%s%s✖%s %s\n' "$PAD" "$R" "$N" "$1" >&2; }
die()  { fail "$1"; exit 1; }

cleanup() {
    [[ -z "$spin_pid" ]] || kill "$spin_pid" 2>/dev/null || true
    [[ -z "$tmp_dir" ]] || rm -rf -- "$tmp_dir"
    printf '\033[?25h'    # show the cursor again
}

# spin "Label" command...  runs a command behind an animated spinner
spin() {
    local label=$1 i=0 status=0 frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
    shift
    [[ ${TERM:-} != linux ]] || frames=('|' '/' '-' '\')
    "$@" 2>"$tmp_dir/error.log" &
    spin_pid=$!
    printf '\033[?25l'
    while kill -0 "$spin_pid" 2>/dev/null; do
        printf '\r%s%s%s%s %s' "$PAD" "$O" "${frames[i++ % ${#frames[@]}]}" "$N" "$label"
        sleep 0.08
    done
    wait "$spin_pid" || status=$?
    spin_pid=""
    if (( status == 0 )); then
        ok "$label"
    else
        fail "$label"
        cat "$tmp_dir/error.log" >&2
    fi
    return "$status"
}

main() {
    trap cleanup EXIT
    trap 'exit 130' INT TERM

    # Start on a clean screen with the banner in the middle.
    [[ ! -t 1 ]] || printf '\033[2J\033[H'
    printf '\n\n%*s%s▲ PHOENIX%s %sinstaller%s\n\n' "$((pad + 21))" '' "$O" "$N" "$D" "$N"

    [[ $EUID -ne 0 ]] || die "Run this as your normal user, not as root."
    command -v curl >/dev/null || die "curl is required."
    command -v python3 >/dev/null || die "Python 3 is required (sudo pacman -S python)."
    # With 'curl | bash', stdin is the script itself, so talk to the terminal.
    { : </dev/tty; } 2>/dev/null || die "An interactive terminal is required."
    ok "System tools found"

    tmp_dir=$(mktemp -d)
    spin "Downloading installer" curl -fsSL "$RAW_URL" -o "$tmp_dir/pull.py" || exit 1

    # The installer's exit status becomes this script's exit status.
    python3 "$tmp_dir/pull.py" "$@" </dev/tty
}

# Wrapped in main so a partially downloaded script never runs.
main "$@"
