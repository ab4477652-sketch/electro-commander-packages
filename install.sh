#!/usr/bin/env bash
set -Eeuo pipefail

# User-local installer for Termux, Debian/Ubuntu, and other Linux systems.
# Does not require root and never writes pairing credentials into this script.
SERVER_BASE="${ECS_SERVER_BASE_URL:-https://electro-commander.onrender.com}"
INSTALL_ROOT="${ECS_INSTALL_ROOT:-${HOME}/.local/share/electro-commander}"
BIN_DIR="${ECS_BIN_DIR:-${HOME}/.local/bin}"
PYTHON=""

if command -v python3 >/dev/null 2>&1; then
  PYTHON="$(command -v python3)"
elif command -v python >/dev/null 2>&1; then
  PYTHON="$(command -v python)"
fi

if [[ -z "$PYTHON" ]]; then
  if command -v pkg >/dev/null 2>&1; then
    echo "Python is required. Install it with: pkg install python"
  elif command -v apt-get >/dev/null 2>&1; then
    echo "Python 3 is required. Install it with: sudo apt-get install python3 python3-venv python3-pip"
  else
    echo "Python 3.11+ is required. Install Python and rerun this installer." >&2
  fi
  exit 1
fi

"$PYTHON" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3,11) else 1)' || {
  echo "ECS requires Python 3.11 or newer." >&2
  exit 1
}

for tool in curl tar; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Missing required tool: $tool" >&2
    exit 1
  }
done

mkdir -p "$INSTALL_ROOT" "$BIN_DIR"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

printf 'Downloading ECS agent archive from %s ...\n' "$SERVER_BASE"
curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 \
  "$SERVER_BASE/download/agent.tar.gz" -o "$TMP_DIR/agent.tar.gz"

VALIDATOR_URL="https://raw.githubusercontent.com/ab4477652-sketch/electro-commander-packages/main/scripts/validate-agent-archive.py"
curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 \
  "$VALIDATOR_URL" -o "$TMP_DIR/validate-agent-archive.py"
"$PYTHON" "$TMP_DIR/validate-agent-archive.py" "$TMP_DIR/agent.tar.gz"

tar -xzf "$TMP_DIR/agent.tar.gz" -C "$TMP_DIR"
[[ -f "$TMP_DIR/agent/pyproject.toml" ]] || {
  echo "Invalid ECS agent archive." >&2
  exit 1
}

if [[ ! -x "$INSTALL_ROOT/venv/bin/python" ]]; then
  "$PYTHON" -m venv "$INSTALL_ROOT/venv" || {
    echo "Could not create a Python virtual environment. On Debian/Ubuntu install python3-venv; on Termux install python." >&2
    exit 1
  }
fi
"$INSTALL_ROOT/venv/bin/python" -m pip install --upgrade pip
"$INSTALL_ROOT/venv/bin/python" -m pip install --upgrade "$TMP_DIR/agent"

cat > "$BIN_DIR/ecs" <<EOF
#!/usr/bin/env sh
export ECS_SERVER_URL="${ECS_SERVER_URL:-wss://electro-commander.onrender.com/ws/device}"
exec "$INSTALL_ROOT/venv/bin/ecs" "\$@"
EOF
chmod 0755 "$BIN_DIR/ecs"

printf '\nECS agent installed.\n'
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
  printf 'Add this to your shell profile: export PATH="%s:$PATH"\n' "$BIN_DIR"
fi
printf 'Next: ecs (first run starts device pairing)\n'
