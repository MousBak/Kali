#!/bin/bash
set -e

FLUTTER_PATH="/Users/bakayokomoussa/development/flutter"
TARGET_USER="bakayokomoussa"

# Just run the analysis, assuming the user will run this script with sudo from their terminal
echo "Fixing permissions for analysis..."
rm -f "$FLUTTER_PATH/bin/cache/engine.stamp" 2>/dev/null || true
rm -f "$FLUTTER_PATH/bin/cache/lockfile" 2>/dev/null || true
chown -R "$TARGET_USER:staff" "$FLUTTER_PATH" 2>/dev/null || true
chmod -R u+w "$FLUTTER_PATH" 2>/dev/null || true

echo "Running flutter analyze..."
sudo -u "$TARGET_USER" flutter analyze
