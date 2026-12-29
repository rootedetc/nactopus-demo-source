# Official Nactopus Repository

The first and **official verified** Homebrew package repository (source) for [Nactopus](https://github.com/rootedetc/Nactopus) on PSA NAC Wave 3/4 head units.

Maintainer: `rootedetc`

## Pre-configured in Nactopus

This repository is pre-installed as the verified official source inside Nactopus (`official: true`, `verified: true`). It is displayed as **VERIFIED OFFICIAL** in the Nactopus source manager and cannot be removed or hijacked by third-party sources.

Source URL:

```text
https://raw.githubusercontent.com/rootedetc/nactopus-official-repo/main/index.json
```

(Or GitHub shorthand: `https://github.com/rootedetc/nactopus-official-repo`)

## Available Official Packages

| Package | ID | Version | Category | Firmware | Upstream |
| --- | --- | --- | --- | --- | --- |
| **NAC DOOM** | `nac_doom` | `1.1.0` | `app` | `44.07.33.32` | [rootedetc/doom-psa-nac](https://github.com/rootedetc/doom-psa-nac) |

> **Note (`nac_doom`):** No commercial WADs (`doom.wad` / `doom2.wad`) or copyrighted Peugeot stock QML files are bundled. Supply your own authorized IWAD (`doom1.wad` or `freedoom1.wad`) in `/opt/nac-doom/wad/` and a trusted parking check executable at `/opt/nac-doom/system/is-parked` when `parked_only` is enabled.

## Repository layout

```text
nactopus-official-repo/
├── index.json                  # Official catalog (schema_version: 1)
├── icons/                      # Hosted PNG icons referenced by icon_url
├── packages/                   # Packed .tar.gz release archives
├── src/                        # Package source trees
└── .github/workflows/
    └── validate.yml            # CI catalog validator
```

## Publishing an official package

1. Scaffold a package using [Nactopus](https://github.com/rootedetc/Nactopus)'s framework tool:

   ```sh
   python3 /path/to/Nactopus/tools/init_pkg.py my_tweak src/my_tweak --kind tweak --name "My Tweak"
   ```

2. Pack the release archive and update `index.json`:

   ```sh
   python3 /path/to/Nactopus/tools/pack_pkg.py src/my_tweak packages/my_tweak-1.0.0.tar.gz \
     --update-index index.json \
     --url https://raw.githubusercontent.com/rootedetc/nactopus-official-repo/main/packages/my_tweak-1.0.0.tar.gz
   ```

3. Commit and push both `packages/my_tweak-1.0.0.tar.gz` and `index.json`. GitHub Actions (`validate.yml`) automatically verifies the catalog schema, unique IDs, and digests.

## Optional OpenSSL signing

To publish a detached catalog signature alongside `index.json`:

```sh
openssl dgst -sha256 -sign repo-private.pem -out index.json.sig index.json
```

Keep the private key out of git. Nactopus verifies `index.json.sig` whenever `/opt/nactopus/etc/keys/official.pub` (or `/opt/nactopus/etc/publisher.pub`) is present.
