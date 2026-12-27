#!/usr/bin/env bash
set -Eeuo pipefail
RECIPE="termux/electro-commander/build.sh"
grep -Fq 'TERMUX_PKG_PLATFORM_INDEPENDENT=true' "$RECIPE"
grep -Fq 'TERMUX_PKG_DEPENDS="python, python-pip, ca-certificates"' "$RECIPE"
grep -Fq 'TERMUX_PKG_SRCURL="file:///home/builder/termux-packages/sources/electro-commander-agent"' "$RECIPE"
grep -Fq 'python3 -m pip wheel' "$RECIPE"
grep -Fq -- '--no-index' "$RECIPE"
grep -Fq 'termux_error_exit "No Python wheels were produced' "$RECIPE"
if grep -Eq '(/usr/(bin|lib|share)|sudo[[:space:]])' "$RECIPE"; then
  echo "Termux recipe contains a host-FHS path or root-only command." >&2
  exit 1
fi
echo "Termux recipe invariants passed."
