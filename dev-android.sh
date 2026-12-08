#!/bin/bash
# Sous Clé — Serveur de développement Android
# Usage : ./dev-android.sh

PORT=8765
cd "$(dirname "$0")"

echo "============================================"
echo " Sous Clé — Dev Android"
echo "============================================"

if ! command -v python3 &>/dev/null; then
    echo "[ERREUR] Python 3 n'est pas installé."
    exit 1
fi

if ! command -v adb &>/dev/null; then
    echo "[ATTENTION] adb n'est pas installé."
    echo "  Android Platform Tools :"
    echo "  https://developer.android.com/tools/releases/platform-tools"
    echo ""
    echo "  Sans adb, tu peux tester :"
    echo "  - lance le serveur : python3 -m http.server $PORT"
    echo "  - sur ton téléphone, ouvre http://IP-DU-PC:$PORT"
    echo "  (mais crypto.subtle ne marchera pas sans HTTPS)"
    exit 1
fi

DEVICES=$(adb devices | grep -c "device$")
if [ "$DEVICES" -eq 0 ]; then
    echo "[ATTENTION] Aucun téléphone connecté."
    echo "  Active le débogage USB sur ton Pixel :"
    echo "  Paramètres → À propos → Numéro de build (taper 7 fois)"
    echo "  Paramètres → Système → Options développeur → Débogage USB"
    echo "  Puis rebranche le câble USB."
    exit 1
fi

echo "[1/3] Démarrage du serveur sur le port $PORT..."
python3 -m http.server $PORT --bind 127.0.0.1 &
SERVER_PID=$!
sleep 1

echo "[2/3] Redirection du port vers le téléphone..."
adb reverse tcp:$PORT tcp:$PORT

echo "[3/3] Ouverture dans Chrome sur le téléphone..."
adb shell am start -a android.intent.action.VIEW -d "http://localhost:$PORT"

echo ""
echo "============================================"
echo " ✓ App disponible sur ton Pixel"
echo "   → Chrome ouvre http://localhost:$PORT"
echo "   → Ajouter à l'écran d'accueil pour installer"
echo "============================================"
echo ""
echo "Ctrl+C pour arrêter."
echo "Debug : chrome://inspect sur ton PC."

trap "kill $SERVER_PID 2>/dev/null; adb reverse --remove tcp:$PORT 2>/dev/null; exit" INT TERM
wait $SERVER_PID
