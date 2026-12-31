# Techarium on DGX Spark

Reproducible build, verification, and headless Minecraft 26.4.1 visit commands for the DGX Spark workstation (`/data/projects/fun/Techarium`). Keep compilation and the headless Minecraft visit with one driver on the Spark, never in parallel.

## Toolchain setup (one-time)

The host build compiles Blood `0.0.28`, Marrow `v0.3.25`, Echo `main`, Vessel `v0.0.3`, and Java 25 bridge jars against the local Prism 26.4.1 installation.

```bash
git clone --quiet --depth 1 --branch v0.3.25 https://github.com/MarrowMC/marrow.git .toolchain/marrow
git clone --quiet --depth 1 --branch main https://github.com/MarrowMC/echo.git .toolchain/echo
git clone --quiet --depth 1 --branch v0.0.3 https://github.com/MarrowMC/vessel.git .toolchain/vessel
nice -n 10 taskset -c 0-5 bash tools/build-host.sh
```

`tools/env.sh` selects the local SDK, Blood compiler, JDK 25, Prism 26.4.1 library, and a private `$XDG_RUNTIME_DIR/techarium-blood-$UID` compiler cache.

## Standard verification and release build

Run the full strict staging, asset, documentation, and Blood typecheck gate before building the native `.clot` image and release archives.

```bash
source tools/env.sh
nice -n 10 taskset -c 0-3 blood check
nice -n 10 taskset -c 0-3 bash tools/check.sh --stage --source --strict
nice -n 10 taskset -c 0-5 bash tools/build.sh
nice -n 10 taskset -c 0-5 .toolchain/techarium-tools distribute --native --layers
```

Verify example modpacks and Blood addons against the same staging and source checks:

```bash
source tools/env.sh
bash tools/stage.sh --pack examples/orchard && bash tools/check-source.sh
bash tools/stage.sh --pack examples/agronomy && bash tools/check-source.sh
bash tools/stage.sh --pack examples/expert && bash tools/check-source.sh
bash tools/pack/blood-addon.sh examples/blood-orchard/crop.blood build/example/crops.json
bash tools/stage.sh --pack build/example/crops.json && bash tools/check-source.sh
```

Verify the UI showcase and contrast/alignment audit:

```bash
source tools/env.sh
.toolchain/techarium-tools showcase --out design/base/renders
```

## Headless Minecraft 26.4.1 visit and offline album

Run one scripted headless visit against `dist/techarium.clot` into an empty output directory (for example `proof/`), extract the session log and module inspection, and generate the SHA-256-verified offline album with `.toolchain/techarium-tools proof-album`.

```bash
source tools/env.sh
nice -n 10 taskset -c 0-7 .toolchain/techarium-tools proof-run --out proof

game_root=$(sed -n '1s/^Private game root: //p' proof/driver.log)
rg -I '\[Marrow/techarium |Can.t keep up!|Stopping server$|Saving chunks for level .*minecraft:overworld' \
  "$game_root"/opencode/marrow-e2e-*/logs/latest.log > proof/session.log
cp dist/techarium.json proof/marrow-inspect.json
.toolchain/techarium-tools proof-album proof
```

## Latest verified Wave 3 Living Estate build (2026-12-31 UTC)

- **Compiled image**: `dist/techarium.clot` (`7,404,160 B`, SHA-256 `b1f7954db8e699f49d416f5b2ca28079dc990d8064863147c3d7a5df6a20108d`, Blood `0.0.28`, Marrow `0.3.25`, Echo `0.4.0`, Vessel `0.0.3`, 13 modules, 4,783 assets, 1,421 content entries, 226 crafting recipes, 1,874 models, 4,734 localization entries).
- **Asset and doc checks**: `bash tools/check.sh --stage --source --strict` passed with 0 errors and 0 warnings (`1,457` textures, `1,415` models, `459` blockstates, `farmer.bin` 21 parts / 944 quads / 188,772 bytes, `almanac.png` 256x256 RGBA).
- **Headless visit (`proof/`)**: 71/71 driver checks passed (`relaunch=false`, exit code `0`, `clean_exit: true`), tick `5,097`, frame `15,250`, 0 traps, 0 quarantines, 0 dropped commands, 0 busy-refusal retries. Live actions verified Wave 3 Living Estate (`techarium:trough`, `techarium:fishery`, `techarium:nursery`, `techarium:apiary` honey bottling, `techarium:animal_feed`, `techarium:fish_feed`, `/techarium estate`, all four live block status cards, all five pantry payouts, and a Carrot x Potato graft planted with the Farm Wrench into `Selected Vigorous Carrot`). The same session also verified `techarium:wok`, `techarium:steamer`, a Crafting Table `Cooked Beef Mantou Sandwich` with dynamic tooltip, `/techarium diet`, standing orchards, and Seed Market paging. Open field (`1,203` ticks, `2` potatoes) advanced to Thriving farm (`802` ticks, `4` potatoes). Committed saves verified the 4-key `Ledger` (`schema`, `serial`, `plots`, `diets: 1`), `Sunfield` (16 rows, 95 sites, 1 Farmer, 0 pending), and `Plot 2` (3 rows, 5 sites, 0 pending).
- **Distribution checksums**: verify locally with `(cd dist && sha256sum -c techarium.sha256 techarium-linux-aarch64.zip.sha256 techarium-source.zip.sha256)` and assemble a portable handoff archive on demand via `.toolchain/techarium-tools bundle`.
