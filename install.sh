#!/usr/bin/env bash
set -e

echo "======================================================================"
echo "  sTLD Anycast — Sovereign Web Resolver Installer (Linux/macOS)"
echo "======================================================================"

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

if [ "$ARCH" = "x86_64" ]; then
    ARCH="amd64"
elif [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
    ARCH="arm64"
fi

INSTALL_DIR="$HOME/.stld-anycast"
mkdir -p "$INSTALL_DIR"

TAR_NAME="sTLD-Anycast-v1.0.1-${OS}-${ARCH}.tar.gz"
DOWNLOAD_URL="https://github.com/pphlx/sTLD-Anycast/releases/latest/download/${TAR_NAME}"

echo "[*] Downloading sTLD Anycast for ${OS}/${ARCH}..."
curl -fsSL "$DOWNLOAD_URL" -o "$INSTALL_DIR/$TAR_NAME"
tar -xzf "$INSTALL_DIR/$TAR_NAME" -C "$INSTALL_DIR"

echo "[*] Installing service and Root CA..."
cd "$INSTALL_DIR"
BIN_NAME="stld-anycast-${OS}-${ARCH}"
if [ -f "$BIN_NAME" ]; then
    cp -f "$BIN_NAME" stld-anycast
fi
chmod +x stld-anycast
./stld-anycast install

echo ""
echo "======================================================================"
echo "  ✓ sTLD Anycast installed and running as a background service!"
echo "  ✓ Auto-start on boot: ENABLED"
echo "======================================================================"

