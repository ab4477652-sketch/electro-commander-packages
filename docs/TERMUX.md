# Native Termux package

The native package recipe is at `termux/electro-commander/build.sh`. The build workflow currently targets `aarch64` and produces an architecture-independent `.deb` containing the Python agent and bundled wheels.

## Install from the signed repository

Inside Termux, first install the bootstrap dependencies:

```bash
pkg update
pkg install curl gnupg
```

Then run the repository setup script:

```bash
curl -fsSL https://raw.githubusercontent.com/ab4477652-sketch/electro-commander-packages/main/setup-termux-repo.sh | bash
pkg install electro-commander
```

The script adds the repository's exported public key under Termux's APT trusted key directory, writes a scoped `signed-by` source entry, and runs `apt-get update`. A signature or index failure causes the source and downloaded key to be removed. It does not require root.

After installation, use `ecs --version` and then `ecs` to start/pair the agent.

## Publishing

A successful **Build Termux** workflow automatically triggers **Publish signed Termux APT repository**. The publisher downloads the artifact from that exact build run, verifies that it contains one `electro-commander` package with architecture `all`, generates `Packages` and `Release`, signs both the inline and detached Release metadata, and publishes under:

`https://ab4477652-sketch.github.io/electro-commander-packages/termux`

To publish an existing build artifact manually, run **Publish signed Termux APT repository** from GitHub Actions and provide the successful Build Termux workflow run ID.

The publisher reuses the repository's existing `ECS_APT_SIGNING_KEY`, `ECS_APT_SIGNING_KEY_ID`, and optional `ECS_APT_SIGNING_KEY_PASSPHRASE` secrets. The private key is never published; only its exported public key is placed in the Termux feed.

## Current scope and validation

Only the aarch64 Termux build has been produced so far. The feed does not imply support for 32-bit ARM or x86 devices. Before broad release, test clean installation, upgrade, removal, and agent pairing on a real Termux installation.
