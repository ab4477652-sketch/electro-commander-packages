# Native Termux package

The Termux package recipe lives at `termux/electro-commander/build.sh` and uses the official `termux-packages` build system.

The workflow checks out the current `main` branch of the private ECS source, validates that the requested package version matches `agent/pyproject.toml`, stages the pure-Python agent and builds an `aarch64` Termux package. Python wheels are bundled so post-install does not need PyPI access.

The current workflow uploads a CI artifact; it does not publish a Termux package repository. Only aarch64 has been targeted so far. A real clean-install, upgrade, removal and runtime pairing test on Termux is required before general release.
