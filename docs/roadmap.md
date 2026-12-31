# Techarium roadmap and later waves

Techarium ships in focused waves so each crop, block, and system gets full art and gameplay craft instead of rushed filler. Iteration 1, Wave 2 orchards, configurable agronomy, the World Culinary expansion, and Wave 3 Living Estate ship together today. They cover 102 crops across 8 habits, standing orchards, living livestock and pond care, and nursery grafting. They also include automation, the 10-station world kitchen, custom sandwiches, dietary nutrition, and the modpack API.

Everything below is already accounted for in the Blood engine (`mod/farm/src/`) or preserved in [Techarium-Design-Plan.pdf](../Techarium-Design-Plan.pdf). Modpacks can already opt into trees, specialty crops, estate rules, or miniaturization using [docs/modpack-api.md](modpack-api.md).

## Wave overview

The table below lists each planned wave, its main content, and what already exists in the codebase.

| Wave | Main content | Current engine status |
| --- | --- | --- |
| Iteration 1 (shipped) | 30 non-tree crops, 14 farm blocks, 7 kitchen stations, Linen and Copper Farmer, new Marrow UI. | Shipped and verified live in Minecraft 26.4.1. |
| Wave 2: Orchards (shipped) | 7 fruit trees (`apple`, `pear`, `peach`, `olive`, `orange`, `lemon`, `cherry`), standing canopy blocks, and 6 orchard kitchen recipes. | Shipped in base catalog, Sunfield showcase, Field Desk Map, and live proof visit. |
| Agronomy and named strains (shipped) | Opt-in `rules.agronomy` (18 knobs), named crop strains (`Wild` to `Heirloom`, 5 focuses), weeds, mulch, soil fertility, Farmer `weed` job, and [examples/agronomy/README.md](../examples/agronomy/README.md). | Shipped in pack schema, base defaults, handbook, and showcase preset. |
| World Culinary expansion (shipped) | 102 active crops (22 orchard trees), 10 active kitchen stations (`fryer`, `wok`, `steamer` added), 732 culinary recipes across 12 cuisines, 4 Creative Tabs, custom sandwiches, `rules.diet` nutrition, and `techarium-quests.json`. | Shipped across modular catalogs, Jappa art, Marrow `MITX`/`MTTP` tooltips, and runtime hooks. |
| Wave 3: Living Estate (shipped) | Livestock `trough`, pond `fishery`, `nursery` grafting, honey bottling at the `apiary`, `animal_feed` and `fish_feed` recipes (734 total), `/techarium estate`, and live block status cards. | Shipped in base rules, recipes, server UX, Field Almanac, and live proof visit. |
| Wave 4: Specialty and climate | `cocoa`, `rubber`, `grow_light`, `climate_controller`, and optional extra kitchen stations (`brewer`, `dryer`, `mixer`). | `specialty` habit, climate service protocol, and expert rules exist. |
| Advanced packs: Miniaturization | Opt-in plot compression and off-chunk paid simulation for technology modpacks. | Full custody protocol and Heliograph example live in [docs/miniaturization.md](miniaturization.md). |

## Wave 2: Orchards and fruit trees (shipped)

Orchards bring permanent walkable trees to the plantation. Players harvest ripe fruit from under the canopy without chopping down trunks.

- **Trees (7)**: `apple` (keeps vanilla `minecraft:apple` produce), `pear`, `peach`, `olive`, `orange`, `lemon`, and `cherry`.
- **Structural blocks**: Full 16x16 `orchard_trunk` logs with vertical grooved oak bark and single-cube cutout `orchard_bough` leaves forming a rounded 4-tier dome (`h=2..5`) over four integrated fruiting bough blocks, tuned to Plains foliage brightness in [docs/design-base.md](design-base.md).
- **Kitchen additions (6)**: `orchard_preserves`, `citrus_juice`, `olive_oil`, `orchard_tart`, `cider`, and `citrus_tea` on the existing 7 stations (79 active recipes total).
- **Layout and UI**: Each tree requires 6 blocks of clear headroom, 5 blocks between trunks for its 5x5 crown, and 4 hanging fruit sites with standing regrowth. Sunfield showcases live Apple and Pear trees, and the Field Desk Map draws a dedicated orchard tree glyph.

