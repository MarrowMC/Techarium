# Techarium

Techarium is a farming mod for Minecraft Java 26.4.1, written in Blood for Marrow 0.3.25. Claim a physical plot, mark rows for mixed crops, add water and shelter for field bonuses, and hand routine picking to a Farmer robot.

The compiled build in `dist/` ships Iteration 1, Wave 2 orchards, configurable agronomy with named crop strains, the World Culinary expansion, and Wave 3 Living Estate. It packs 102 active crops across 8 habits, 19 farm blocks, 10 kitchen stations, and 734 recipes across 12 cuisines. Livestock troughs, pond fisheries, nursery grafting, custom sandwiches, dietary nutrition, the Linen and Copper Farmer, and native Marrow UI also ship. See [Gameplay Guide](docs/gameplay.md) for the active scope and deferred waves.

## Documentation map

The table below lists each guide in this repository and what it covers.

| Guide | What it covers |
| --- | --- |
| [Install Techarium](docs/install.md) | Prism Launcher setup, Marrow 0.3.25 install, dedicated server launch, and source builds. |
| [Gameplay Guide](docs/gameplay.md) | Plots, 102 active crops across 8 habits, 22 orchard trees, living estate care, named strains, Farmers, 10-station world kitchen, custom sandwiches, and diet log. |
| [Base Art and UI Spec](docs/design-base.md) | Locked palette, items, blocks, Linen and Copper Farmer rig, Marrow UI atlas, and anti-slop rules. |
| [Modpack and Addon API](docs/modpack-api.md) | Zero-code JSON packs, one-call Blood addons, custom trees, rule toggles, cultivars, and climate hooks. |
| [Roadmap and Later Waves](docs/roadmap.md) | Shipped Iteration 1 through Wave 3 Living Estate, plus planned Wave 4 specialty crops and indoor care. |
| [Miniaturization Protocol](docs/miniaturization.md) | Opt-in custody transfer, single-writer intent journal, paid simulation ops, and Heliograph host callbacks. |
| [Architecture Map](ARCHITECTURE.md) | Module map, data flows, state owners, and laws. No install steps. |
| [Farm Commands](docs/commands.md) | Chat commands for plots, Field Desk tabs, Farmers, kitchen orders, inventory receipts, and retirement. |
| [Performance Ledger](docs/perf-ledger.md) | Measured `perf.py` experiments, cache verdicts, and worker-scaling ceilings for Techarium. |

## Quick start in game

Install a prebuilt archive or build from source by following [Install Techarium](docs/install.md).

1. Launch Minecraft 26.4.1 with Marrow 0.3.25, Echo 0.4.0, and Techarium.
2. Open a Creative world and run `/techarium example` on flat ground to build Sunfield.
3. Press `G` to open the Field Almanac and `K` while standing inside a plot to open the Field Desk.
4. Right-click ripe crops by hand, or buy extra starts at the Seed Market with 4 wheat or 1 emerald.

Verified screenshots and receipts from the live headless Minecraft 26.4.1 visit live in [proof/README.md](proof/README.md) and [proof/index.html](proof/index.html).

## Build from source

Source builds require Blood 0.0.30, Marrow 0.3.25, Echo 0.4.0, JDK 25, and a populated Prism 26.4.1 library. All build, art, verification, release, and proof tooling is pure Blood. Set `ECHO_SRC` and `MARROW_PRISM_DIR` if your checkouts live outside the defaults in [tools/env.sh](tools/env.sh).

```bash
source tools/env.sh
bash tools/check.sh --stage --source --strict
bash tools/build.sh
.toolchain/techarium-tools distribute --native --layers
```

Set `WITH_VESSEL=0` to build without Vessel. Pass one or more `--pack <path>` flags to `tools/stage.sh` or `tools/build.sh` to merge modpack layers. See [work/dgx-spark-run-log.md](work/dgx-spark-run-log.md) for the reproducible Spark build and headless test commands.

## Repository layout

The codebase separates pure farm simulation from the Marrow host adapter and single-source asset generators. Both Blood packages form strict zero-cycle layered graphs.

- [mod/farm/src/](mod/farm/src/): Pure Blood logic for crops, plots, care, Farmers, kitchen recipes, and transfer contracts with no world capabilities.
- [mod/src/](mod/src/): Layered Marrow host adapter (`ui/`, `protocol/`, `markers/`, `farmer_art/`, `climate/`, `dispatch/`, `world/`, `hands/`, `guide/`, `client/`, `server/`, `integration/`, `hooks.blood`).
- [mod/assets/techarium/catalog/](mod/assets/techarium/catalog/): Source JSON catalogs for crops, recipes, and default rules.
- [tools/](tools/): Pure Blood staging, shared survival catalog (`tools/catalog/`), pack assembly, Blood addon compilation, canonical art, palette, contract, UI, and Farmer generators, registration, verification, release packaging, headless proof, and showcase packages. [tools/env.sh](tools/env.sh) builds the unified [`.toolchain/techarium-tools`](.toolchain/) binary that runs every step.
- [design/base/](design/base/): Visual showcase renders in [`design/base/renders/`](design/base/renders/) backed directly by [`tools/showcase/`](tools/showcase/).
- [examples/](examples/): Ready-to-build JSON and Blood extension packs for orchards, agronomy, cultivars, expert rules, and external providers.

## Credits

The Farmer model adapts AdityaVG13's RoboRails artwork from GTRobots under its MIT license in [mod/assets/techarium/data/LICENSE](mod/assets/techarium/data/LICENSE). Keep the Marrow, Echo, GTRobots, and optional Vessel license files alongside any redistributed package.
