#!/bin/bash
set -e

FLUTTER_PATH="/Users/bakayokomoussa/development/flutter"
TARGET_USER="bakayokomoussa"
PROJECT_DIR="/Users/bakayokomoussa/development/Kali"

# Just run the app, assuming the user will run this script with sudo from their terminal
echo "Fixing permissions..."

# Fix Flutter SDK permissions
rm -f "$FLUTTER_PATH/bin/cache/engine.stamp" 2>/dev/null || true
rm -f "$FLUTTER_PATH/bin/cache/lockfile" 2>/dev/null || true
chown -R "$TARGET_USER:staff" "$FLUTTER_PATH" 2>/dev/null || true
chmod -R u+w "$FLUTTER_PATH" 2>/dev/null || true

# Fix Project permissions (including lib/l10n for generation and build/)
echo "Fixing project directory permissions..."
chown -R "$TARGET_USER:staff" "$PROJECT_DIR" 2>/dev/null || true
chmod -R u+w "$PROJECT_DIR" 2>/dev/null || true

echo "Regenerating localizations..."
# Run gen-l10n as the user
sudo -u "$TARGET_USER" flutter gen-l10n

echo "Running app..."
# We use 'sudo -u' to drop privileges back to the user for the actual build
sudo -u "$TARGET_USER" flutter run -d chrome
