#!/usr/bin/env bash
# Builds this plugin's zip, <id>-<version>.zip, from the omicore pinned in core/, and checks it
# against solidcraft-workshop.json: the same id and version.
# Needs what core/build.sh needs: Rust with the wasm32-unknown-unknown target, wasm-tools and
# Python 3. With solidcraft-cli on the PATH (or SOLIDCRAFT_CLI set to it) the package is also
# checked in SolidCraft, and `./build.sh --test` runs the plugin's host tests there.
set -euo pipefail
cd "$(dirname "$0")"

MODE="${1:-}"
case "$MODE" in
    ""|--test) ;;
    *) echo "usage: ./build.sh [--test]" >&2; exit 2 ;;
esac

[ -f core/build.sh ] || git submodule update --init core

# A Python that runs: on Windows `python3` may be the Microsoft Store's placeholder.
PY=""
for candidate in python3 python py; do
    if command -v "$candidate" >/dev/null 2>&1 && "$candidate" -c "import sys; sys.exit(sys.version_info < (3, 8))" >/dev/null 2>&1; then
        PY="$candidate"
        break
    fi
done
[ -n "$PY" ] || { echo "build.sh needs Python 3.8 or later" >&2; exit 1; }

meta() { "$PY" -c "import json, sys; print(json.load(open('solidcraft-workshop.json', encoding='utf-8'))[sys.argv[1]])" "$1"; }
ID=$(meta id)
VERSION=$(meta version)
CORE=$(git -C core rev-parse --short HEAD)

rm -f "$ID"-*.zip
if [ -d "core/plugins/$ID" ]; then
    # omicore as a workspace: a crate for each plugin under plugins/.
    core/build.sh --plugin "$ID" --out "$PWD" $MODE
elif [ "$ID" = omigears ] && [ -f core/src/lib.rs ]; then
    # omicore before the workspace: its root crate is OmiGears.
    (cd core && ./build.sh $MODE)
    mv core/"$ID"-*.zip .
else
    echo "omicore $CORE has no $ID yet: see https://github.com/omigamedev/omicore/milestones" >&2
    exit 3
fi

"$PY" - "$ID" "$VERSION" "$CORE" <<'PY'
import glob, json, sys, zipfile
plugin_id, version, core = sys.argv[1:]
zips = sorted(glob.glob(f"{plugin_id}-*.zip"))
if zips != [f"{plugin_id}-{version}.zip"]:
    sys.exit(f"omicore {core} built {', '.join(zips) or 'nothing'}, but solidcraft-workshop.json says {plugin_id} {version}")
with zipfile.ZipFile(zips[0]) as z:
    manifest = json.loads(z.read(f"{plugin_id}-{version}/plugin.json"))
if (manifest["id"], manifest["version"]) != (plugin_id, version):
    sys.exit(f"the package's plugin.json is {manifest['id']} {manifest['version']}, solidcraft-workshop.json says {plugin_id} {version}")
print(f"built {zips[0]} from omicore {core}")
PY
