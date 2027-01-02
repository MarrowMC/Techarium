# Techarium Architecture Map

This file maps structure only. It names entry points, stages, modules, state owners, and laws. It carries no install steps and no proposal history. Every claim below was read from source.

## Purpose

Techarium is a Blood mod for Marrow that turns surveyed land into mixed-crop plots with worker Farmers and a working kitchen.

## Entry points and hooks

Marrow boots the mod through one manifest and three hook files, while one CLI and three shell drivers run every offline step.

| Area | Hook | Location |
| --- | --- | --- |
| Mod manifest | Declares caps, hooks, and the `/techarium` command | `mod/marrow.blood:11` |
| World load | Builds the Server from catalogs and the save | `mod/src/hooks.blood:5` |
| World save | Settles edits, then persists the session | `mod/src/hooks.blood:10` |
| Shutdown | Flushes the save and drops both states | `mod/src/hooks.blood:25` |
| Server tick | Advances the server and visits installations | `mod/src/hooks.blood:31` |
| Player join | Registers the visitor record | `mod/src/hooks.blood:39` |
| Player leave | Settles edits, then persists the session | `mod/src/hooks.blood:48` |
| Block place and break | Guards plots and crop pieces | `mod/src/hooks.blood:79` |
| Block tap | Gates the touch, then runs tap logic | `mod/src/hooks.blood:151` |
| Item use | Applies eat-finish diet, opens the guide, reroutes shears | `mod/src/hooks.blood:160` |
| Craft eval | Scores custom sandwich crafts | `mod/src/hooks.blood:207` |
| Chat command | Parses words, then runs the command | `mod/src/hooks.blood:214` |
| Client net and tick | Takes in reports, then steps client state | `mod/src/client/hooks.blood:64` |
| Client HUD and render | Draws the desk, guide, markers, and tracks | `mod/src/client/hooks.blood:158` |
| Item tooltip | Adds sandwich ingredient and nutrient lines | `mod/src/client/tooltip.blood:5` |
| CLI dispatch | Routes every tool subcommand | `tools/cli/main.blood:199` |
| Stage driver | Runs the seven generators in fixed order | `tools/stage.sh:31` |
| Check driver | Runs docs, assets, and optional source gates | `tools/check.sh:20` |
| Build driver | Stages the tree, then fuses the release | `tools/build.sh:8` |

## Build and staging pipeline

`tools/stage.sh` runs seven generators in fixed order, and `tools/build.sh` fuses the staged tree into `dist`.

1. `assemble` copies `mod` plus `--pack` layers into a clean stage tree (`tools/stage.sh:31`).
2. `almanac` builds the pack reference from the staged catalogs (`tools/stage.sh:39`).
3. `farm-art` bakes crop and block textures (`tools/stage.sh:44`).
4. `items` compiles item sprites from `mod` sources (`tools/stage.sh:45`).
5. `farmer-art` bakes the Farmer model and atlas (`tools/stage.sh:50`).
6. `ui-art` generates the interface atlas (`tools/stage.sh:51`).
7. `registry` binds Minecraft registry tables from the repo root (`tools/stage.sh:52`).
8. `marrow fuse` compiles the staged tree into `dist` (`tools/build.sh:8`).

Stage handoffs land in `build`. The art JSON moves up after `items` (`tools/stage.sh:47`), override dirs are deleted (`tools/stage.sh:49`), and pack JSON files move up last (`tools/stage.sh:53`). The recipe source dir never ships (`tools/stage.sh:32`). A trap deletes the scratch dir (`tools/stage.sh:18`).

## Package and module map

The tree splits into a pure farm package, a Marrow host adapter, fourteen tool packages, and one sample provider.

