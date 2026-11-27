#!/bin/bash
set -e

FLUTTER_PATH="/Users/bakayokomoussa/development/flutter"
TARGET_USER="bakayokomoussa"
PROJECT_DIR="/Users/bakayokomoussa/development/Kali"

echo "Permissions fix..."
rm -f "$FLUTTER_PATH/bin/cache/engine.stamp" 2>/dev/null || true
rm -f "$FLUTTER_PATH/bin/cache/lockfile" 2>/dev/null || true
chown -R "$TARGET_USER:staff" "$FLUTTER_PATH" 2>/dev/null || true
chmod -R u+w "$FLUTTER_PATH" 2>/dev/null || true
chown -R "$TARGET_USER:staff" "$PROJECT_DIR" 2>/dev/null || true

echo "Regenerating localizations to be sure..."
sudo -u "$TARGET_USER" flutter gen-l10n

echo "Running app..."
sudo -u "$TARGET_USER" flutter run -d chrome
