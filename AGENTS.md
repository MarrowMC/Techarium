# Techarium

For work that benefits from subagents, use **Muse Code** with **Muse Spark 1.3** at **xhigh** reasoning. In T3 the provider is `muse`, the model is `muse-spark-1.3` and the option is `reasoningEffort=xhigh`. If unavailable, tell the user before using a different provider.

Keep compilation and the headless Minecraft visit with one driver on the Spark. See [work/dgx-spark-run-log.md](work/dgx-spark-run-log.md) for the reproducible commands. The photo album in `proof/` contains original game frames tied to the pack loaded for that visit.

Mixed planting works on the first plot. Base progression rewards the field and its working infrastructure. Keep individual seed traits, climate providers and expert progression optional for other mods and packs.

- **Architecture map**: read [ARCHITECTURE.md](ARCHITECTURE.md) for entry points, pipeline, modules, state, and laws.

## Navigation

- **Art, models, Farmer, or UI edits**: follow [docs/design-base.md](docs/design-base.md). Edit canonical generators in `tools/kit/` (`palette.blood`, `contracts.blood`), `tools/farm_art/`, `tools/items/`, `tools/farmer_art/`, `tools/ui_art/`, and keep `design/base/renders/` as a showcase built by `tools/showcase/`. Keep vanilla items and vanilla crop art untouched. Never put Techarium version numbers in code or paths (external toolchain pins stay pinned).
- **Wave scope and deferred features**: check [docs/gameplay.md](docs/gameplay.md) for the active scope (102 crops across 8 habits including 22 orchard trees, 16 farm blocks, 10 active kitchen stations, 732 recipes across 12 cuisines, custom sandwiches, named strains, `rules.agronomy`, and `rules.diet`) and [docs/roadmap.md](docs/roadmap.md) for Waves 3 to 4 (estate, grafting, specialty, climate). Miniaturization protocol lives in [docs/miniaturization.md](docs/miniaturization.md).
- **Modpack and Blood addon API**: read [docs/modpack-api.md](docs/modpack-api.md) before changing catalog schemas, `tools/pack/`, or `examples/`.
- **Build and packaging coupling**: staging order in `tools/stage.sh` is `assemble` -> `almanac` -> `farm-art` -> `items` -> `farmer-art` -> `ui-art` -> `registry` on `.toolchain/techarium-tools`. `distribute` packages `docs/install.md` as `INSTALL.md`. `bundle` enumerates root files explicitly.

## Verification

Run `bash tools/check.sh` after doc or asset edits, and `bash tools/check.sh --stage --source --strict` after staging, art, or Blood source changes. Do not ship changes with failing checks.