| Area | Path | Role |
| --- | --- | --- |
| Pure simulation root | `mod/farm/src/` | Owns all farm rules with zero Marrow imports |
| Blueprint plans | `mod/farm/src/blueprint/` | Example plot population plans |
| Crops | `mod/farm/src/crops/` | Crop definitions, cultivation, and agronomy |
| Estate | `mod/farm/src/estate/` | Livestock, fishery, apiary, and nursery grafting rules |
| Fleet | `mod/farm/src/fleet/` | Farmer targets, driving, and work orders |
| Kitchen | `mod/farm/src/kitchen/` | Recipes, cooking, diet, stock, and sandwiches |
| Layout | `mod/farm/src/layout/` | Plot coverage, spatial zones, ground, planting, and routes |
| Miniature | `mod/farm/src/miniature/` | Custody handoff snapshots and production |
| Plot | `mod/farm/src/plot/` | Ledger, Plot, Garden, rules, and field advance |
| Transfer | `mod/farm/src/transfer/` | Custody contracts and handoff effects |
| Server hooks | `mod/src/hooks.blood` | Lease guard and event fan-out |
| Client | `mod/src/client/` | Observations, guide, desk, HUD, and 3D tracks |
| Climate | `mod/src/climate/` | Season and weather provider queries |
| Dispatch | `mod/src/dispatch/` | Job routing for kitchen, pantry, and workers |
| Farmer art | `mod/src/farmer_art/` | Farmer pose, draw calls, and asset binding |
| Guide | `mod/src/guide/` | Field Almanac pages and navigation |
| Hands | `mod/src/hands/` | Inventory, menus, and receipts |
| Integration | `mod/src/integration/` | Host power, parcel, and adapter install |
| Markers | `mod/src/markers/` | Ground traces for plots and workers |
| Protocol | `mod/src/protocol/` | Field reports and desk page wire format |
| Server | `mod/src/server/` | Commands, estate status, taps, ticks, survey, and saves |
| UI | `mod/src/ui/` | Marrow UI kit and map palette |
| World | `mod/src/world/` | Block edits, survey, players, and settle logic |
| Almanac tool | `tools/almanac/` | Pack reference build from staged catalogs |
| Catalog tool | `tools/catalog/` | Survival catalog and guide scope checks |
| CLI | `tools/cli/` | Single techarium-tools binary front end |
| Farm art tool | `tools/farm_art/` | Crop and block texture generator |
| Farmer art tool | `tools/farmer_art/` | Farmer model and atlas baker |
| Items tool | `tools/items/` | Item sprite compiler and handbook |
| Kit | `tools/kit/` | Shared file, JSON, image, and zip helpers with staged writes and read_at readers |
| Pack tool | `tools/pack/` | Mod assembly and pack layer merge |
| Proof tool | `tools/proof/` | Headless visit driver and photo album |
| Registry tool | `tools/registry/` | Minecraft registry binding tables |
| Release tool | `tools/release/` | Distribute and bundle shippers |
| Showcase tool | `tools/showcase/` | Design render showcase builder |
| UI art tool | `tools/ui_art/` | Interface atlas generator |
| Verify tool | `tools/verify/` | Docs, asset, and Farmer binary checkers |
| Sample provider | `examples/miniature-provider/` | External custody provider sample |

## Runtime data flows

Four paths carry every player-visible effect: commands and taps, item use and craft evaluation, and client display.

A chat command enters at `mod/src/hooks.blood:214`, which parses the words and calls `do_command` at `mod/src/hooks.blood:188`. A block tap enters at `mod/src/hooks.blood:151`, passes the `handles` gate in `mod/src/server/interact.blood:27`, and reaches `tap` at `mod/src/server/interact.blood:204`. Live estate focus cards, right-click inspections, and `/techarium estate` format `ZoneMap` readings (`mod/farm/src/layout/enclosure.blood:424`) in `mod/src/server/estate.blood:113`, `mod/src/server/estate.blood:156`, and `mod/src/server/estate.blood:171`. Item use enters at `mod/src/hooks.blood:160`, applying eat-finish diet through `mod/src/server/diet.blood:45`, opening the guide, or rerouting shear taps. Craft evaluation at `mod/src/hooks.blood:207` scores custom sandwiches through `mod/src/server/sandwich.blood:123`. All four paths mutate plots through pure farm calls such as `advance_checked` in `mod/farm/src/plot/work.blood:273`. Each server tick settles pending hands in a pre-step pass (`mod/src/server/active.blood:126`), saves once, then steps plots in `mod/src/server/active.blood:40`; plots without a live grower settle live edits mid-step (`mod/src/server/active.blood:44`) through `settle_pending_live` (`mod/src/world/edits.blood:55`). `finish_action` in `mod/src/hooks.blood:93` and the save hooks persist through `save_session` in `mod/src/server/session.blood:75`. `store_gardens` in `mod/src/server/save.blood:50` fills the inactive bank first (`mod/src/server/save.blood:56`) and then publishes the pointer (`mod/src/server/save.blood:65`).

Field work moves plants through `PlantPhase` (`mod/farm/src/crops/cultivation.blood:72`). Stressed perennials drop the flush through `drop_flush` (`mod/farm/src/crops/cultivation.blood:83`), stressed annuals wither through `wither_to_spent` (`mod/farm/src/crops/cultivation.blood:98`), and fresh sows reset bed flags through `Site.clear_transient` (`mod/farm/src/plot/planting.blood:138`). Dispatch wakes disabled Parked workers that still hold orphan orders so they release route state (`mod/farm/src/plot/work.blood:224`), fails stale pending orders with backoff (`mod/farm/src/fleet/drive.blood:108`), and clears deferred debt on reassign (`mod/farm/src/fleet/dispatch.blood:151`). `retire_field` checks plot and region counts match, drops expired confirmations, and clears visitor state on release (`mod/src/server/retire.blood:5`).

