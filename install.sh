#!/usr/bin/env bash
# Install or remove the `pkg` executable.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/pkg"
DEST_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
DEST="$DEST_DIR/pkg"

usage() {
    cat <<EOF
Usage: ./install.sh [options]

Installs the pkg executable to:
  ${DEST_DIR}/pkg

Options:
  --prefix DIR      install into DIR instead of ~/.local/bin
  -u, --uninstall   remove the installed executable
  -h, --help        show this help

Examples:
  ./install.sh                          # user install (~/.local/bin)
  sudo ./install.sh --prefix /usr/local/bin   # system-wide install
EOF
}

warn() {
    printf '\033[33mwarning:\033[0m %s\n' "$*" >&2
}

UNINSTALL=0
while (($#)); do
    case "$1" in
        --prefix)
            if [[ $# -lt 2 || -z $2 ]]; then
                echo "error: --prefix needs a directory" >&2
                exit 2
            fi
            DEST_DIR="$2"
            DEST="$DEST_DIR/pkg"
            shift 2
            ;;
        -u|--uninstall) UNINSTALL=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *)
            echo "error: unknown option '$1'" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if ((UNINSTALL)); then
    if [[ -f $DEST ]]; then
        rm -f "$DEST"
        echo "Removed $DEST"
    else
        echo "Nothing to remove at $DEST"
    fi
    exit 0
fi

if [[ ! -f $SOURCE ]]; then
    echo "error: pkg not found next to install.sh" >&2
    echo "Run this script from a clone of the repository." >&2
    exit 1
fi

if ! mkdir -p "$DEST_DIR" 2>/dev/null; then
    echo "error: cannot create $DEST_DIR" >&2
    echo "Try: sudo ./install.sh --prefix /usr/local/bin" >&2
    exit 1
fi

if ! install -m 755 "$SOURCE" "$DEST" 2>/dev/null; then
    echo "error: cannot write to $DEST" >&2
    echo "Try: sudo ./install.sh --prefix /usr/local/bin" >&2
    exit 1
fi

echo "Installed pkg -> $DEST"

case ":$PATH:" in
    *":$DEST_DIR:"*) ;;
    *)
        warn "$DEST_DIR is not on your PATH yet. Add it with one of:"
        printf '  fish:  fish_add_path %s\n' "$DEST_DIR" >&2
        # shellcheck disable=SC2016 # the $PATH must stay literal for the user's shell
        printf '  bash:  echo '\''export PATH="%s:$PATH"'\'' >> ~/.bashrc\n' "$DEST_DIR" >&2
        # shellcheck disable=SC2016 # the $PATH must stay literal for the user's shell
        printf '  zsh:   echo '\''export PATH="%s:$PATH"'\'' >> ~/.zshrc\n' "$DEST_DIR" >&2
        ;;
esac

if ! command -v fzf >/dev/null 2>&1; then
    warn "fzf is missing. Install it with: sudo pacman -S fzf"
fi

if ! command -v yay >/dev/null 2>&1; then
    warn "yay is missing. Install it from the AUR, then run: pkg --help"
fi

echo "Run 'pkg --help' to get started."
