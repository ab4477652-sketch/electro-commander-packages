# Electro Commander installers and package distribution

Public distribution repository for ECS installers, signed Debian and Termux APT feeds, and package build workflows. Application source remains in the private `electro-commander` repository.

## User-local bootstrap installer

**Termux:**
```bash
pkg update && pkg install python curl tar
curl -fsSL https://raw.githubusercontent.com/ab4477652-sketch/electro-commander-packages/main/install.sh | bash
```

**Debian/Ubuntu (without the APT feed):**
```bash
sudo apt-get update && sudo apt-get install -y python3 python3-venv python3-pip curl tar
curl -fsSL https://raw.githubusercontent.com/ab4477652-sketch/electro-commander-packages/main/install.sh | bash
```

The bootstrap installer installs into the current user's home directory and does not require root. Run `ecs --version` to check the installed version, then `ecs` to start/pair.

## Native package manager status

- **Debian/Ubuntu:** signed APT feed at `https://ab4477652-sketch.github.io/electro-commander-packages/apt`.
- **Termux:** signed aarch64 APT feed at `https://ab4477652-sketch.github.io/electro-commander-packages/termux`. Configure it with `setup-termux-repo.sh`, then install using `pkg install electro-commander`.
- The Termux build currently targets aarch64 only. A successful Termux package build automatically triggers the signed-feed publisher.

## Release security

The publishing workflows use repository Actions secrets for the private signing key and key ID. Never commit the private signing key. APT signature verification is required; no `trusted=yes` shortcut is used.
