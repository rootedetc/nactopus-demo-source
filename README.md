# Official Nactopus Repository

Nactopus ships with two sources on PSA NAC Wave 3/4:

1. **Main built-in source — [`rootedetc/Nactopus`](https://github.com/rootedetc/Nactopus).** The Nactopus project repository itself. It is the official, verified, primary built-in source that delivers Nactopus self-updates directly on the NAC and cannot be removed or uninstalled by users.
2. **Pre-installed Official Nactopus Repo — [`rootedetc/nactopus-official-repo`](https://github.com/rootedetc/nactopus-official-repo) (this repository).** Pre-installed alongside the main source and holds showcase/demo packages (`nac_doom`, `nac_sysinfo`). It does **not** hold core or critical Nactopus dependencies; its role is to be the official demo/reference source showing developers how to structure and publish their own Nactopus repository. Users can disable it in Sources.

**No account or signing key is required.** Refresh the Store and choose which packages to install.

[Live catalog](https://raw.githubusercontent.com/rootedetc/nactopus-official-repo/main/index.json) · [Latest release and checksums](https://github.com/rootedetc/nactopus-official-repo/releases/latest)

## Packages

| Package | ID | Version | Category | Firmware |
| --- | --- | --- | --- | --- |
| **NAC DOOM** | `nac_doom` | `1.1.0` | `app` | `44.07.33.32` |
| **NAC System Info** | `nac_sysinfo` | `1.1.0` | `utility` | `44.07.33.32` |

- **NAC DOOM** — playable DOOM inside PSA NAC with native QtQuick touch controls, USB gamepad support, and flash-safe tmpfs rendering. No commercial WADs (`doom.wad` / `doom2.wad`) or copyrighted Peugeot stock QML files are bundled. Supply your own authorized IWAD (`doom1.wad` or `freedoom1.wad`) in `/opt/nac-doom/wad/`, and a trusted parking check executable at `/opt/nac-doom/system/is-parked` when `parked_only` is enabled.
- **NAC System Info** — an on-demand shell utility that prints uptime and optional system details. The sample interval setting demonstrates a slider without starting a background service.

## Publishing

See the [release guide](RELEASING.md) to create a public release or a private draft. GitHub Actions checks the catalog, archive checksums, manifests and payloads.
