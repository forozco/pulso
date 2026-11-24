#!/bin/bash
# Compila Pulso y arma Pulso.app.  Uso:  ./build.sh            -> build/Pulso.app
#                                        ./build.sh --install  -> además lo copia a /Applications y lo abre
set -euo pipefail
cd "$(dirname "$0")"
APP=Pulso

swift build -c release
BIN="$(swift build -c release --show-bin-path)/$APP"

OUT="build/$APP.app"
rm -rf "$OUT"
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources"
cp "$BIN" "$OUT/Contents/MacOS/$APP"
cp Resources/Info.plist "$OUT/Contents/Info.plist"
cp Resources/AppIcon.icns "$OUT/Contents/Resources/AppIcon.icns"
codesign --force --sign - --identifier com.fernando.pulso "$OUT"
echo "✓ $OUT listo"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x "$APP" 2>/dev/null || true
  # Limpieza de la versión anterior (se llamaba Brote)
  if [[ -d /Applications/Brote.app ]]; then
    pkill -x Brote 2>/dev/null || true
    tccutil reset Accessibility com.fernando.brote >/dev/null 2>&1 || true
    rm -rf /Applications/Brote.app
    echo "✓ Brote anterior eliminado"
  fi
  # Cada compilación cambia la firma: borramos el permiso viejo de Accesibilidad
  # para que macOS lo vuelva a pedir para la versión nueva.
  tccutil reset Accessibility com.fernando.pulso >/dev/null 2>&1 || true
  rm -rf "/Applications/$APP.app"
  cp -R "$OUT" "/Applications/$APP.app"
  open "/Applications/$APP.app"
  echo "✓ Instalado en /Applications y abierto"
fi
