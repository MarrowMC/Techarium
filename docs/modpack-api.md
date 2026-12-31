# Modpack and addon API

Techarium separates crop rules, recipes, and progression from core code. Modpack authors can add crops and orchard trees, rebalance recipes, or toggle systems without editing Techarium's source. They can also wire in external climate and technology mods through clean service contracts.

Two extension paths ship in base Techarium: zero-code JSON pack layers merged at build time, and a one-call Blood addon exporter for typed registration. Both produce validated catalogs under `assets/techarium/catalog/` and generate matching registrations, recipes, and handbook entries automatically.

## Pack layer files

Pass one or more `--pack <path>` flags in dependency order to `.toolchain/techarium-tools assemble`, [tools/stage.sh](../tools/stage.sh), or [tools/build.sh](../tools/build.sh). The `assemble` subcommand lives in [tools/pack/assemble.blood](../tools/pack/assemble.blood). A pack path may be a single crop JSON file or a directory containing any mix of the pack files below.

The table below lists each supported pack file and its role during assembly.

| File | Purpose |
| --- | --- |
| `crops.json` | Add (`crops`), replace (`replace`), edit fields (`overrides`), or hide (`disable`) named varieties. |
| `recipes.json` | Add, replace, override, or disable kitchen station recipes. Optional `recipes/*.json` files merge alphabetically after `recipes.json`. |
| `rules.json` | Override selected keys from [mod/assets/techarium/catalog/rules.json](../mod/assets/techarium/catalog/rules.json). |
| `pack.json` | Declare third-party item IDs (`items`), external supply routes (`external_inputs`), and service tokens (`providers`). |
| `art.json` | Optional build-time `materials`, `items`, `crops`, and `blocks` definitions compiled by [tools/items/compositor.blood](../tools/items/compositor.blood), [tools/farm_art/botany.blood](../tools/farm_art/botany.blood), and [tools/farm_art/blocks.blood](../tools/farm_art/blocks.blood). |
| `art/overrides/*.png` | Optional standalone 16x16 RGBA PNG item overrides validated for size and zero pure black or white pixels. |
| `art/block_overrides/*.png` | Optional standalone 16x16 RGBA PNG block and crop texture overrides validated for size and zero pure black or white pixels. |

To inspect a merged pack without compiling the full mod binary, run `.toolchain/techarium-tools assemble` into a fresh staging directory and review `$stage/techarium-pack.json`.

```bash
source tools/env.sh
stage="$(mktemp -d "$ROOT/work/pack.XXXXXX")"
mkdir -p "$stage/assets/techarium"
cp -R mod/assets/techarium/catalog "$stage/assets/techarium/"
.toolchain/techarium-tools assemble --out "$stage" --pack examples/orchard
```

Assembly checks vanilla item and tag IDs against the Minecraft 26.4.1 client JAR. It validates habits, stations, cuisines, courses, nutrients, food effects, and untouched vanilla items against [tools/kit/contracts.blood](../tools/kit/contracts.blood). It rejects unknown fields and duplicate keys, and writes `techarium-quests.json` grouping active edible dishes by cuisine. Single-owner edits apply to catalogs, rules, `art.json` materials and items, and `art/overrides`. Downstream packs override `art.json` crops and blocks plus `art/block_overrides` with last-layer-wins rules. Each catalog accepts up to 4,096 entries and 4 MiB of JSON.

## Add a crop with JSON

Every crop needs an `id`, a `habit`, a `planting_item`, and a `produce` item. Unspecified fields inherit defaults from [mod/farm/src/crops/definitions.blood](../mod/farm/src/crops/definitions.blood). The bundled [examples/orchard/crops.json](../examples/orchard/crops.json) shows a complete minimal bush definition.

```json
{
  "id": "orchard:redcurrant",
  "habit": "bush",
  "planting_item": "techarium:redcurrant_cutting",
  "produce": "techarium:redcurrant"
}
```

Use lowercase `namespace:path` IDs up to 192 ASCII bytes, with a unique path across all namespaces because generated crop blocks share one block namespace. Every enabled crop must own a distinct `planting_item` so holding the seed selects one exact variety. Multiple varieties may share one `produce` item, and disabled crops release their `planting_item` while keeping their saved ID intact.

