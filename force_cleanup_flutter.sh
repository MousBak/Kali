#!/bin/bash
set -e

FLUTTER_PATH="/Users/bakayokomoussa/development/flutter"

echo "⚠️  ATTENTION: Suppression forcée du cache Flutter..."
echo "Cible: $FLUTTER_PATH/bin/cache"

if [ -d "$FLUTTER_PATH/bin/cache" ]; then
    rm -rf "$FLUTTER_PATH/bin/cache"
    echo "✅ Cache supprimé."
else
    echo "Cache non trouvé (déjà supprimé ?)."
fi

echo "Suppression du fichier .lock (si présent)..."
rm -f "$FLUTTER_PATH/bin/cache/lockfile"

echo "------------------------------------------------"
echo "Maintenant, nous allons laisser Flutter retélécharger ses artefacts."
echo "Veuillez exécuter: flutter doctor"
echo "------------------------------------------------"