The server pushes views with `emit_report` in `mod/src/protocol/field_report.blood:51` and desk pages over the channel in `mod/src/protocol/desk_wire.blood:3`. `on_net_s2c` in `mod/src/client/hooks.blood:64` drains up to eight reports per tick. `on_client_tick` at `mod/src/client/hooks.blood:134` steps client state at `mod/src/client/hooks.blood:103` and drops stale tracks after 100 ticks (`mod/src/client/hooks.blood:121`). `on_hud_2d` at `mod/src/client/hooks.blood:158` draws the desk or the guide, and `on_input` at `mod/src/client/hooks.blood:146` feeds guide keys. `on_world_render_instanced` at `mod/src/client/hooks.blood:179` draws markers and Farmer tracks at `mod/src/client/hooks.blood:165`. Sandwich tooltips decode the shared tag into ingredient and nutrient lines at `mod/src/client/tooltip.blood:5`.

## Key types and state ownership

Eight types hold the whole game, split between the persisted farm, the server lease, and the client lease.

| Type | Defined | Owner | Mutators | Saved as |
| --- | --- | --- | --- | --- |
| `farm.Ledger` | `mod/farm/src/plot/claim.blood:85` | Server lease | Farm claim, server survey | Full save in `mod/src/server/save.blood:50` |
| `farm.Plot` | `mod/farm/src/plot/claim.blood:68` | Ledger entry | Server reconcile, farm advance | Inside Ledger |
| `farm.Garden` | `mod/farm/src/plot/claim.blood:44` | Owning Plot | `advance_checked` in `mod/farm/src/plot/work.blood:273` | Inside Plot |
| `farm.Almanac` | `mod/farm/src/plot/rules.blood:41` | World load | `load_almanac` at `mod/farm/src/plot/rules.blood:49`, then read only | Rebuilt, never saved |
| `Server` | `mod/src/server/session.blood:33` | Server lease | Server commands, ticks, and taps | `save_session` at `mod/src/server/session.blood:75` |
| `Region` | `mod/src/server/session.blood:25` | Server cache | Tick refresh in `mod/src/server/active.blood:23` | Rebuilt from survey |
| `FieldClient` | `mod/src/client/hooks.blood:10` | Client lease | Client tick, net, and HUD | Never saved |
| `Directory` | `mod/src/server/save.blood:13` | Server state | `store_gardens` at `mod/src/server/save.blood:50` | Pointer blob at `mod/src/server/save.blood:5` |

## Architectural invariants

- The farm package stays pure. No file under `mod/farm/src` imports Marrow. All world reads and writes live under `mod/src`.
- Saves use one writer and two banks. `store_gardens` fills the inactive bank first (`mod/src/server/save.blood:56`) and only then publishes the pointer (`mod/src/server/save.blood:65`).
- Pending edits settle before any persist or unload. `settle_all_pending` (`mod/src/server/session.blood:68`) runs on world save (`mod/src/hooks.blood:10`) and on player leave (`mod/src/hooks.blood:48`); every server tick settles pending hands in a pre-step pass (`mod/src/server/active.blood:126`) and live edits per plot (`mod/src/server/active.blood:44`).
- Layers never cycle. `mod` depends on `farm`, and `farm` depends on nothing in the repo (`mod/package.blood`). The workspace lists every member (`workspace.blood`).
- Art bans pure black and white. The palette rejects those hex values (`tools/kit/palette.blood:79`), and texture loaders reject those pixels (`tools/farm_art/art_io.blood:100`, `tools/items/art_loader.blood:160`).
- Blood files stay small. Every `.blood` file holds fewer than 500 lines.
- Vanilla assets stay intact. The asset gate fails any vanilla item override (`tools/verify/assets_farmer.blood:240`) using the list in `tools/kit/contracts.blood:151`.
- Docs checks cover this map. This file joins the checked docs list (`tools/verify/check_docs.blood:231`) and the bundle manifest (`tools/verify/check_docs.blood:164`). Prose rules live in `tools/verify/docs_tables.blood:204`.

## Open architectural edges

- Public surfaces stay wide. `mod/farm/src` exposes 164 public functions across 40 files, and `tools/kit` exposes 150 across 12 files.
- Care flags still scatter across booleans in `Target` (`mod/farm/src/fleet/dispatch.blood:29`), `Bed` (`mod/farm/src/crops/cultivation.blood:6`), and `Site` (`mod/farm/src/plot/claim.blood:22`). `PlantPhase` (`mod/farm/src/crops/cultivation.blood:72`) centralizes the ripe and spent read, with `drop_flush` and `wither_to_spent` as its mutators.
- Host-side tests stay thin. `mod/src` holds two inline test blocks (`mod/src/world/edits.blood:155`) and no test files, while the farm sim holds 11 test files and every tool package ships tests.
- The perf baseline ages. `docs/perf-ledger.md` records a 51-test baseline from 2026-12-28 plus staged-write and `read_at` ZIP measurements from 2026-12-30. Re-run it before quoting old timings.

## Further reading

- Gameplay scope and deferred waves live in [Gameplay Guide](docs/gameplay.md) and [Roadmap](docs/roadmap.md).
- Art rules live in [Base Art and UI Spec](docs/design-base.md).
- Pack authoring lives in [Modpack and Addon API](docs/modpack-api.md).
