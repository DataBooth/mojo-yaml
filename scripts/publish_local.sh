#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHANNEL="${ROOT}/.tmp-forge-channel"
PROJECT="${ROOT}/.tmp-consumer"
rm -rf "${CHANNEL}" "${PROJECT}"
mkdir -p "${CHANNEL}" "${PROJECT}"
(cd "${ROOT}" && pixi publish --target-channel "file://${CHANNEL}")
cat > "${PROJECT}/pixi.toml" <<TOML
[workspace]
name = "mojo-yaml-consumer"
channels = ["file://${CHANNEL}", "https://conda.modular.com/max", "conda-forge"]
platforms = ["osx-arm64", "linux-64", "linux-aarch64"]
[dependencies]
mojo-yaml = "*"
mojo = ">=1.3.0,<1.4.0"
TOML
cat > "${PROJECT}/main.mojo" <<'MOJO'
from yaml import parse

def main() raises:
    var data = parse("name: mojo-yaml\nversion: \"0.10.0\"\n")
    print(data.get("name").as_string())
    print(data.get("version").as_string())
MOJO
(cd "${PROJECT}" && pixi install && pixi run mojo run main.mojo)
echo OK
