#!/bin/bash
# Instala a última versão do NativaBar a partir do GitHub.
# Uso: curl -fsSL https://raw.githubusercontent.com/guisjlender/nativabar/main/install.sh | bash
set -euo pipefail

URL="https://github.com/guisjlender/nativabar/releases/latest/download/NativaBar.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [[ "$(sw_vers -productVersion | cut -d. -f1)" -lt 14 ]]; then
  echo "O NativaBar precisa do macOS 14 (Sonoma) ou mais novo." >&2
  exit 1
fi

echo "Baixando o NativaBar..."
curl -fsSL "$URL" -o "$TMP/NativaBar.zip"
ditto -x -k "$TMP/NativaBar.zip" "$TMP"

DEST="/Applications"
[[ -w "$DEST" ]] || DEST="$HOME/Applications"
mkdir -p "$DEST"

pkill -x NativaBar 2>/dev/null || true
rm -rf "$DEST/NativaBar.app"
ditto "$TMP/NativaBar.app" "$DEST/NativaBar.app"
# O app é assinado ad-hoc (não notarizado pela Apple): tira a quarentena para o macOS abrir sem bloquear.
xattr -dr com.apple.quarantine "$DEST/NativaBar.app" 2>/dev/null || true

open "$DEST/NativaBar.app"
echo "Pronto! NativaBar instalado em $DEST. Procure a cuia na barra de menu."
