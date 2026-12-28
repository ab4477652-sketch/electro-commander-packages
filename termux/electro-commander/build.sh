TERMUX_PKG_HOMEPAGE="https://github.com/ab4477652-sketch/electro-commander"
TERMUX_PKG_DESCRIPTION="Electro Commander per-device remote agent"
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="Electro Commander Maintainers"
TERMUX_PKG_VERSION="0.2.2"
TERMUX_PKG_SRCURL="file:///home/builder/termux-packages/sources/electro-commander-agent"
TERMUX_PKG_SHA256=SKIP_CHECKSUM
TERMUX_PKG_DEPENDS="python, python-pip, ca-certificates"
TERMUX_PKG_PLATFORM_INDEPENDENT=true
TERMUX_PKG_BUILD_IN_SRC=true

termux_step_make() {
    mkdir -p "$TERMUX_PKG_BUILDDIR/wheels"
    python3 -m pip wheel \
        --wheel-dir "$TERMUX_PKG_BUILDDIR/wheels" \
        "$TERMUX_PKG_SRCDIR"
}

termux_step_make_install() {
    local wheel
    install -d "$TERMUX_PREFIX/share/electro-commander/wheels"
    shopt -s nullglob
    local wheels=("$TERMUX_PKG_BUILDDIR"/wheels/*.whl)
    if [ "${#wheels[@]}" -eq 0 ]; then
        termux_error_exit "No Python wheels were produced for Electro Commander."
    fi
    for wheel in "${wheels[@]}"; do
        install -Dm644 "$wheel" \
            "$TERMUX_PREFIX/share/electro-commander/wheels/$(basename "$wheel")"
    done
}

termux_step_create_debscripts() {
    cat > ./postinst <<'POSTINST'
#!/data/data/com.termux/files/usr/bin/sh
set -e
"$PREFIX/bin/python" -m pip install --no-index \
    --find-links "$PREFIX/share/electro-commander/wheels" \
    "electro-commander-agent==0.2.2"
POSTINST
    cat > ./prerm <<'PRERM'
#!/data/data/com.termux/files/usr/bin/sh
set -e
if [ "${1:-}" = "remove" ]; then
    "$PREFIX/bin/python" -m pip uninstall -y electro-commander-agent || true
fi
PRERM
    chmod 0755 ./postinst ./prerm
    sh -n ./postinst
    sh -n ./prerm
}
