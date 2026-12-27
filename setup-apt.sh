#!/usr/bin/env bash
set -Eeuo pipefail
REPO="https://ab4477652-sketch.github.io/electro-commander-packages"
KEYRING="/usr/share/keyrings/electro-commander-archive-keyring.gpg"
SOURCES="/etc/apt/sources.list.d/electro-commander.list"
if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then echo "Run with sudo: sudo bash setup-apt.sh" >&2; exit 1; fi
command -v curl >/dev/null || { echo "curl is required" >&2; exit 1; }
install -d -m 0755 /usr/share/keyrings
curl --fail --silent --show-error --location "$REPO/ecs-archive-keyring.gpg" -o "$KEYRING"
gpg --show-keys "$KEYRING" >/dev/null 2>&1 || { echo "Downloaded ECS signing key is invalid" >&2; rm -f "$KEYRING"; exit 1; }
chmod 0644 "$KEYRING"
printf 'deb [arch=all signed-by=%s] %s/apt stable main\n' "$KEYRING" "$REPO" > "$SOURCES"
apt-get update
printf '\nECS APT source configured. Install with: sudo apt install electro-commander\n'
