# Debian/Ubuntu APT package status

The repository includes a `.deb` builder and a manual signed-feed publishing workflow. Before the first release, configure `ECS_APT_SIGNING_KEY` and `ECS_APT_SIGNING_KEY_ID` in repository Actions secrets, enable GitHub Pages from the `gh-pages` branch, and dispatch the workflow with a version matching the agent source archive's `pyproject.toml`.

The package currently targets Debian/Ubuntu systems with Python 3.11 or newer. The package manager command must not be used until the first signed feed has been published and tested on a clean machine.
