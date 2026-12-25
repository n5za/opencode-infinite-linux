#!/usr/bin/env bash
set -euo pipefail

# OpenCode Infinite Linux installer
# Downloads official Linux builds from the upstream GitLab releases.

VERSION="${VERSION:-2.65.0}"
PROJECT_ID="88367491" # gitlab.com/jekooo/opencode-infinite
BASE="https://gitlab.com/api/v4/projects/${PROJECT_ID}/packages/generic/opencode-infinite-desktop/${VERSION}"
BASE_RUNE="https://gitlab.com/api/v4/projects/${PROJECT_ID}/packages/generic/opencode-infinite/${VERSION}"
APPIMAGE_URL="${BASE}/OpenCode-Infinite.AppImage"
RUNE_URL="${BASE_RUNE}/OpenCode-Infinite-Rune"
MANIFEST_URL="https://gitlab.com/jekooo/opencode-infinite/-/raw/main/latest-linux.yml"
DEST="${DEST:-$HOME/Applications/OpenCodeInfinite}"
ICON_DEST="$DEST/icon.png"

need() { command -v "$1" >/dev/null 2>&1 || { echo "missing required command: $1" >&2; exit 1; }; }
need curl
need python3

mkdir -p "$DEST"

echo "==> Downloading OpenCode Infinite Linux v${VERSION}"
echo "    -> AppImage"
curl -fL --progress-bar -o "$DEST/OpenCode-Infinite-${VERSION}.AppImage" "$APPIMAGE_URL"
echo "    -> Rune (portable)"
curl -fL --progress-bar -o "$DEST/OpenCode-Infinite-Rune-${VERSION}" "$RUNE_URL"

chmod +x "$DEST/OpenCode-Infinite-${VERSION}.AppImage" "$DEST/OpenCode-Infinite-Rune-${VERSION}"

echo "==> Verifying AppImage SHA512 against latest-linux.yml"
python3 - "$DEST/OpenCode-Infinite-${VERSION}.AppImage" "$MANIFEST_URL" <<'PY'
import hashlib, base64, sys, urllib.request, re
path, manifest = sys.argv[1], sys.argv[2]
data = open(path,'rb').read()
got = base64.b64encode(hashlib.sha512(data).digest()).decode()
txt = urllib.request.urlopen(manifest, timeout=30).read().decode()
m = re.search(r"sha512:\s*([A-Za-z0-9+/=]+)", txt)
if not m:
    print('warn: could not read sha512 from manifest; skipping verify'); raise SystemExit(0)
expected = m.group(1).strip()
if got != expected:
    print('ERROR: sha512 mismatch'); print(' got:', got); print(' exp:', expected); raise SystemExit(1)
print('ok: sha512 matches')
PY

# icon (extract from appimage if possible, else fetch from repo)
if [ ! -f "$ICON_DEST" ]; then
  if command -v 7z >/dev/null 2>&1; then :; fi
  # grab icon from the appimage's embedded path by extracting a small piece is overkill;
  # use a generic fallback: download from upstream repo raw if present, else keep none.
  curl -fsSL -o "$ICON_DEST" "https://gitlab.com/jekooo/opencode-infinite/-/raw/main/images/icon.png" 2>/dev/null || true
fi

echo "==> Installing desktop entry"
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/opencode-infinite.desktop" <<DESK
[Desktop Entry]
Name=OpenCode Infinite
Comment=OpenCode Infinite Desktop (Linux AppImage)
Exec=$DEST/OpenCode-Infinite-${VERSION}.AppImage %U
Icon=$ICON_DEST
Terminal=false
Type=Application
Categories=Development;Utility;
StartupWMClass=ai.opencode.desktop
DESK

cat > "$HOME/.local/share/applications/opencode-infinite-rune.desktop" <<DESK
[Desktop Entry]
Name=OpenCode Infinite (Rune)
Comment=OpenCode Infinite Rune Desktop (native Linux)
Exec=$DEST/OpenCode-Infinite-Rune-${VERSION}
Icon=$ICON_DEST
Terminal=false
Type=Application
Categories=Development;Utility;
DESK

# optional deps (Arch)
if command -v pacman >/dev/null 2>&1; then
  if ! command -v tor >/dev/null 2>&1; then
    echo "==> (optional) install tor for Tor mode: sudo pacman -S --needed tor"
  fi
fi

echo "==> Done."
echo "    AppImage: $DEST/OpenCode-Infinite-${VERSION}.AppImage"
echo "    Rune:     $DEST/OpenCode-Infinite-Rune-${VERSION}"
echo "    Launch from menu: 'OpenCode Infinite'"
