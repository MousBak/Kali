#!/bin/bash
set -e

FLUTTER_PATH="/Users/bakayokomoussa/development/flutter"
TARGET_USER="bakayokomoussa"
PROJECT_DIR="/Users/bakayokomoussa/development/Kali"

echo "Applying final aggressive permission fixes..."

# 1. Clear extended attributes
echo "Clearing ALL extended attributes..."
sudo xattr -rc "$FLUTTER_PATH" 2>/dev/null || true

# 2. Clear ACLs
echo "Clearing ACLs..."
sudo chmod -R -N "$FLUTTER_PATH" 2>/dev/null || true

# 3. Ensure ownership
echo "Ensuring ownership..."
sudo chown -R "$TARGET_USER:staff" "$FLUTTER_PATH"
# Also fix project ownership to be safe
sudo chown -R "$TARGET_USER:staff" "$PROJECT_DIR"

# 4. Ensure write permissions
echo "Ensuring write permissions..."
sudo chmod -R u+w "$FLUTTER_PATH"

# 5. Remove problematic cache files
echo "Removing engine stamp to force clean state..."
rm -f "$FLUTTER_PATH/bin/cache/engine.stamp"
rm -f "$FLUTTER_PATH/bin/cache/lockfile"

echo "------------------------------------------------"
echo "✅ Environment cleaned."
echo "Now running 'flutter create .' to generate platform code..."
echo "------------------------------------------------"

# Run flutter create as the user in the project directory
cd "$PROJECT_DIR"
sudo -u "$TARGET_USER" flutter create .

echo "------------------------------------------------"
echo "✅ Project updated!"
echo "Now running 'flutter run'..."
echo "------------------------------------------------"

# Run flutter run
sudo -u "$TARGET_USER" flutter run
