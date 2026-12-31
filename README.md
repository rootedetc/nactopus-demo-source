# Nactopus Demo Repository

Nactopus ships with two pre-installed sources on PSA NAC *(compatibility across different NAC Wave and firmware versions is still being tested and may also work on Wave 1 / Wave 2)*:

1. **Nactopus — [`rootedetc/Nactopus`](https://github.com/rootedetc/Nactopus) (`nactopus`).** The official built-in Nactopus source providing automatic self-updates to Nactopus itself. It cannot be removed or uninstalled by users.
2. **Nactopus Demo Repository — [`rootedetc/nactopus-demo-repo`](https://github.com/rootedetc/nactopus-demo-repo) (this repository).** The pre-installed, removable showcase/demo repository holding demo apps (`nac_doom`, `nac_sysinfo`). It does **not** hold core or critical Nactopus dependencies; its role is to demonstrate how a clean Nactopus repository and GitHub publishing workflow are structured. Users can disable or remove it in Sources.

**No account or signing key is required.** Refresh the Store and choose which packages to install.

[Live catalog](https://raw.githubusercontent.com/rootedetc/nactopus-demo-repo/main/index.json) · [Latest release and checksums](https://github.com/rootedetc/nactopus-demo-repo/releases/latest)

## Packages

| Package | ID | Version | Category | Firmware |
| --- | --- | --- | --- | --- |
| **NAC DOOM** | `nac_doom` | `1.1.0` | `app` | `44.07.33.32` |
| **NAC System Info** | `nac_sysinfo` | `1.1.0` | `utility` | `44.07.33.32` |

- **NAC DOOM** — playable DOOM inside PSA NAC with native QtQuick touch controls, USB gamepad support, and flash-safe tmpfs rendering. No commercial WADs (`doom.wad` / `doom2.wad`) or copyrighted Peugeot stock QML files are bundled. Supply your own authorized IWAD (`doom1.wad` or `freedoom1.wad`) in `/opt/nac-doom/wad/`, and a trusted parking check executable at `/opt/nac-doom/system/is-parked` when `parked_only` is enabled.
- **NAC System Info** — an on-demand shell utility that prints uptime and optional system details. The sample interval setting demonstrates a slider without starting a background service.

## Publishing

See the [release guide](RELEASING.md) to create a public release or a private draft. GitHub Actions checks the catalog, archive checksums, manifests and payloads.
