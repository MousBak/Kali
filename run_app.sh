#!/bin/bash
set -e

FLUTTER_PATH="/Users/bakayokomoussa/development/flutter"
TARGET_USER="bakayokomoussa"

echo "Applying permission fixes..."

# 1. Clear extended attributes (quarantine, provenance, etc)
echo "Clearing ALL extended attributes..."
sudo xattr -rc "$FLUTTER_PATH" 2>/dev/null || true

# 2. Clear ACLs
echo "Clearing ACLs..."
sudo chmod -R -N "$FLUTTER_PATH" 2>/dev/null || true

# 3. Ensure ownership
echo "Ensuring ownership..."
sudo chown -R "$TARGET_USER:staff" "$FLUTTER_PATH"

# 4. Ensure write permissions
echo "Ensuring write permissions..."
sudo chmod -R u+w "$FLUTTER_PATH"

echo "------------------------------------------------"
echo "✅ Permissions fixed."
echo "Now running 'flutter pub get' and 'flutter run'..."
echo "------------------------------------------------"

# Run as the user
cd /Users/bakayokomoussa/development/Kali
sudo -u "$TARGET_USER" flutter pub get
sudo -u "$TARGET_USER" flutter run -d chrome
