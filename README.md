# Official Nactopus Repository

[Nactopus](https://github.com/rootedetc/Nactopus) comes with this demo repository preinstalled on PSA NAC Wave 3/4. **No account or signing key is required.** Refresh the Store and choose which packages to install. You can disable the repository in Sources.

[Live catalog](https://raw.githubusercontent.com/rootedetc/nactopus-official-repo/main/index.json) · [Latest release and checksums](https://github.com/rootedetc/nactopus-official-repo/releases/latest)

## Packages

| Package | ID | Version | Category | Firmware |
| --- | --- | --- | --- | --- |
| **NAC DOOM** | `nac_doom` | `1.1.0` | `app` | `44.07.33.32` |
| **NAC System Info** | `nac_sysinfo` | `1.1.0` | `utility` | `44.07.33.32` |

- **NAC DOOM** — playable DOOM inside PSA NAC with native QtQuick touch controls, USB gamepad support, and flash-safe tmpfs rendering. No commercial WADs (`doom.wad` / `doom2.wad`) or copyrighted Peugeot stock QML files are bundled. Supply your own authorized IWAD (`doom1.wad` or `freedoom1.wad`) in `/opt/nac-doom/wad/`, and a trusted parking check executable at `/opt/nac-doom/system/is-parked` when `parked_only` is enabled.
- **NAC System Info** — an on-demand shell utility that prints uptime and optional system details. The sample interval setting demonstrates a slider without starting a background service.

## Screenshots

These earlier emulator screenshots show the Store, package details and Sources before NAC System Info was added. The current demo catalog is unsigned.

<p>
  <img src="docs/screenshots/nactopus-tab-store.png" width="49%" alt="Nactopus Store tab showing the official NAC DOOM 1.1.0 listing">
  <img src="docs/screenshots/nactopus-detail.png" width="49%" alt="Nactopus package detail view for NAC DOOM 1.1.0 marked VERIFIED OFFICIAL">
</p>
<p>
  <img src="docs/screenshots/nactopus-sources.png" width="49%" alt="Nactopus Sources tab showing the preinstalled Official Nactopus Repository feed">
</p>

## Publishing

See the [release guide](RELEASING.md) to create a public release or a private draft. GitHub Actions checks the catalog, archive checksums, manifests and payloads.
