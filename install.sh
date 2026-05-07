#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PACKAGE_DIR="$SCRIPT_DIR/package"

if [ ! -d "$PACKAGE_DIR" ]; then
    echo "Error: package/ directory not found"
    exit 1
fi

echo "Installing Mini Translate plasmoid..."
kpackagetool6 -t Plasma/Applet -u "$PACKAGE_DIR"

echo ""
echo "Restarting Plasma shell..."
systemctl --user restart plasma-plasmashell

echo ""
echo "Done! Add 'Mini Translate' to your system tray panel."