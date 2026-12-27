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
expect_exit 2 bash "$BUILDER" 'latest' "$TMP/missing-source" "$TMP/out"
expect_exit 2 bash "$BUILDER" '../0.2.0' "$TMP/missing-source" "$TMP/out"
expect_exit 2 bash "$BUILDER" '0.2.0;touch /tmp/ecs-version-guard-pwned' "$TMP/missing-source" "$TMP/out"
expect_exit 2 bash "$BUILDER" '0.2.0/evil' "$TMP/missing-source" "$TMP/out"

if [[ -e /tmp/ecs-version-guard-pwned ]]; then
  echo 'Version input unexpectedly executed a shell command' >&2
  exit 1
fi

echo 'Debian builder validation tests passed.'
