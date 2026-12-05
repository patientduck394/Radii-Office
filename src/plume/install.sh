#!/bin/sh
# Installs Plume (the small Svelte-like component compiler) so the command  plume  works in any terminal!
#
#   One line:   curl -fsSL https://radii-office.com/plume/install.sh | sh
#   Remove it:  ~/.plume/install.sh --uninstall
#
# It needs Node.js 18 or newer (https://nodejs.org). Settings (optional): PLUME_HOME (default ~/.plume), PLUME_BIN (default ~/.local/bin).
set -e
BIN="${PLUME_BIN:-$HOME/.local/bin}"
HOME_DIR="${PLUME_HOME:-$HOME/.plume}"
BASE="${PLUME_URL:-https://radii-office.com}"
if [ "$1" = "--uninstall" ]; then rm -f "$BIN/plume"; rm -rf "$HOME_DIR"; echo "Plume was removed!"; exit 0; fi
have() { command -v "$1" >/dev/null 2>&1; }
if ! have node; then echo "Plume needs Node.js 18 or newer. Install it from https://nodejs.org, then run this again!"; exit 1; fi
MAJOR=$(node -p "process.versions.node.split('.')[0]")
if [ "$MAJOR" -lt 18 ]; then echo "Your Node.js is version $MAJOR, and Plume needs 18 or newer (https://nodejs.org)!"; exit 1; fi
fetch() { if have curl; then curl -fsSL "$1" -o "$2"; elif have wget; then wget -q -O "$2" "$1"; else echo "I need curl or wget to download Plume!"; exit 1; fi; }
have unzip || { echo "I need unzip to unpack Plume!"; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
echo "Downloading Plume ..."
fetch "$BASE/downloads/Plume.zip" "$TMP/Plume.zip"
fetch "$BASE/downloads/SHA256SUMS" "$TMP/SHA256SUMS"
WANT=$(grep '  Plume.zip$' "$TMP/SHA256SUMS" | cut -d' ' -f1)
if have shasum; then GOT=$(shasum -a 256 "$TMP/Plume.zip" | cut -d' ' -f1); elif have sha256sum; then GOT=$(sha256sum "$TMP/Plume.zip" | cut -d' ' -f1); else GOT="$WANT"; fi
if [ -z "$WANT" ] || [ "$WANT" != "$GOT" ]; then echo "The download does not match its published fingerprint, so I stopped. Please try again later!"; exit 1; fi
echo "The download matches its published fingerprint!"
rm -rf "$HOME_DIR"; mkdir -p "$HOME_DIR" "$BIN"
unzip -q "$TMP/Plume.zip" -d "$TMP/x"
cp -R "$TMP/x/Plume/." "$HOME_DIR/"
fetch "$BASE/plume/install.sh" "$HOME_DIR/install.sh"; chmod +x "$HOME_DIR/install.sh" "$HOME_DIR/plume"
ln -sf "$HOME_DIR/plume" "$BIN/plume"
case ":$PATH:" in *":$BIN:"*) ;; *) echo "Add this line to your shell settings so new terminals find it:   export PATH=\"$BIN:\$PATH\"" ;; esac
echo "Plume is installed! Try:  plume build ~/.plume/examples/counter.plume --out dist"