## Agronomy and named strains (shipped)

Base Techarium stays forgiving while modpacks opt into stricter agronomy through `rules.agronomy`.

- **Named crop strains**: Optional promotion across `Wild`, `Selected`, `Prime`, and `Heirloom` with five focuses (`Balanced`, `Bountiful`, `Hardy`, `Vigorous`, `Thrifty`) via Field Desk Rows or `/techarium select`.
- **Configurable agronomy (`rules.agronomy`)**: 8 boolean toggles and 10 bounded integers covering botanical pollination, legume nitrogen, soil depletion, rotation penalty, weeds, mulch suppression, drought stress, lethal stress, and overripe rot.
- **Preset showcase**: [examples/agronomy/README.md](../examples/agronomy/README.md) enables the full suite without altering base catalog defaults.

## Wave 3: Estate care, livestock, and nursery grafting (shipped)

Wave 3 adds living farm systems around the edges of a plot without turning Techarium into a magic-box animal grinder. Every estate activity reads real loaded counts inside the authorized plot (`farm.EstateInputs`: cows, sheep, chickens, flowers, bees, water, fish, troughs, apiaries, fisheries, and nurseries).

### Livestock and pond collection

- **Trough (`trough`)**: Feeds nearby cows, sheep, and chickens from pantry grain or `techarium:animal_feed`, collecting milk, wool, and eggs on per-activity cooldowns (`1200`, `1800`, and `600` active ticks by default).
- **Fishery (`fishery`)**: Requires water sources, live fish, and `techarium:fish_feed`, producing periodic catches (`1200` active ticks by default).
- **Apiary bottling (`apiary`)**: Iteration 1 uses the Apiary for the Pollen map layer. Wave 3 adds bottled honey and comb collection when flowers, bees, and empty bottles are present (`1200` active ticks by default).
- **Pack controls**: `farm.EstateRules` exposes `allow_plain_feed`, per-activity tick intervals (0 disables collection), and feed or water counts.

### Nursery grafting

The Nursery gives players an optional head start on slow crops without adding permanent 10/10/10 seed genetics.

1. Supply a `nursery` with water and choose two enabled crops of the same habit: a rootstock and a donor.
2. Spend one planting item from each crop plus compost (`1` by default) via `/techarium graft <root> <donor>`.
3. Plant the rootstock variety in a suitable bed with the Farm Wrench to apply a one-time growth head start to the first cycle.

The head start uses integer math: `speed = 100 * root_ticks / (root_ticks + donor_ticks)`, `productivity = 100 * donor_max_yield / (root_max_yield + donor_max_yield)`, and `initial_work = root_ticks * (speed + productivity) / 1600`. The plant keeps its normal yield bounds, care needs, and regrow speed. Reclaiming a waiting graft via `/techarium reclaim` returns the root planting item to the pantry.

## Wave 4: Specialty crops and controlled environments

Wave 4 expands late-game and indoor builds once ordinary crops, orchards, and estate care are solid.

- **Specialty crops (2)**: `cocoa` (vanilla beans) and `rubber` (`techarium:latex`), grown with the `tap` harvest action and custom supply routes outside the ordinary Seed Market.
- **Indoor care blocks**: `grow_light` for underground or greenhouse light levels and `climate_controller` for local temperature and humidity (`22 C` and `70%` humidity within 6 horizontal blocks in the expert example).
- **Kitchen expansion review**: Evaluate whether `brewer`, `dryer`, and `mixer` earn distinct visual blocks and mechanics beyond the 10 active stations (`oven`, `counter`, `mill`, `press`, `vat`, `fermenter`, `loom`, `fryer`, `wok`, `steamer`).

## Advanced packs: Miniaturization

Miniaturization stays disabled in base Techarium so ordinary survival worlds keep physical farms at the center. Technology modpacks can opt in using the custody and paid-simulation protocol documented in [docs/miniaturization.md](miniaturization.md).
