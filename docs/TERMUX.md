# Native Termux package

The Termux package recipe lives at `termux/electro-commander/build.sh`.
It uses the official `termux-packages` build system rather than reusing
the Ubuntu/Debian package.

## Build and verification

Run the **Build Termux package** workflow manually. It checks out the private
ECS agent source, stages it as a local source directory for the official
Termux builder, builds for the `aarch64` target, verifies package metadata
and maintainer scripts, and uploads a short-lived CI artifact.

The recipe is platform-independent because the agent and its Python wheels
are pure Python. It depends on Termux `python`, `python-pip`, and
`ca-certificates`. Python wheels are bundled in the package so installation
does not need to fetch the ECS application or its Python dependencies from
PyPI. The post-install script installs those bundled wheels using Termux's
Python environment.

## Current limitations

- This workflow builds and verifies an artifact; it does not publish an APT
  repository or make `pkg install electro-commander` available.
- The package has only been targeted at aarch64 in CI so far. Other Termux
  architectures need separate builds and device testing.
- A real install/upgrade/removal test on a clean Termux app is still required
  before advertising the package as ready for general use.
- The source is pinned to the configured ECS feature branch and version
  validation prevents accidentally packaging a different agent version.
