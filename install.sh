#!/bin/bash
set -euo pipefail

REPO_URL="https://github.com/djawadv/omarchy-daily-tasks.git"
PLUGIN_ID="d4c.daily-tasks"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

if [[ -d "$PLUGIN_DIR" ]]; then
  omarchy plugin update "$PLUGIN_ID"
  exec "$PLUGIN_DIR/setup.sh"
else
  omarchy plugin add "$REPO_URL" --enable
  exec "$PLUGIN_DIR/setup.sh" --keep-section
fi
