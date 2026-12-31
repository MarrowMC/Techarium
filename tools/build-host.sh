#!/usr/bin/env bash
# Compile the pinned Marrow tool, native runtime and bootstrap jars only.
set -euo pipefail
source "$(dirname "$0")/env.sh"
ensure_tools
if [[ ! -d "$MARROW_SDK" ]]; then
    git clone --quiet --depth 1 --branch v0.3.25 https://github.com/MarrowMC/marrow.git "$MARROW_SDK"
fi
if [[ ! -f "$ECHO_SRC/marrow.blood" && "$ECHO_SRC" == "$ROOT/.toolchain/echo/packages/echo" ]]; then
    git clone --quiet --depth 1 --branch main https://github.com/MarrowMC/echo.git "$ROOT/.toolchain/echo"
fi
cd "$MARROW_SDK"
mkdir -p dist packages/runtime/build
DB="$ROOT/.toolchain/sdk-db"
"$MARROW_BLOOD" --no-color --db "$DB" build cli.main --opt=2 -o dist/marrow
"$MARROW_BLOOD" --no-color --db "$DB" build runtime --cdylib --opt=2 -o packages/runtime/build/libmarrow.so
MARROW_MC264_CP="$("$TECHARIUM_TOOLS" mc-classpath "$MARROW_PRISM_DIR")"
export MARROW_MC264_CP
# Upstream v0.3.25 puts the host suite immediately after the two jar targets.
# Stop at that documented section so packaging never executes a test implicitly.
cd host/src
grep -q '^# 4\. Compile all hostcore test suites' build-core.sh
awk '/^# 4\. Compile all hostcore test suites/{exit} {print}' build-core.sh | bash -s
