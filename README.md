# Nactopus Demo Source

Nactopus ships with two pre-installed sources on PSA NAC:

1. **Nactopus — [`rootedetc/Nactopus`](https://github.com/rootedetc/Nactopus) (`nactopus`).** The official built-in Nactopus source providing automatic self-updates to Nactopus itself. It cannot be removed or uninstalled by users.
2. **Nactopus Demo Source — [`rootedetc/nactopus-demo-source`](https://github.com/rootedetc/nactopus-demo-source) (this GitHub repository).** The pre-installed, removable showcase/demo source holding demo apps (`nac_doom`, `nac_sysinfo`, `hr_radio_logos`). It does **not** hold core or critical Nactopus dependencies; its role is to demonstrate how a clean Nactopus source and GitHub publishing workflow are structured. Users can disable or remove it in Sources.

[Live catalog](https://raw.githubusercontent.com/rootedetc/nactopus-demo-source/main/index.json) · [Latest release and checksums](https://github.com/rootedetc/nactopus-demo-source/releases/latest)

## Packages

| Package | ID | Version | Category | Firmware |
| --- | --- | --- | --- | --- |
| **NAC DOOM** | `nac_doom` | `1.1.0` | `app` | `44.07.33.32` |
| **NAC System Info** | `nac_sysinfo` | `1.1.0` | `utility` | `44.07.33.32` |
| **Croatian Radio Logos** | `hr_radio_logos` | `1.0.1` | `audio` | `21.08.90.52` – `44.07.33.32` |

- **[NAC DOOM](https://github.com/rootedetc/doom-psa-nac)** — playable DOOM inside PSA NAC with native QtQuick touch controls, USB gamepad support, and flash-safe tmpfs rendering. See the [official NAC DOOM repository](https://github.com/rootedetc/doom-psa-nac) for source and project details. No commercial WADs (`doom.wad` / `doom2.wad`) or copyrighted Peugeot stock QML files are bundled. Supply your own authorized IWAD (`doom1.wad` or `freedoom1.wad`) in `/opt/nac-doom/wad/`, and a trusted parking check executable at `/opt/nac-doom/system/is-parked` when `parked_only` is enabled.
- **NAC System Info** — an on-demand shell utility that prints uptime and optional system details. The sample interval setting demonstrates a slider without starting a background service.
- **[Croatian Radio Logos](https://github.com/rootedetc/psa-nac-croatian-radio-logos)** — 138 Croatian FM radio station logos (RDS PI codes, 276 standardized 256×256 PNG and TGA tiles) installed to `stationLogos/HRV` without overwriting factory files.

## Publishing your own source

This demo source is a working example you can copy. See the documentation in [`rootedetc/Nactopus`](https://github.com/rootedetc/Nactopus/tree/main/docs):

- [Hosting and publishing a repository](https://github.com/rootedetc/Nactopus/blob/main/docs/HOSTING_A_REPO.md) — GitHub Actions workflow and release publishing
- [Creating packages](https://github.com/rootedetc/Nactopus/blob/main/docs/CREATING_PACKAGES.md) — creating, validating, and packing packages
- [Package specification](https://github.com/rootedetc/Nactopus/blob/main/docs/PACKAGE_SPEC.md) — manifest and catalog format
- [Sources guide](https://github.com/rootedetc/Nactopus/blob/main/docs/SOURCES.md) — adding sources, optional signing, and Discover submission
