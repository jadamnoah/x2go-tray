#!/bin/sh
# Install x2go-tray into the current user's home directory (no root needed).
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
bin_dir="${HOME}/.local/bin"
data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/x2go-tray/icons"
auto_dir="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"

mkdir -p "$bin_dir" "$data_dir" "$auto_dir"
install -m 755 "$here/x2go-tray" "$bin_dir/x2go-tray"
install -m 644 "$here"/icons/x2go-tray-*.svg "$here"/icons/x2go-tray-*.png "$data_dir/"

cat > "$auto_dir/x2go-tray.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=X2Go Session Tray
Comment=Show X2Go sessions on this server and their resource usage
Exec=$bin_dir/x2go-tray
Icon=$data_dir/x2go-tray-idle.svg
Terminal=false
Categories=Utility;System;Monitor;
StartupNotify=false
X-GNOME-Autostart-enabled=true
EOF

echo "Installed $bin_dir/x2go-tray"
echo "Autostart: $auto_dir/x2go-tray.desktop"
echo "Start now (on the physical desktop): $bin_dir/x2go-tray &"
echo "Stop: pkill -f '^python3 $bin_dir/x2go-tray'"