Run `bash tools/stage.sh --pack path/to/pack` or `bash tools/build.sh --pack path/to/pack` to generate block registrations, starter recipes, art, and handbook entries for the merged pack. Packs can define custom item sprites, crop visuals, or block models in `art.json` without editing Blood code. They can also drop 16x16 PNGs into `art/overrides/` and `art/block_overrides/`. Omitted items and unlisted crops receive automatic OKLCH-synthesized art.

## Register crops from Blood

Mod developers can register crops in typed Blood using `farm.register_crop` and export a standard JSON layer with [tools/pack/blood-addon.sh](../tools/pack/blood-addon.sh). The bundled [examples/blood-orchard/crop.blood](../examples/blood-orchard/crop.blood) adds a plum tree in one call.

```blood
namespace addon

pub fn register(mut catalog: farm.CropCatalog) -> Result<(), str> {
    let plum = farm.register_crop(
        mut catalog, "garden:plum", "tree", "techarium:plum_sapling", "techarium:plum"
    )?
    catalog.crops[plum].growth_ticks = 4200
    .Ok(())
}
```

Compile the addon layer and build the mod with two commands from the repository root.

```bash
bash tools/pack/blood-addon.sh examples/blood-orchard/crop.blood build/example/crops.json
bash tools/build.sh --pack build/example/crops.json
```

The script compiles the addon in an isolated workspace with no world capabilities. It validates the catalog through `farm.decode_crops` and writes the JSON layer only on success. If the addon uses third-party items or providers, place a `pack.json` beside the generated `crops.json` and pass the directory to `--pack`.

## All 9 crop habits and presets

Base Techarium activates 8 habits by default, including `tree` orchards. The engine supports all 9 habits so packs can add specialty crops or custom trees right away.

The table below lists the default habit presets from [mod/farm/src/crops/definitions.blood](../mod/farm/src/crops/definitions.blood).

| Habit | Space and support | Sites | First / repeat ticks | Yield | Action |
| --- | --- | ---: | --- | --- | --- |
| `root` | Drained bed, cleared on harvest | 1 | 1200 / none | 2 to 5 | `dig` |
| `field` | Drained bed, 2 blocks tall | 1 | 1800 / none | 2 to 4 | `reap` |
| `vine` | Upright trellis, 2 blocks tall | 2 | 1800 / 900 | 1 to 3 | `pick` |
| `canopy` | Overhead trellis, 3 blocks tall | 2 | 2400 / 1000 | 1 to 3 | `reach` |
| `bush` | Drained bed, 2 blocks tall | 1 | 1800 / 800 | 2 to 4 | `pick` |
| `wet` | Flooded bed | 1 | 1600 / none | 2 to 4 | `reap` |
| `fungus` | Shaded substrate | 1 | 1000 / 800 | 1 to 3 | `pick` |
| `tree` | 5x5 crown, 6 blocks tall, 5+ spacing | 4 | 3600 / 1600 | 1 to 2 | `reach` |
| `specialty` | Drained bed, 3 blocks tall | 1 | 2800 / 1200 | 2 to 4 | `tap` |

Allowed structural bounds are `spacing` 1 to 64, `root_depth` 1 to 3 (including the bed), and `headroom` 1 to 6. Each crop allows `sites` 1 to 16 (multiple sites require positive `regrow_ticks`), `min_yield` and `max_yield` 1 to 64, and `seed_return` 0 to 64.

Optional crop conditions in `crops.json` cover bed and care flags (`soil`, `needs_water`, `needs_shelter`, `needs_ventilation`, `needs_pollination`) and numeric bounds (`min_light`, `min_nutrients`, `min_temperature`, `max_temperature`, `min_humidity`, `max_humidity`). Packs can set `insect_pollinated` to `true`, `false`, or omit it for the habit default. It applies when `rules.agronomy.botanical_pollination` is `true`. Packs can set `nitrogen_fixer` to `true` to enrich nearby non-legume beds when `rules.agronomy.legume_nitrogen` is `true`. Packs can also set `season`, `weather`, `shelter_bypasses_season`, `shelter_bypasses_weather`, `peak_ticks`, and `simulation`.

## Override crops and recipes

Use `overrides` to edit selected fields without replacing the entire entry, or `disable` to keep an old ID inactive while preserving saves.

```json
{
  "overrides": [
    {"id": "techarium:kiwi", "needs_pollination": true, "min_humidity": 60}
  ]
}
```

