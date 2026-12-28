# Release pipeline

1. Update the agent version in `agent/pyproject.toml` and `agent/ecs_agent/__init__.py` together.
2. Build the Debian package from the private ECS `main` branch and validate package metadata and maintainer scripts.
3. Build the Termux package from the same `main` branch and verify its metadata and bundled wheels.
4. Publish the signed APT repository with `Suite: stable`, `Codename: stable`, `Components: main`, and `Architectures: all` metadata.
5. Keep the public signing key in the Pages feed and the private signing key only in protected Actions secrets.
6. Test install, upgrade, removal, `ecs --version`, and first-run pairing on clean Debian and Termux environments before advertising a release.
