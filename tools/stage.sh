#!/usr/bin/env bash
# Assemble a clean input directory. Each resource is produced by exactly one
# native Blood generator, in catalog order, before the native registry is emitted.
set -euo pipefail
source "$(dirname "$0")/env.sh"
cd "$ROOT"
ensure_tools
dest="$ROOT/build/mods"
if [[ ! -f "$ECHO_SRC/marrow.blood" ]]; then
    if [[ "$ECHO_SRC" == "$ROOT/.toolchain/echo/packages/echo" ]]; then
        git clone --quiet --depth 1 --branch main https://github.com/MarrowMC/echo.git "$ROOT/.toolchain/echo"
    else
        echo "Set ECHO_SRC to the packages/echo directory of Echo 0.4.0." >&2
        exit 2
    fi
fi
stage="$(mktemp -d "$TMPDIR/stage.XXXXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
mkdir -p "$stage/mods" "$ROOT/build"
if [[ "${WITH_VESSEL:-1}" == 1 ]]; then
    if [[ ! -d "$VESSEL_SRC" ]]; then
        git clone --quiet --depth 1 --branch v0.0.3 https://github.com/MarrowMC/vessel.git "$VESSEL_SRC"
    fi
    cp -a "$VESSEL_SRC/mods/." "$stage/mods/"
fi
cp -a "$ECHO_SRC" "$stage/mods/echo"
# In a Marrow stage each mod is the root of its own source package.
sed -i 's|packages/echo/marrow.blood|marrow.blood|' "$stage/mods/echo/package.blood"
target="$stage/mods/techarium"
cp -a mod "$target"
"$TECHARIUM_TOOLS" assemble --out "$target" "$@"
rm -rf -- "$target/assets/techarium/catalog/recipes"
# A technology host binds its trusted server-side writer at assembly.
# Selecting a pack layer alone always keeps the read-only physical boundary.
if [[ -n "${TECHARIUM_ADAPTER:-}" ]]; then
    cp -- "$TECHARIUM_ADAPTER" "$target/src/integration/installed.blood"
fi
# Publish a complete pack reference with the same defaults the game will load.
"$MARROW_BLOOD" --no-color --db "$ROOT/.toolchain/farm-db" build almanac.main -o "$ROOT/.toolchain/almanac"
(
    cd "$target/assets/techarium/catalog"
    "$ROOT/.toolchain/almanac" >"$stage/techarium-almanac.json"
)
"$TECHARIUM_TOOLS" farm-art --out "$target"
"$TECHARIUM_TOOLS" items --out "$target" --source "$ROOT/mod"
if [[ -f "$target/techarium-art.json" ]]; then
    mv "$target/techarium-art.json" "$ROOT/build/"
fi
rm -rf -- "$target/techarium-art-overrides" "$target/techarium-block-overrides"
"$TECHARIUM_TOOLS" farmer-art --out "$target"
"$TECHARIUM_TOOLS" ui-art --out "$target"
"$TECHARIUM_TOOLS" registry --out "$target" --root "$ROOT"
mv "$stage/techarium-almanac.json" "$target/techarium-pack.json" "$target/techarium-quests.json" "$ROOT/build/"
mv "$target/techarium-items.json" "$ROOT/build/"
rm -rf -- "$dest"
mv "$stage/mods" "$dest"
