# Electro Commander installers and package distribution

Public distribution repository for ECS installers, signed APT metadata, and package build workflows. Application source remains in the private `electro-commander` repository.

## User-local bootstrap installer

**Termux:**
```bash
pkg update && pkg install python curl tar
curl -fsSL https://raw.githubusercontent.com/ab4477652-sketch/electro-commander-packages/main/install.sh | bash
```

**Debian/Ubuntu (without APT feed):**
```bash
sudo apt-get update && sudo apt-get install -y python3 python3-venv python3-pip curl tar
curl -fsSL https://raw.githubusercontent.com/ab4477652-sketch/electro-commander-packages/main/install.sh | bash
```

The bootstrap installs into the current user's home directory and does not need root. Run `ecs --version` to check the installed version, then `ecs` to pair. It defaults to the Render endpoint and waits up to 60 seconds for the server health check before pairing.

## Native package-manager status

- **Debian/Ubuntu:** the signed APT feed is published at `https://ab4477652-sketch.github.io/electro-commander-packages/apt` and currently offers `electro-commander` version `0.2.0`. The next `0.2.1` release will be published after the source-version update and package workflow pass. The APT Release metadata is being corrected to declare the `stable` suite/codename consistently.
- **Termux:** a native Termux package recipe and build workflow exist, but the workflow currently produces a CI artifact rather than a public Termux repository. A clean Termux install/upgrade/removal test and broader architecture builds are still required before `pkg install electro-commander` can be advertised.

## Release security

The APT publisher requires `ECS_SOURCE_REPO_TOKEN`, `ECS_APT_SIGNING_KEY`, and `ECS_APT_SIGNING_KEY_ID` repository Actions secrets. An optional `ECS_APT_SIGNING_KEY_PASSPHRASE` protects the signing key. Never commit the private signing key. Signature checking is mandatory; no `trusted=yes` shortcut is used.
