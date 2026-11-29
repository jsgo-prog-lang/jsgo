#!/bin/sh
# JSGo installer — copies the matching binary from bin/ onto your PATH.
#
# Usage:
#   ./install.sh                 # installs to ~/.local/bin/jsgo
#   PREFIX=/usr/local/bin ./install.sh
set -eu

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PREFIX="${PREFIX:-$HOME/.local/bin}"

os=$(uname -s | tr '[:upper:]' '[:lower:]')
arch=$(uname -m)

case "$os" in
    darwin) os=darwin ;;
    linux)  os=linux ;;
    *)
        echo "error: unsupported operating system '$os'." >&2
        echo "JSGo ships macOS and Linux binaries; on Windows, copy" >&2
        echo "bin/jsgo-windows-amd64.exe to a directory on your PATH." >&2
        exit 1
        ;;
esac

case "$arch" in
    x86_64 | amd64) arch=amd64 ;;
    arm64 | aarch64) arch=arm64 ;;
    *)
        echo "error: unsupported architecture '$arch'." >&2
        exit 1
        ;;
esac

src="$dir/bin/jsgo-$os-$arch"
if [ ! -f "$src" ]; then
    echo "error: $src not found — is this a complete JSGo distribution?" >&2
    exit 1
fi

mkdir -p "$PREFIX"
cp "$src" "$PREFIX/jsgo"
chmod +x "$PREFIX/jsgo"

echo "installed JSGo to $PREFIX/jsgo"
"$PREFIX/jsgo" version

case ":$PATH:" in
    *":$PREFIX:"*) ;;
    *)
        echo ""
        echo "note: $PREFIX is not on your PATH yet. Add this line to"
        echo "your shell profile (~/.zshrc or ~/.bashrc):"
        echo ""
        echo "  export PATH=\"\$PATH:$PREFIX\""
        ;;
esac
