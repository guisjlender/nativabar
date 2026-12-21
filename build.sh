#!/bin/zsh
# Gera build/NativaBar.app (universal: Apple Silicon + Intel, macOS 14+) e build/NativaBar.zip.
#   ./build.sh            só gera
#   ./build.sh instalar   gera e instala em /Applications (ou ~/Applications sem permissão)
set -e
cd "$(dirname "$0")"
VERSAO=1.0.1
APP=build/NativaBar.app
rm -rf build
mkdir -p $APP/Contents/MacOS $APP/Contents/Resources

for arch in arm64 x86_64; do
  swiftc -O -target $arch-apple-macos14 NativaBar.swift -o build/NativaBar-$arch
done
lipo -create build/NativaBar-arm64 build/NativaBar-x86_64 -output $APP/Contents/MacOS/NativaBar
rm build/NativaBar-arm64 build/NativaBar-x86_64

# Ícone do app (Recursos/AppIcon.png, 1024 px) -> AppIcon.icns
SET=build/AppIcon.iconset
mkdir -p $SET
for s in 16 32 128 256 512; do
  sips -z $s $s Recursos/AppIcon.png --out $SET/icon_${s}x${s}.png >/dev/null
  sips -z $((s*2)) $((s*2)) Recursos/AppIcon.png --out $SET/icon_${s}x${s}@2x.png >/dev/null
done
iconutil -c icns $SET -o $APP/Contents/Resources/AppIcon.icns
rm -rf $SET

# Ícones template da barra de menu
cp Recursos/cuia-parada.svg Recursos/cuia-tocando.svg $APP/Contents/Resources/

cat > $APP/Contents/Info.plist <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>NativaBar</string>
  <key>CFBundleDisplayName</key><string>NativaBar</string>
  <key>CFBundleIdentifier</key><string>io.github.guisjlender.nativabar</string>
  <key>CFBundleExecutable</key><string>NativaBar</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSAO</string>
  <key>CFBundleVersion</key><string>$VERSAO</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.music</string>
  <key>LSUIElement</key><true/>
</dict></plist>
EOF
# Assinatura ad-hoc (sem conta de desenvolvedor Apple): roda em qualquer Mac, mas o Gatekeeper avisa no 1º uso.
codesign --force --deep -s - $APP
ditto -c -k --keepParent $APP build/NativaBar.zip
echo "Gerado: $APP e build/NativaBar.zip (v$VERSAO)"

if [[ "$1" == "instalar" ]]; then
  DEST=/Applications
  [[ -w $DEST ]] || DEST=~/Applications
  mkdir -p $DEST
  pkill -x NativaBar || true
  rm -rf $DEST/NativaBar.app
  ditto $APP $DEST/NativaBar.app
  open $DEST/NativaBar.app
  echo "Instalado em $DEST/NativaBar.app"
fi
