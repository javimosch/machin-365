#!/bin/sh
# install.sh — one-line installer for machin-365.
#
#   curl -fsSL https://raw.githubusercontent.com/javimosch/machin-365/HEAD/install.sh | sh
#
# Downloads the latest GitHub release binary for this platform into
# ~/.local/bin/machin-365 (override with MACHIN_365_BIN_DIR).
set -eu

REPO="javimosch/machin-365"
VERSION="${MACHIN_365_VERSION:-latest}"

os=$(uname -s | tr '[:upper:]' '[:lower:]')
arch=$(uname -m)
case "$arch" in
  x86_64|amd64) arch="amd64" ;;
  arm64|aarch64) arch="arm64" ;;
esac
platform="$os-$arch"

case "$platform" in
  linux-amd64|linux-arm64) ;;
  darwin-amd64|darwin-arm64)
    echo "install.sh: no darwin release assets published yet ('$platform')" >&2
    exit 1
    ;;
  *) echo "install.sh: unsupported platform '$platform'" >&2; exit 1 ;;
esac

if [ "$VERSION" = "latest" ]; then
  url="https://github.com/$REPO/releases/latest/download/machin-365-$platform"
else
  url="https://github.com/$REPO/releases/download/$VERSION/machin-365-$platform"
fi

dir="${MACHIN_365_BIN_DIR:-$HOME/.local/bin}"
mkdir -p "$dir"
tmp="$dir/.machin-365.download"

curl -fsSL "$url" -o "$tmp"
chmod +x "$tmp"
mv -f "$tmp" "$dir/machin-365"
echo "installed machin-365 -> $dir/machin-365"

# the launcher: the window onto the suite. same release, same platform
# naming; skipping it is a choice (MACHIN_365_NO_LAUNCHER=1) because a
# headless server install has no use for it
if [ "${MACHIN_365_NO_LAUNCHER:-}" != "1" ]; then
  if [ "$VERSION" = "latest" ]; then
    lurl="https://github.com/$REPO/releases/latest/download/machin-launcher-$platform"
  else
    lurl="https://github.com/$REPO/releases/download/$VERSION/machin-launcher-$platform"
  fi
  ltmp="$dir/.machin-launcher.download"
  if curl -fsSL "$lurl" -o "$ltmp" 2>/dev/null; then
    chmod +x "$ltmp"
    mv -f "$ltmp" "$dir/machin-launcher"
    echo "installed machin-launcher -> $dir/machin-launcher"

    # menu entry + icon, so the window is one click away. the icon ships
    # in the repository, not the release — fetched at the same ref.
    data="${XDG_DATA_HOME:-$HOME/.local/share}"
    icondir="$data/icons/hicolor/scalable/apps"
    mkdir -p "$icondir" "$data/applications"
    if [ "$VERSION" = "latest" ]; then ref="HEAD"; else ref="$VERSION"; fi
    curl -fsSL "https://raw.githubusercontent.com/$REPO/$ref/icons/launcher.svg" \
      -o "$icondir/machin-365-launcher.svg" 2>/dev/null || true
    cat > "$data/applications/machin-launcher.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Machin 365
Comment=Install and open your Machin 365 apps
Exec=$dir/machin-launcher
Icon=machin-365-launcher
StartupWMClass=machin-launcher
Categories=Office;
Terminal=false
EOF
    # a stale icon cache shadows new files until the theme root is touched
    touch "$data/icons/hicolor" 2>/dev/null || true
    echo "menu entry: Machin 365"
  else
    rm -f "$ltmp"
    echo "install.sh: no launcher asset for $platform in this release — CLI only" >&2
  fi
fi
echo "next: machin-365 init && machin-365 catalog — or open Machin 365 from your menu"
