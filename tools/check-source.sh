#!/usr/bin/env bash
# Type-check the same source together with the SDK without loading a game.
set -euo pipefail
source "$(dirname "$0")/env.sh"
stage="$ROOT/.toolchain/source"
mkdir -p "$stage/packages"
if [[ ! -f "$stage/workspace.blood" ]]; then
    cp -a "$MARROW_SDK/packages/." "$stage/packages/"
    cp -a "$MARROW_SDK/kits" "$stage/"
    sed -n '1,2p; /"packages\//p' "$MARROW_SDK/workspace.blood" > "$stage/workspace.blood"
    printf '        "kits/vanilla", "kits/studio", "packages/echo", "mod/farm", "mod"\n    ]\n    toolchain: "0.0.26"\n}\n' >> "$stage/workspace.blood"
fi
# Rebuild the small changing portion of the disposable staging tree.
rm -rf "$stage/mod" "$stage/packages/echo"
cp -a "$ECHO_SRC" "$stage/packages/echo"
cp -a "$ROOT/mod" "$stage/mod"
sed -i 's|"marrow.blood"|"mod/marrow.blood"|' "$stage/mod/package.blood"
if [[ -f "$ROOT/build/mods/techarium/src/registration.blood" ]]; then
    cp "$ROOT/build/mods/techarium/src/registration.blood" "$stage/mod/src/"
fi
cd "$stage"
"$MARROW_BLOOD" --all-errors --no-color --db "$ROOT/.toolchain/check-db" check mod
