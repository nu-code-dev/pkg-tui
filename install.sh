#!/usr/bin/env bash
# Install pkg (fish function) into the user's fish functions directory.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/pkg.fish"
DEST_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fish/functions"
DEST="$DEST_DIR/pkg.fish"

usage() {
    cat <<EOF
Usage: ./install.sh [--uninstall]

Installs the fish function \`pkg\` to:
  ${XDG_CONFIG_HOME:-$HOME/.config}/fish/functions/pkg.fish

Options:
  -u, --uninstall   remove the installed function
  -h, --help        show this help
EOF
}

warn() {
    printf '\033[33mwarning:\033[0m %s\n' "$*" >&2
}

UNINSTALL=0
for arg in "$@"; do
    case "$arg" in
        -u|--uninstall) UNINSTALL=1 ;;
        -h|--help) usage; exit 0 ;;
        *)
            echo "error: unknown option '$arg'" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if [ "$UNINSTALL" -eq 1 ]; then
    if [ -f "$DEST" ]; then
        rm -f "$DEST"
        echo "Removed $DEST"
    else
        echo "Nothing to remove at $DEST"
    fi
    exit 0
fi

if [ ! -f "$SOURCE" ]; then
    echo "error: pkg.fish not found next to install.sh" >&2
    echo "Run this script from a clone of the repository." >&2
    exit 1
fi

mkdir -p "$DEST_DIR"
install -m 644 "$SOURCE" "$DEST"
echo "Installed pkg -> $DEST"

if ! command -v fish >/dev/null 2>&1; then
    warn "fish is not installed or not on PATH; pkg will not autoload until it is."
fi

if ! command -v fzf >/dev/null 2>&1; then
    warn "fzf is missing. Install it with: sudo pacman -S fzf"
fi

if ! command -v yay >/dev/null 2>&1; then
    warn "yay is missing. Install it from the AUR, then re-run 'pkg'."
fi

echo "Open a new shell (or run 'exec fish') and type: pkg --help"
