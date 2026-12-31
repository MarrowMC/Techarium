#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
cd "$ROOT"
if [[ ! -x "$MARROW_SDK/dist/marrow" ]]; then bash tools/build-host.sh; fi
bash tools/stage.sh "$@"
name="${ARTIFACT:-techarium}"
marrow fuse --sdk "$MARROW_SDK" --compile --mc 26.4.1 --release --opt=2 \
    --db "$ROOT/.toolchain/fuse-db" --lock "$ROOT/build/marrow.lock" \
    --dispatch "$ROOT/build/dispatch.blood" --timings "$ROOT/build/mods" -o "$ROOT/dist/$name.clot"
marrow inspect "$ROOT/dist/$name.clot" --content --json >"$ROOT/dist/$name.json"
(cd dist && sha256sum "$name.clot" >"$name.sha256")
