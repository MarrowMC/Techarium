# Source from a build script. Nothing here needs to modify a shared installation.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export ROOT
export MARROW_BLOOD="${MARROW_BLOOD:-$HOME/.blood/toolchains/v0.0.28/blood}"
export MARROW_SDK="${MARROW_SDK:-$ROOT/.toolchain/marrow}"
export MARROW_JDK25_HOME="${MARROW_JDK25_HOME:-$HOME/.local/share/jdks/temurin-25}"
export MARROW_PRISM_DIR="${MARROW_PRISM_DIR:-$(dirname "$ROOT")/marrow/.marrow/prism}"
export ECHO_SRC="${ECHO_SRC:-$ROOT/.toolchain/echo/packages/echo}"
export VESSEL_SRC="${VESSEL_SRC:-$ROOT/.toolchain/vessel}"
export TECHARIUM_TOOLS="$ROOT/.toolchain/techarium-tools"
export PATH="$(dirname "$MARROW_BLOOD"):$MARROW_JDK25_HOME/bin:$MARROW_SDK/dist:$PATH"
export TMPDIR="$ROOT/.toolchain/tmp"
export BLOOD_CACHE_DIR="${XDG_RUNTIME_DIR:-/tmp}/techarium-blood-$UID"
mkdir -p -m 700 "$BLOOD_CACHE_DIR"
mkdir -p "$TMPDIR" "$ROOT/work" "$ROOT/dist"

ensure_tools() {
    local need=0
    if [[ ! -x "$TECHARIUM_TOOLS" ]]; then
        need=1
    elif [[ "$ROOT/workspace.blood" -nt "$TECHARIUM_TOOLS" ]]; then
        need=1
    elif [[ -n "$(find "$ROOT/tools" -name '*.blood' -newer "$TECHARIUM_TOOLS" -print -quit 2>/dev/null)" ]]; then
        need=1
    fi
    if [[ "$need" == 1 ]]; then
        (cd "$ROOT" && "$MARROW_BLOOD" --no-color --db "$ROOT/.toolchain/tools-db" build cli.main --opt=2 -o "$TECHARIUM_TOOLS")
    fi
}
