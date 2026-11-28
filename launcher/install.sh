#!/usr/bin/env bash
# install.sh — build the launcher, then put it in ~/.local/bin and the app menu.
set -euo pipefail
cd "$(dirname "$0")"
./build.sh
data="${XDG_DATA_HOME:-$HOME/.local/share}"
bin="$HOME/.local/bin/machin-launcher"
icon="$data/icons/hicolor/scalable/apps/machin-365-launcher.svg"
install -Dm755 ../build/machin-launcher "$bin"
install -Dm644 ../icons/launcher.svg "$icon"
mkdir -p "$data/applications"
# not named machin-365-*.desktop: that pattern belongs to the suite's own
# entries, which `machin-365 prune` manages
cat > "$data/applications/machin-launcher.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Machin 365
Comment=Install and open your Machin 365 apps
Exec="$bin"
Icon=$icon
StartupWMClass=machin-launcher
Categories=Office;
Terminal=false
EOF
echo "installed $bin and its menu entry"
