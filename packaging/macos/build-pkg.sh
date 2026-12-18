#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:?Usage: build-pkg.sh <version> <output-dir>}"
OUT_DIR="${2:?Usage: build-pkg.sh <version> <output-dir>}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

PKG_ROOT="${WORK_DIR}/root"
COMP_DIR="${WORK_DIR}/components"
RES_DIR="${WORK_DIR}/resources"
SCRIPTS_DIR="${WORK_DIR}/scripts"
ICONSET_DIR="${WORK_DIR}/AppIcon.iconset"

mkdir -p \
  "${PKG_ROOT}/Library/Application Support/sTLD Anycast" \
  "${PKG_ROOT}/Applications/sTLD Anycast.app/Contents/MacOS" \
  "${PKG_ROOT}/Applications/sTLD Anycast.app/Contents/Resources" \
  "${COMP_DIR}" "${RES_DIR}" "${SCRIPTS_DIR}" "${ICONSET_DIR}" "${OUT_DIR}"

echo "[*] Extracting Darwin arm64 + amd64 daemon binaries for Universal Binary..."
tar -xzf "${REPO_ROOT}/dist/sTLD-Anycast-v${VERSION}-darwin-arm64.tar.gz" -C "${WORK_DIR}" stld-anycast-darwin-arm64
tar -xzf "${REPO_ROOT}/dist/sTLD-Anycast-v${VERSION}-darwin-amd64.tar.gz" -C "${WORK_DIR}" stld-anycast-darwin-amd64

lipo -create \
  "${WORK_DIR}/stld-anycast-darwin-arm64" \
  "${WORK_DIR}/stld-anycast-darwin-amd64" \
  -output "${PKG_ROOT}/Library/Application Support/sTLD Anycast/stld-anycast"
chmod 755 "${PKG_ROOT}/Library/Application Support/sTLD Anycast/stld-anycast"

echo "[*] Compiling Universal macOS Menu Bar companion app..."
swiftc -O -swift-version 5 -target arm64-apple-macos11.0 -framework Cocoa \
  "${SCRIPT_DIR}/MenuBarApp.swift" -o "${WORK_DIR}/MenuBarApp-arm64"
swiftc -O -swift-version 5 -target x86_64-apple-macos11.0 -framework Cocoa \
  "${SCRIPT_DIR}/MenuBarApp.swift" -o "${WORK_DIR}/MenuBarApp-amd64"
lipo -create \
  "${WORK_DIR}/MenuBarApp-arm64" \
  "${WORK_DIR}/MenuBarApp-amd64" \
  -output "${PKG_ROOT}/Applications/sTLD Anycast.app/Contents/MacOS/sTLD Anycast"
chmod 755 "${PKG_ROOT}/Applications/sTLD Anycast.app/Contents/MacOS/sTLD Anycast"

echo "[*] Building AppIcon.icns..."
ICON_SRC="${REPO_ROOT}/assets/icon512.png"
sips -z 16 16     "$ICON_SRC" --out "${ICONSET_DIR}/icon_16x16.png"      >/dev/null
sips -z 32 32     "$ICON_SRC" --out "${ICONSET_DIR}/icon_16x16@2x.png"   >/dev/null
sips -z 32 32     "$ICON_SRC" --out "${ICONSET_DIR}/icon_32x32.png"      >/dev/null
sips -z 64 64     "$ICON_SRC" --out "${ICONSET_DIR}/icon_32x32@2x.png"   >/dev/null
sips -z 128 128   "$ICON_SRC" --out "${ICONSET_DIR}/icon_128x128.png"    >/dev/null
sips -z 256 256   "$ICON_SRC" --out "${ICONSET_DIR}/icon_128x128@2x.png" >/dev/null
sips -z 256 256   "$ICON_SRC" --out "${ICONSET_DIR}/icon_256x256.png"    >/dev/null
sips -z 512 512   "$ICON_SRC" --out "${ICONSET_DIR}/icon_256x256@2x.png" >/dev/null
sips -z 512 512   "$ICON_SRC" --out "${ICONSET_DIR}/icon_512x512.png"    >/dev/null
cp "$ICON_SRC"                      "${ICONSET_DIR}/icon_512x512@2x.png"
iconutil -c icns "${ICONSET_DIR}" -o "${PKG_ROOT}/Applications/sTLD Anycast.app/Contents/Resources/AppIcon.icns"

sed "s/__VERSION__/${VERSION}/g" "${SCRIPT_DIR}/Info.plist" > "${PKG_ROOT}/Applications/sTLD Anycast.app/Contents/Info.plist"

cp -R "${SCRIPT_DIR}/resources/." "${RES_DIR}/"
cp "${REPO_ROOT}/LICENSE" "${RES_DIR}/LICENSE"
cp "${SCRIPT_DIR}/scripts/postinstall" "${SCRIPTS_DIR}/postinstall"
chmod 755 "${SCRIPTS_DIR}/postinstall"

sed "s/__VERSION__/${VERSION}/g" "${SCRIPT_DIR}/Distribution.xml" > "${WORK_DIR}/Distribution.xml"

echo "[*] Packaging sTLD-Anycast-Setup.pkg..."
pkgbuild \
  --root "${PKG_ROOT}" \
  --scripts "${SCRIPTS_DIR}" \
  --identifier "org.pphlx.stld-anycast.pkg" \
  --version "${VERSION}" \
  --install-location "/" \
  "${COMP_DIR}/sTLD-Anycast-Component.pkg"

productbuild \
  --distribution "${WORK_DIR}/Distribution.xml" \
  --resources "${RES_DIR}" \
  --package-path "${COMP_DIR}" \
  "${OUT_DIR}/sTLD-Anycast-Setup.pkg"

echo "[+] Built ${OUT_DIR}/sTLD-Anycast-Setup.pkg ($(ls -lh "${OUT_DIR}/sTLD-Anycast-Setup.pkg" | awk '{print $5}'))"
