#!/usr/bin/env bash
# Fast deterministic repository guardrail: docs, assets, optional staging and Blood check.
set -euo pipefail
source "$(dirname "$0")/env.sh"
cd "$ROOT"
ensure_tools

stage=0
source_check=0
strict=0
for arg in "$@"; do
    case "$arg" in
        --stage) stage=1 ;;
        --source) source_check=1 ;;
        --strict) strict=1 ;;
        *) echo "Usage: bash tools/check.sh [--stage] [--source] [--strict]" >&2; exit 2 ;;
    esac
done

"$TECHARIUM_TOOLS" check-docs --root "$ROOT" --require-no-py
if [[ "$stage" == 1 ]]; then
    bash tools/stage.sh
fi
asset_args=()
if [[ "$strict" == 1 ]]; then
    asset_args+=(--strict)
fi
"$TECHARIUM_TOOLS" check-assets "${asset_args[@]}"
if [[ "$source_check" == 1 ]]; then
    bash tools/check-source.sh
fi
