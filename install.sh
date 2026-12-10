#!/usr/bin/env sh
set -eu

REPO="${KAZO_RELEASE_REPO:-OpenComets/kazocode}"
VERSION="${KAZO_VERSION:-0.1.0-beta.1}"
INSTALL_DIR="${KAZO_INSTALL_DIR:-$HOME/.local/bin}"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"

case "$OS" in
  linux) OS_NAME="linux" ;;
  darwin) OS_NAME="darwin" ;;
  *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac

case "$ARCH" in
  x86_64|amd64) ARCH_NAME="x64" ;;
  arm64|aarch64) ARCH_NAME="arm64" ;;
  *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

ARCHIVE="kazo-${VERSION}-${OS_NAME}-${ARCH_NAME}.tar.gz"
URL="https://github.com/${REPO}/releases/download/v${VERSION}/${ARCHIVE}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading KazoCode CLI ${VERSION} (${OS_NAME}-${ARCH_NAME})..."
curl -fsSL "$URL" -o "$TMP/$ARCHIVE"
tar -xzf "$TMP/$ARCHIVE" -C "$TMP"

mkdir -p "$INSTALL_DIR"
mv "$TMP/kazo" "$INSTALL_DIR/kazo"
chmod +x "$INSTALL_DIR/kazo"

echo "Installed kazo to $INSTALL_DIR/kazo"
case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *) echo "Add $INSTALL_DIR to your PATH to run 'kazo' anywhere." ;;
esac
