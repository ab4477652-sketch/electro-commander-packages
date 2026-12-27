# Termux package status

The current supported Termux installation is the user-local bootstrap installer documented in the repository README. It installs the ECS Python agent in `~/.local/share/electro-commander` and places the `ecs` launcher in `~/.local/bin`.

A native `pkg install electro-commander` package is not yet available. It requires a Termux-compatible package build and repository metadata; a Debian `.deb` built for Ubuntu is not a substitute because Termux uses its own filesystem prefix and package dependency names. Do not add an unverified repository or use an unsigned package feed.
