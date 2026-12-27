# Electro Commander installers and package distribution

Public distribution repository for ECS installers, signed APT metadata, and release artifacts. Application source remains in the private `electro-commander` repository.

## Install now (bootstrap installer)

**Termux:**
```bash
pkg update && pkg install python curl tar
curl -fsSL https://raw.githubusercontent.com/ab4477652-sketch/electro-commander-packages/main/install.sh | bash
```

**Ubuntu/Debian:**
```bash
sudo apt-get update && sudo apt-get install -y python3 python3-venv python3-pip curl tar
curl -fsSL https://raw.githubusercontent.com/ab4477652-sketch/electro-commander-packages/main/install.sh | bash
```

The bootstrap installs into the current user's home directory and does not need root. First run `ecs` to pair the device. The ECS server archive endpoint must be online.

## Native package-manager status

- Debian/Ubuntu: signed APT feed build workflow is prepared, but the signing key and first published package feed are not configured yet. **Do not run `sudo apt install electro-commander` yet.**
- Termux: a native Termux package recipe and feed are not published yet. **Do not run `pkg install electro-commander` yet.**

The eventual package install commands will be `sudo apt install electro-commander` and `pkg install electro-commander` after the signed feed and Termux-specific package are published and tested.

## Release security

The APT workflow requires `ECS_SOURCE_REPO_TOKEN` (read access to the private ECS repository), `ECS_APT_SIGNING_KEY`, and `ECS_APT_SIGNING_KEY_ID` repository Actions secrets. An optional `ECS_APT_SIGNING_KEY_PASSPHRASE` secret protects the signing key. The private signing key must never be committed. The APT source setup script downloads and verifies the published public key. Signature checking is mandatory; no `trusted=yes` shortcut is used.