Array fields inside an override replace the whole array. A `replace` entry resets omitted optional fields and must keep the original crop `habit`. In `recipes.json` (and optional `recipes/*.json`), each recipe sets `id`, `name`, `station`, `output`, `count`, positive `ticks`, and `inputs`. Each input supports `item`, `count`, optional `substitutes`, and optional `returns`. Recipes also accept `container`, `byproducts`, `nutrition` (0 to 20), `cuisine`, `course`, `nutrients`, `saturation` (0 to 200), `consume_ticks` (0 or 12 to 64), and `effects` (`warmth`, `nourish`, `focus`, `vitality`, `zest`). [mod/farm/src/kitchen/recipes.blood](../mod/farm/src/kitchen/recipes.blood) validates the full merged recipe book and its container accounting.

The build verifies survival reachability for every enabled seed and recipe ingredient. Non-specialty crops with Techarium-owned planting items receive automatic crafting-table starters unless an explicit station recipe or `external_inputs` entry in `pack.json` supplies them.

```json
{
  "items": ["garden:plum_sapling", "garden:plum"],
  "external_inputs": ["garden:plum_sapling"]
}
```

## Toggle progression and optional traits

Packs control major systems independently in `rules.json` (see [examples/expert/rules.json](../examples/expert/rules.json) for a full expert setup with metered Farmer charges, tool checks, and gated Copper Fern).

The table below lists the main rule toggles in [mod/assets/techarium/catalog/rules.json](../mod/assets/techarium/catalog/rules.json).

| Rule key | Default | Effect when changed |
| --- | --- | --- |
| `allow_automation` | `true` | Setting `false` removes Farmer and dock crafts and worker jobs while keeping crates. |
| `allow_seed_market` | `true` | Setting `false` closes the Seed Market stall while keeping crafting starters active. |
| `allow_field_upgrades` | `true` | Setting `false` disables plot-wide tier bonuses while keeping mixed planting and single-plant care. |
| `allow_kitchen` | `true` | Setting `false` disables kitchen stations, recipes, and orders (keep alternate seed routes reachable). |
| `allow_estate` | `true` | Setting `false` removes estate blocks and dedicated feed routes while keeping vanilla hives usable. |
| `require_harvest_tool` | `false` | Setting `true` requires matching harvest tools for picking and Farmer jobs. |
| `charge_item` | `""` | Setting an item ID meters Farmer work at `work_per_charge` (default 64) units per item. |

Techarium keeps 10/10/10 seed-stat breeding out of the base game. Named crop strains (`allow_grades`) default on, while ecological rules and hazards default off. For named cultivar lines with different growth speeds and yields, follow [examples/cultivars/README.md](../examples/cultivars/README.md). That example registers two tomato varieties sharing `techarium:tomato` output while staying excluded from automatic starters and the Seed Market (`tools/catalog/market.blood`).

### Optional agronomy rules

The nested `agronomy` object inside `rules.json` is optional so existing packs without it stay valid. When present after layer merge, all 18 fields are validated strictly and unknown keys fail assembly. Pack layers may supply partial `agronomy` objects that merge field-by-field onto the base defaults with single-owner conflict tracking. See [examples/agronomy/README.md](../examples/agronomy/README.md) for a full showcase preset.

The table below lists all 18 `rules.agronomy` keys, their base defaults, allowed ranges, and gameplay effects.

| Key | Default | Range | Effect |
| --- | ---: | --- | --- |
| `allow_grades` | `true` | bool | Allows promoting crops through named strains. |
| `botanical_pollination` | `false` | bool | Applies insect and wind pollination rules to crops. |
| `legume_nitrogen` | `false` | bool | Lets legumes enrich nearby non-legume beds. |
| `soil_depletion` | `false` | bool | Drains bed fertility on harvest and restores fallow beds. |
| `weeds` | `false` | bool | Enables weed growth on active beds. |
| `weed_spread` | `false` | bool | Lets neglected weeds spread to neighboring beds. |
| `plant_hazards` | `false` | bool | Enables drought stress, lethal stress, and blight hazards. |
| `blight_spread` | `false` | bool | Lets blighted sites spread to adjacent plants. |
| `grade_select_cost` | `4` | `1..64` | Harvest items spent per strain promotion. |
| `grade_max` | `3` | `0..3` | Maximum strain tier (`0` Wild to `3` Heirloom). |
| `soil_drain_per_harvest` | `25` | `0..100` | Fertility points drained per harvest. |
| `soil_fallow_recovery` | `5` | `0..100` | Fertility points recovered while a bed is fallow. |
| `crop_rotation_penalty` | `20` | `0..100` | Extra fertility drain for repeating the same crop. |
| `weed_interval_ticks` | `800` | `100..100000` | Active ticks between weed growth checks. |
| `mulch_suppression` | `75` | `0..100` | Percent reduction in weed chance on mulched beds. |
| `drought_stress_ticks` | `1200` | `100..100000` | Active dry ticks before drought stress rises. |
| `lethal_stress` | `0` | `0..5` | Stress level that kills a plant (`0` disables death). |
| `overripe_rot_ticks` | `0` | `0..100000` | Active ripe ticks before unpicked fruit rots (`0` disables rot). |

