# Publish your own Nactopus source

The Nactopus Demo Source is a working example of a Nactopus package source. You can copy its layout or publish your own repository from scratch.

Nactopus supports two publishing styles:

- **Release catalog (recommended):** a reusable GitHub Action builds and publishes `nactopus.json` plus package archives as GitHub Release assets. No signing key is required; repository signing is optional.
- **Raw `index.json` feed (legacy, used by this demo):** `index.json` and `packages/*.tar.gz` are served directly from the `main` branch and checked by a GitHub Actions validation workflow.

For the complete package and source specifications, see the Nactopus documentation:

- [Creating packages](https://github.com/rootedetc/Nactopus/blob/main/docs/CREATING_PACKAGES.md)
- [Hosting and publishing a repository](https://github.com/rootedetc/Nactopus/blob/main/docs/HOSTING_A_REPO.md)
- [Sources, keys and troubleshooting](https://github.com/rootedetc/Nactopus/blob/main/docs/SOURCES.md)

## 1. Create a package

Create a new package with the Nactopus SDK:

```sh
python3 tools/nactopus.py init hello --type utility
python3 tools/nactopus.py validate hello
python3 tools/nactopus.py build hello --out dist
python3 tools/nactopus.py test hello
```

A package directory contains `package.yml`, a `payload/` tree (including `payload/icon.png`) and the lifecycle hooks. Place all packages you want to publish in your GitHub repository, for example:

```text
my-nactopus-source/
├── .github/workflows/publish.yml
├── CHANGELOG.md
└── packages/
    └── hello/
        ├── package.yml
        └── payload/
            ├── icon.png
            └── ...
```

Keep the complete package snapshot in every release. Unchanged packages must still be listed in the publish workflow's `packages` array.

## 2. Add a publish workflow

Create `CHANGELOG.md` with the release tag and package sections:

```md
## v0.1.0

### hello 1.0.0

- First release.
```

Create `.github/workflows/publish.yml`. Replace `<NACTOPUS_COMMIT_SHA>` with the full 40-character commit SHA of the reviewed `rootedetc/Nactopus` repository, and replace the `packages` array with your complete package snapshot:

```yaml
name: Publish Nactopus Packages

on:
  push:
    tags:
      - "v*"
  workflow_dispatch:
    inputs:
      dry_run:
        description: Build and verify locally without touching GitHub
        type: boolean
        default: true

permissions:
  contents: read

jobs:
  dry-run:
    if: github.event_name == 'workflow_dispatch'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683
        with:
          ref: ${{ github.ref }}
          fetch-depth: 0
      - name: Verify tag checkout
        run: |
          set -euo pipefail
          test "$(git rev-parse HEAD)" = "$(git rev-parse "refs/tags/${GITHUB_REF_NAME}^{commit}")"
      - uses: rootedetc/Nactopus@<NACTOPUS_COMMIT_SHA>
        with:
          packages: '["packages/hello"]'
          tag: ${{ github.ref_name }}
          changelog: CHANGELOG.md
          dry_run: 'true'

  publish:
    if: github.event_name == 'push'
    environment: release
    runs-on: ubuntu-latest
    permissions:
      contents: write
    concurrency:
      group: nactopus-publish-${{ github.repository }}
      cancel-in-progress: false
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683
        with:
          ref: ${{ github.ref }}
          fetch-depth: 0
      - name: Verify tag checkout
        run: |
          set -euo pipefail
          test "$(git rev-parse HEAD)" = "$(git rev-parse "refs/tags/${GITHUB_REF_NAME}^{commit}")"
      - name: Publish Nactopus release
        id: publish
        uses: rootedetc/Nactopus@<NACTOPUS_COMMIT_SHA>
        with:
          packages: '["packages/hello"]'
          tag: ${{ github.ref_name }}
          changelog: CHANGELOG.md
          dry_run: 'false'
          initial_release: 'true' # set to false after the first release
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
          NACTOPUS_SIGNING_KEY_PEM: ${{ secrets.NACTOPUS_SIGNING_KEY_PEM }}
```

Configure a protected GitHub environment named `release`. Grant `contents: write` only to that publishing job. The `NACTOPUS_SIGNING_KEY_PEM` secret is optional: leave it unset to publish unsigned assets with `SHA256SUMS`, or set an RSA-3072 private key PEM to sign `nactopus.json`. Never commit private keys.

The action builds every package twice, verifies deterministic archives, uploads the release assets, and publishes the catalog as `nactopus.json`. Use `dry_run: 'false'` with `draft_only: 'true'` to upload and verify a retained draft without changing `latest`, or `release_published: 'true'` to attach to an existing published release without rewriting it.

Create a pull request and tag a release to publish:

```sh
git tag v0.1.0
git push origin v0.1.0
```

Use `initial_release: 'true'` only for the very first release of a new source.

## 3. Add validation (optional, recommended)

Copy [`.github/workflows/validate.yml`](.github/workflows/validate.yml) from this demo source if you publish a raw `index.json` feed. It verifies every archive's checksum, manifest and payload digest on every push and pull request. For SDK packages, add a validation step that runs:

```sh
python3 tools/nactopus.py validate packages/hello
```

## 4. Option A: publish with a release catalog (recommended)

After the first workflow run, your source catalog is available at:

```text
https://github.com/OWNER/REPO/releases/latest/download/nactopus.json
```

Users add your source in Nactopus:

1. Open **Applications › Nactopus › Sources › + Add Source**.
2. Enter `OWNER/REPO` or `https://github.com/OWNER/REPO`.
3. Review the preview (publisher, package count and signature status) and confirm.
4. If the source is signed, compare the displayed key fingerprint through an independent channel before approving it.

From a PC over SSH, the equivalent command is:

```sh
python3 tools/deploy.py source add https://github.com/OWNER/REPO
```

Unsigned catalogs are still usable, but are labeled accordingly; signing is optional and only authenticates the publisher.

## 5. Option B: publish a raw `index.json` feed

This demo source uses the legacy raw feed layout:

```text
repo/
├── index.json
├── packages/
│   ├── hello-1.0.0.tar.gz
│   └── ...
├── src/
│   └── hello/
│       └── manifest.json
└── .github/workflows/validate.yml
```

1. Fork or copy this repository.
2. Update `repo.name`, `repo.description`, `repo.maintainer` and `repo.url` in `index.json` to your own repository.
3. Put your package source directory under `src/` (legacy direct-manifest format) or use the SDK and pack it into `packages/`.
4. Pack each package and update the catalog in one step:

```sh
python3 tools/pack_pkg.py src/hello packages/hello-1.0.0.tar.gz \
  --update-index index.json \
  --url https://raw.githubusercontent.com/OWNER/REPO/main/packages/hello-1.0.0.tar.gz
```

5. Commit and push `index.json` and the new archive under `packages/` together.

Nactopus reads the live catalog directly:

```text
https://raw.githubusercontent.com/OWNER/REPO/main/index.json
```

Add it in **Sources › + Add Source** using the explicit raw `index.json` URL, or from SSH:

```sh
python3 tools/deploy.py source add https://raw.githubusercontent.com/OWNER/REPO/main/index.json
```

Keep existing archive URLs available for cached indexes, and bump a package version whenever its archive bytes change. Never replace a signed catalog with an unsigned one.
