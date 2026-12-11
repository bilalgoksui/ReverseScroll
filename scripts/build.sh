#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

INSTALL=0
PACKAGE=0
case "${1:-}" in
  --install) INSTALL=1 ;;
  --package) PACKAGE=1 ;;
esac

swift build -c release --product ReverseScroll

BIN="$(swift build -c release --show-bin-path)/ReverseScroll"
APP="$ROOT/dist/ReverseScroll.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources"

cp "$BIN" "$APP/Contents/MacOS/ReverseScroll"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

chmod +x "$APP/Contents/MacOS/ReverseScroll"
# Ad-hoc signing ties the Accessibility permission to the binary hash, so every
# rebuild silently loses it. Use a stable local identity when one exists.
IDENTITY="${SIGN_IDENTITY:-OpenTab Developer}"
security find-identity -v -p codesigning 2>/dev/null | grep -F -q "$IDENTITY" || IDENTITY="-"
codesign --force --sign "$IDENTITY" --identifier app.reversescroll "$APP/Contents/MacOS/ReverseScroll"
codesign --force --sign "$IDENTITY" --identifier app.reversescroll "$APP"

echo "Built $APP"

if [[ "$PACKAGE" -eq 1 ]]; then
  ZIP="$ROOT/dist/ReverseScroll-macos.zip"
  rm -f "$ZIP"
  ditto -c -k --keepParent "$APP" "$ZIP"
  echo "Packaged $ZIP"
fi

if [[ "$INSTALL" -eq 1 ]]; then
  DEST="/Applications/Reverse Scroll.app"
  rm -rf "$DEST"
  cp -R "$APP" "$DEST"
  echo "Installed $DEST"
fi
