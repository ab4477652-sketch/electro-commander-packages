# Release pipeline design

1. A tagged ECS agent release builds a universal Python wheel and source archive.
2. Linux CI builds Debian `.deb` packages from the versioned artifact.
3. Termux compatibility is tested separately; package names and Python paths must be verified against current Termux repositories before release.
4. The package publisher generates `Packages`, `Packages.gz`, and a signed `Release` file.
5. GitHub Pages serves the APT feed over HTTPS. The public signing key is committed here; the private signing key remains a protected Actions secret.
6. CI installs the package into clean Debian/Ubuntu and Termux environments and verifies `ecs version`, `ecs doctor`, and first-run pairing prompts without registering a real device.

A package must not be published if signature verification, dependency resolution, or clean-install tests fail.
