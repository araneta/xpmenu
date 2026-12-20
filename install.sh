#!/usr/bin/env bash
# Install or update the XP Start Menu plasmoid for the current user.
DIR="$(cd "$(dirname "$0")" && pwd)/package"

if kpackagetool6 -t Plasma/Applet -u "$DIR" 2>/dev/null; then
    echo "Updated."
elif kpackagetool6 -t Plasma/Applet -i "$DIR"; then
    echo "Installed. Right-click your panel -> Add or Manage Widgets -> 'XP Start Menu'."
else
    echo "Install failed." >&2
    exit 1
fi

echo "Restarting Plasma so the new version loads..."
systemctl --user restart plasma-plasmashell
