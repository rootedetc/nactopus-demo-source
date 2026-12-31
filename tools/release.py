"""Build a self-contained GitHub release from the Nactopus Demo Repository feed."""
import argparse
import hashlib
import json
from pathlib import Path
import re

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("tag", help="Release tag, e.g. v0.1.0")
tag = parser.parse_args().tag
if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
    parser.error("Expected vX.Y.Z")

root = Path(__file__).resolve().parents[1]
catalog = json.loads((root / "index.json").read_text())
base = f"https://github.com/rootedetc/nactopus-official-repo/releases/download/{tag}"
assets = {}
for package in catalog["packages"]:
    name = f"{package['id']}-{package['version']}.tar.gz"
    if not re.fullmatch(r"[a-z][a-z0-9_]*-[0-9]+\.[0-9]+\.[0-9]+\.tar\.gz", name) or name in assets:
        raise SystemExit(f"Invalid or duplicate archive name {name}")
    data = (root / "packages" / name).read_bytes()
    if hashlib.sha256(data).hexdigest() != package["sha256"]:
        raise SystemExit(f"Archive checksum mismatch for {name}")
    assets[name] = data
    package["url"] = f"{base}/{name}"

catalog["repo"]["url"] = f"{base}/nactopus.json"
assets["nactopus.json"] = (json.dumps(catalog, indent=2, ensure_ascii=False) + "\n").encode()
assets["SHA256SUMS"] = "".join(
    f"{hashlib.sha256(data).hexdigest()}  {name}\n" for name, data in sorted(assets.items())
).encode()
out = root / "dist" / tag
out.mkdir(parents=True, exist_ok=False)
for name, data in assets.items():
    (out / name).write_bytes(data)
print(out)
