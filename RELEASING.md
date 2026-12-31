# Publishing the Nactopus Demo Repository catalog

This repository is the **Nactopus Demo Repository** (`rootedetc/nactopus-official-repo`), separate from **Nactopus** ([`rootedetc/Nactopus`](https://github.com/rootedetc/Nactopus)), the official built-in source that delivers automatic self-updates to Nactopus itself and cannot be removed by users. This repository only holds showcase/demo packages (`nac_doom`, `nac_sysinfo`), never core or critical Nactopus dependencies, and demonstrates how a clean Nactopus repository and GitHub publishing workflow are structured. Users can disable or remove this source in Sources.

Nactopus reads this source's [live index](https://raw.githubusercontent.com/rootedetc/nactopus-official-repo/main/index.json) directly. Pushing the index and its referenced archives together to main updates the store. Keep old archive URLs available for cached indexes and bump the package version whenever archive bytes change.

## Create a GitHub snapshot

From a clean checkout of the published main commit, choose an unused tag and run the following commands. The build creates a new directory and refuses to overwrite an existing one.

```sh
tag=v0.1.0
python3 tools/release.py "$tag"
(cd "dist/$tag" && shasum -a 256 -c SHA256SUMS)
gh release create "$tag" --target "$(git rev-parse HEAD)" --title "Nactopus Demo Repository $tag" --generate-notes "dist/$tag"/*
```

Add `--draft` to the last command to keep a snapshot private for review. The snapshot contains an unsigned catalog, the package archives and SHA-256 checksums. No publisher key or external build action is required. GitHub requires repository write access to upload releases.

Never replace a pinned catalog with an unsigned one.
