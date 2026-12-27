#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILDER="$ROOT/scripts/build-deb.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

bash -n "$BUILDER"

expect_exit() {
  local expected="$1"; shift
  local actual=0
  "$@" >"$TMP/stdout" 2>"$TMP/stderr" || actual=$?
  if [[ "$actual" -ne "$expected" ]]; then
    echo "Expected exit $expected, got $actual: $*" >&2
    cat "$TMP/stderr" >&2
    exit 1
  fi
}

# Valid Debian versions pass validation and reach the source-directory check.
expect_exit 1 bash "$BUILDER" 0.2.0 "$TMP/missing-source" "$TMP/out"
expect_exit 1 bash "$BUILDER" 1:0.2.0-rc1 "$TMP/missing-source" "$TMP/out"

# Invalid values must be rejected before any source/build operation.
expect_exit 2 bash "$BUILDER" latest "$TMP/missing-source" "$TMP/out"
expect_exit 2 bash "$BUILDER" ../0.2.0 "$TMP/missing-source" "$TMP/out"
expect_exit 2 bash "$BUILDER" '0.2.0;touch /tmp/ecs-version-guard-pwned' "$TMP/missing-source" "$TMP/out"
expect_exit 2 bash "$BUILDER" 0.2.0/evil "$TMP/missing-source" "$TMP/out"

if [[ -e /tmp/ecs-version-guard-pwned ]]; then
  echo 'Version input unexpectedly executed a shell command' >&2
  exit 1
fi

# Build a tiny fixture distribution to exercise the complete .deb assembly
# without requiring access to the private ECS source repository.
FIXTURE="$TMP/fixture"
mkdir -p "$FIXTURE/src/ecs_agent"
cat > "$FIXTURE/pyproject.toml" <<'EOF'
[build-system]
requires = ["setuptools>=68", "wheel"]
build-backend = "setuptools.build_meta"

[project]
name = "electro-commander-agent"
version = "0.2.0"
requires-python = ">=3.11"
dependencies = []

[project.scripts]
ecs = "ecs_agent.cli:main"

[tool.setuptools.packages.find]
where = ["src"]
EOF
cat > "$FIXTURE/src/ecs_agent/__init__.py" <<'EOF'
__version__ = "0.2.0"
EOF
cat > "$FIXTURE/src/ecs_agent/cli.py" <<'EOF'
def main():
    print("ECS fixture CLI")
EOF

mkdir -p "$TMP/out"
"$BUILDER" 0.2.0 "$FIXTURE" "$TMP/out"
DEB="$TMP/out/electro-commander_0.2.0_all.deb"
test -s "$DEB"
test "$(dpkg-deb -f "$DEB" Package)" = "electro-commander"
test "$(dpkg-deb -f "$DEB" Version)" = "0.2.0"
test "$(dpkg-deb -f "$DEB" Architecture)" = "all"
dpkg-deb -c "$DEB" | grep -q '/electro-commander-agent-0.2.0'
dpkg-deb --ctrl-tarfile "$DEB" | tar -tf - | grep -q './postinst'
dpkg-deb --ctrl-tarfile "$DEB" | tar -tf - | grep -q './prerm'

echo 'Debian builder validation and fixture package-build tests passed.'
