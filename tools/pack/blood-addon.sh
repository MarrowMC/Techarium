#!/usr/bin/env bash
# Compile a trusted crop contribution against the same farm package as the game.
set -euo pipefail
if [[ $# != 2 || $1 != *.blood || $2 != *.json ]]; then
    echo "Usage: bash tools/pack/blood-addon.sh SOURCE.blood OUTPUT.json" >&2
    exit 2
fi
if [[ ! -f $1 || -d $2 || $1 -ef $2 ]]; then
    echo "Expected a Blood source file and a separate JSON destination." >&2
    exit 2
fi
source "$(dirname "$0")/../env.sh"
if [[ ! -x "$MARROW_BLOOD" ]]; then
    echo "Blood v0.0.28 required. Set MARROW_BLOOD to the compiler executable." >&2
    exit 2
fi

stage="$(mktemp -d "$TMPDIR/author.XXXXXXXX")"
pending=""
trap 'rm -rf -- "$stage"; if [[ -n "$pending" ]]; then rm -f -- "$pending"; fi' EXIT
cp -a "$ROOT/tools/pack/author/"{workspace.blood,addon,author} "$ROOT/mod/farm" "$stage/"
cp -- "$1" "$stage/addon/crop.blood"
(
    cd "$stage"
    "$MARROW_BLOOD" --no-color --db "$stage/db" build author.main -o "$stage/exporter"
)

# Rename on the destination filesystem so an invalid contribution leaves a
# previous working layer intact, even when the compiler uses another volume.
dir="$(dirname -- "$2")"
mkdir -p -- "$dir"
pending="$(mktemp "$dir/.techarium-crops.XXXXXXXX")"
"$stage/exporter" > "$pending"
mv -fT -- "$pending" "$2"
pending=""
