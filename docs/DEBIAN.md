# Debian/Ubuntu APT package status

The repository includes a `.deb` builder and a manual signed-feed publishing workflow. Before the first release:

1. Configure `ECS_SOURCE_REPO_TOKEN` as a fine-grained GitHub token with read-only Contents access to the private `electro-commander` source repository.
2. Configure `ECS_APT_SIGNING_KEY` with the ASCII-armored private signing key and `ECS_APT_SIGNING_KEY_ID` with its long key ID. Set `ECS_APT_SIGNING_KEY_PASSPHRASE` if the key is encrypted. Never commit the private key.
3. Enable GitHub Pages from the `gh-pages` branch.
4. Dispatch the workflow with a version matching `agent/pyproject.toml` in the selected source branch.

The workflow checks out the private `feature/installers-terminal-policy` source branch directly, builds the `.deb`, creates signed APT metadata, and publishes the public key with the feed. The package currently targets Debian/Ubuntu systems with Python 3.11 or newer. Do not use the package-manager command until the first signed feed has been published and tested on a clean machine.
