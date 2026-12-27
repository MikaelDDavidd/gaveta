#!/bin/sh
# Compila e instala em /Applications.
set -e
cd "$(dirname "$0")/.."
scripts/build.sh
osascript -e 'tell application id "dev.mikaeldavid.gaveta" to quit' 2>/dev/null || true
while pgrep -x Gaveta >/dev/null; do sleep 0.3; done
rm -rf "/Applications/Gaveta.app"
ditto "dist/Gaveta.app" "/Applications/Gaveta.app"
open "/Applications/Gaveta.app"
