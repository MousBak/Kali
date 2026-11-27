#!/bin/bash
set -e

# Define the correct user and paths
TARGET_USER="bakayokomoussa"
FLUTTER_PATH="/Users/bakayokomoussa/development/flutter"

echo "Running fix script as root..."

# Ensure we are running as root
if [ "$EUID" -ne 0 ]; then 
  echo "Please run this script with sudo: sudo ./fix_flutter_permissions.sh"
  exit 1
fi

echo "Fixing ownership for user: $TARGET_USER"

# 1. Remove the problematic lock files explicitly
echo "Removing lock files..."
rm -f "$FLUTTER_PATH/bin/cache/engine.stamp"
rm -f "$FLUTTER_PATH/bin/cache/lockfile"

# 2. Change ownership of the entire flutter directory to the user
echo "Setting ownership of $FLUTTER_PATH to $TARGET_USER..."
chown -R "$TARGET_USER:staff" "$FLUTTER_PATH"

# 3. Ensure write permissions for the user
chmod -R u+w "$FLUTTER_PATH"

# 4. Clear quarantine attributes just in case
echo "Clearing quarantine attributes..."
xattr -r -d com.apple.quarantine "$FLUTTER_PATH" 2>/dev/null || true

# 5. Fix safe directory for git (running as the user)
echo "Configuring git safe directory..."
sudo -u "$TARGET_USER" git config --global --add safe.directory "$FLUTTER_PATH"

echo "------------------------------------------------"
echo "✅ Permissions fixed successfully!"
echo "Now attempting to run 'flutter doctor' as $TARGET_USER..."
echo "------------------------------------------------"

# Run flutter doctor as the user, not root
sudo -u "$TARGET_USER" flutter doctor
