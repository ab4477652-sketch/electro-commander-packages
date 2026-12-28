#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

REPO="https://ab4477652-sketch.github.io/electro-commander-packages/termux"
KEYRING="$PREFIX/etc/apt/trusted.gpg.d/electro-commander.gpg"
SOURCE="$PREFIX/etc/apt/sources.list.d/electro-commander.list"
TMP_KEY="$(mktemp)"

cleanup() { rm -f "$TMP_KEY"; }
trap cleanup EXIT

if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX/etc/apt" ]; then
  echo "Run this script inside Termux." >&2
  exit 1
fi
if [ "$(uname -m)" != "aarch64" ]; then
  echo "The current published package targets aarch64 Termux only." >&2
  exit 1
fi
command -v curl >/dev/null 2>&1 || { echo "Install curl first: pkg install curl" >&2; exit 1; }

mkdir -p "$PREFIX/etc/apt/trusted.gpg.d" "$PREFIX/etc/apt/sources.list.d"
curl --fail --silent --show-error --location "$REPO/electro-commander-keyring.gpg" -o "$TMP_KEY"
test -s "$TMP_KEY"
gpg --show-keys "$TMP_KEY" >/dev/null 2>&1 || {
  echo "Downloaded repository key is invalid." >&2
  exit 1
}
install -m 0644 "$TMP_KEY" "$KEYRING"
printf 'deb [arch=aarch64 signed-by=%s] %s stable main\n' "$KEYRING" "$REPO" > "$SOURCE"

if ! apt-get update; then
  rm -f "$SOURCE" "$KEYRING"
  echo "Repository signature or index validation failed; repository configuration was rolled back." >&2
  exit 1
fi

echo
echo "Electro Commander Termux repository configured."
echo "Install with: pkg install electro-commander"