### Optional diet rules

The nested `diet` object inside `rules.json` is optional so existing packs without it stay valid. When present after layer merge, all 8 fields are validated strictly in [tools/pack/schema_diet.blood](../tools/pack/schema_diet.blood) and [mod/farm/src/kitchen/diet.blood](../mod/farm/src/kitchen/diet.blood). Pack layers may supply partial `diet` objects that merge field-by-field onto the base defaults.

The table below lists all 8 `rules.diet` keys, their base defaults, allowed ranges, and gameplay effects.

| Key | Default | Range | Effect |
| --- | ---: | --- | --- |
| `enabled` | `true` | bool | Tracks 6 nutrient meters and the World Tasting Log on eat finish. |
| `reward_buffs` | `true` | bool | Grants ambient nourishment buffs when balanced groups meet threshold. |
| `fatigue` | `false` | bool | Applies mild exhaustion and nudges when repeating recent dishes. |
| `decay_per_meal` | `8` | `0..50` | Nutrient meter points lost across all six groups per meal. |
| `gain_per_group` | `28` | `1..100` | Meter points restored to each nutrient group in the eaten dish. |
| `buff_threshold_groups` | `4` | `1..6` | Minimum groups at 40 or above required for Tier 1 nourishment. |
| `fatigue_window` | `10` | `1..32` | Number of recent meals tracked for repetition checks. |
| `fatigue_floor_pct` | `50` | `10..100` | Minimum satisfaction percent under repeated-meal fatigue. |

## Connect external providers

Base Techarium includes no built-in calendar, weather generator, or miniaturization machine. Both features stay dormant unless a pack declares and selects a Marrow service provider.

### Season and weather providers

To require a season or weather label on a crop, include a Marrow provider mod exporting `has_services: true` and `provides: ["<token>"]`, then wire three pack files:

1. Declare the service token in `pack.json`: `{"providers":["orchard_calendar.climate.v1"]}`.
2. Select the token in `rules.json` via `season_provider`, `weather_provider`, or both. Use ASCII tokens up to 128 bytes with dots and letters for Marrow 0.3.25 compatibility.
3. Require an exact label on a crop in `crops.json`, such as `"season": "spring"`.

During field observation, [mod/src/climate/query.blood](../mod/src/climate/query.blood) sends a synchronous UTF-8 JSON request (up to 512 bytes) to `marrow.Core.service_call(marrow.service_hash(token), 0x5443u16, ...)` with `version`, `provider`, `dim`, `x`, `y`, `z`, `season`, and `weather`. The provider replies (up to 1,024 bytes) echoing `request` plus the requested nonblank labels using the standalone codec in [mod/src/climate/protocol.blood](../mod/src/climate/protocol.blood). Missing or invalid readings pause only crops that require them.

### Optional miniaturization boundary

Miniaturization defaults to `allow_miniature: false` and `miniature_provider: ""`. A host mod must declare its service token (up to 256 bytes) in `pack.json` and enable `allow_miniature` in `rules.json`. It must also implement the custody, accounting, and recovery contract in [mod/farm/src/transfer/contract.blood](../mod/farm/src/transfer/contract.blood). Read [docs/miniaturization.md](miniaturization.md) for the full state machine, paid service op codes, and [examples/miniature-provider/README.md](../examples/miniature-provider/README.md) for the reference Blood package.

## Update an existing world

Keep crop and recipe IDs stable across pack updates. Back up the world, assign a new `rules.id` when changing progression rules, rebuild from a clean stage, and compare `techarium-pack.json` before deploying. Orphaned crop sites stay safely paused under their saved ID until their definition returns or an explicit migration runs.
