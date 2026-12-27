#!/usr/bin/env bash
set -Eeuo pipefail

VERSION="${1:?usage: build-deb.sh VERSION AGENT_SOURCE_DIR OUTPUT_DIR}"
AGENT_SOURCE="${2:?agent source directory required}"
OUTPUT="${3:?output directory required}"

# Debian versions must begin with a digit and contain only permitted
# version characters. Keep '-' first in the character class so it is literal.
if [[ ! "$VERSION" =~ ^[0-9][-A-Za-z0-9.+:~]*$ ]]; then
  echo "Invalid Debian package version: $VERSION" >&2
  exit 2
fi

[[ -d "$AGENT_SOURCE" ]] || { echo "Agent source directory not found: $AGENT_SOURCE" >&2; exit 1; }
[[ -f "$AGENT_SOURCE/pyproject.toml" ]] || { echo "Agent source is missing pyproject.toml" >&2; exit 1; }
command -v dpkg-deb >/dev/null || { echo "dpkg-deb is required" >&2; exit 1; }
command -v python3 >/dev/null || { echo "Python 3 is required" >&2; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
ROOT="$WORK/root"
install -d "$ROOT/DEBIAN" "$ROOT/usr/share/electro-commander/wheels" "$ROOT/usr/bin"

python3 -m venv "$WORK/build-venv"
"$WORK/build-venv/bin/python" -m pip wheel --wheel-dir "$ROOT/usr/share/electro-commander/wheels" "$AGENT_SOURCE"

cat > "$ROOT/DEBIAN/control" <<EOF
Package: electro-commander
Version: $VERSION
Section: admin
Priority: optional
Architecture: all
Depends: python3 (>= 3.11), python3-venv, ca-certificates
Maintainer: Electro Commander Maintainers
Description: Electro Commander per-device remote agent
 Persistent WebSocket-connected ECS agent with interactive first-run pairing.
EOF

cat > "$ROOT/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
ROOT=/opt/electro-commander
mkdir -p "$ROOT"
python3 -m venv "$ROOT/venv"
"$ROOT/venv/bin/python" -m pip install --no-index --find-links /usr/share/electro-commander/wheels electro-commander-agent
EOF
chmod 0755 "$ROOT/DEBIAN/postinst"

cat > "$ROOT/DEBIAN/prerm" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = remove ]; then rm -rf /opt/electro-commander/venv; fi
EOF
chmod 0755 "$ROOT/DEBIAN/prerm"

cat > "$ROOT/usr/bin/ecs" <<'EOF'
#!/bin/sh
exec /opt/electro-commander/venv/bin/ecs "$@"
EOF
chmod 0755 "$ROOT/usr/bin/ecs"

mkdir -p "$OUTPUT"
dpkg-deb --build --root-owner-group "$ROOT" "$OUTPUT/electro-commander_${VERSION}_all.deb"
