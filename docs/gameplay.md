# Techarium gameplay guide

Techarium turns farming into a physical layout problem instead of a seed-stat grind. You claim a fenced plot, mix crops from day one, and add water or shelter for field bonuses. When harvests outgrow hand picking, assign a Farmer robot to the row.

This guide covers the active Techarium release, combining Iteration 1, Wave 2 orchards, configurable agronomy, the World Culinary expansion, and Wave 3 Living Estate. Plot claiming, mixed-row upgrades, orchards, living estate care, named strains, dietary nutrition, custom sandwiches, and the Seed Market run in [mod/src/](../mod/src/) and [mod/farm/src/](../mod/farm/src/). Farmer jobs, 734 kitchen recipes, and inventory receipts live there too.

## Complete player loop

Every Techarium farm follows a short physical loop from first stake to kitchen output.

1. Claim a fenced plot with Survey Stakes, Living Hedges, and a Farm Gate.
2. Place Soil Beds or Water Beds, mark rows, and plant any mix of crops.
3. Add Sprinklers, Greenhouse Glass, and Apiaries to raise field tier and growth speed.
4. Promote favorite crops through named strains (`Wild` to `Heirloom`) at the Field Desk or with `/techarium select`.
5. Station a Farmer at a Dock to harvest, replant, care for beds, or clear weeds in agronomy packs.
6. Stock a Harvest Crate and cook or schedule meals across 10 active kitchen stations, or assemble custom sandwiches on any crafting table.
7. Eat varied meals across 12 world cuisines to balance 6 nutrient groups and grow your World Tasting Log (`/techarium diet`).

## Claim a plot

A plot is a rectangular ground area enclosed by Living Hedges with one Farm Gate and claimed with Survey Stakes. Keep walking lanes open beside every row so both players and Farmers can reach ripe crops.

1. Place Survey Stakes at opposite corners of your field and build a Living Hedge border with a Farm Gate.
2. Place Soil Beds or Water Beds in rows inside the hedge, leaving 1-block paths between rows.
3. Mark each planting strip with a Row Marker so the plot tracks row diversity and Farmer assignments.
4. Place at least one Harvest Crate inside the plot before hiring a Farmer or running kitchen orders.

Stand inside the plot and press `K` to open the Field Desk, or right-click the Farm Gate empty-handed for the plot map. Right-click a crop, bed, dock, crate, or station to read its status card. Press `G` to open the Field Almanac and check starter recipes or shopping lists.

## Active crop roster

Base Techarium ships 102 active crops across 8 habits, including 22 standing orchard trees. Entries marked with `*` keep untouched vanilla Minecraft produce items and vanilla crop art where applicable. Specialty crops (`cocoa`, `rubber`) and `hemp` or `copper_fern` stay disabled by default for later waves or expert packs. The engine keeps all 9 habits open to modpacks.

The table below lists each active habit, its physical setup, active crop count, and representative crops.

| Habit | Physical setup | Harvest behavior | Count and sample crops |
| --- | --- | --- | --- |
| `root` | Drained Soil Bed | Digging clears the bed. Replant after harvest. | 14: Potato*, Carrot*, Beetroot*, Onion, Peanut, Ginger, Garlic, Scallion, Turmeric, Daikon, Sweet Potato, Taro, Cassava, Saffron |
| `field` | Drained Soil Bed, 2 blocks tall | Reaping clears the bed and returns planting stock. | 25: Wheat*, Barley, Corn, Soybean, Flax, Sunflower*, Sesame, Mustard, Chickpea, Lentil, Bok Choy, Cabbage, Spinach, Lemongrass |
| `vine` | Soil Bed with upright Trellis, 2 blocks tall | Picking leaves the vine standing for repeat flushes. | 9: Tomato, Bell Pepper, Climbing Bean, Chili Pepper, Black Pepper, Cucumber, Green Pea, Zucchini, Tomatillo |
| `canopy` | Soil Bed under overhead Trellis Beam, 3 blocks tall | Picking hangs fruit beneath the pergola with repeat flushes. | 5: Kiwi, Grape, Hanging Gourd, Passion Fruit, Vanilla |
| `tree` | Soil Bed with 5x5 crown room and 6 blocks clear height | Picking gathers hanging fruit while the trunk and boughs stand. | 22: Apple*, Pear, Peach, Olive, Orange, Lemon, Cherry, Lime, Mango, Coconut, Avocado, Plantain, Tamarind, Cinnamon, Star Anise, Clove, Curry Leaf, Pomegranate, Date, Fig, Pistachio, Almond |
| `bush` | Drained Soil Bed, 2 blocks tall | Picking leaves the bush standing for repeat flushes. | 17: Blueberry, Strawberry, Herbs, Tea, Coffee, Cotton, Cilantro, Mint, Basil, Oregano, Eggplant, Okra, Sichuan Pepper, Cardamom, Fenugreek, Pineapple, Raspberry |
| `wet` | Flooded Water Bed | Reaping clears the paddy bed and returns starts. | 5: Rice, Cranberry, Water Chestnut, Lotus Root, Wasabi |
| `fungus` | Shaded substrate bed | Picking leaves mycelium active for repeat flushes. | 5: Brown Mushroom*, Red Mushroom*, Truffle, Shiitake, Oyster Mushroom |

Each enabled crop uses one unique planting item so holding a seed, cutting, or sapling always selects one variety. Techarium has no built-in 10/10/10 seed-stat breeding system. Optional named crop strains reward harvest selection while keeping field care central.

## Plant standing orchards

Orchard trees bring permanent walkable shade to a plot. Plant Apple, Pear, Peach, Olive, Orange, Lemon, or Cherry saplings on a marked Soil Bed.

1. Keep a clear 5x5 square around the Soil Bed inside the plot boundary and leave 6 blocks of vertical headroom.
2. Space orchard trunks at least 5 blocks apart so crowns never collide.
3. Wait for the trunk, leafy bough crown, and four hanging fruit sites to mature.
4. Look up and right-click ripe fruit clusters directly. Each picked site regrows while the trunk and boughs stand.

Orchard trees show a dedicated green crown and oak trunk glyph on the Field Desk Map and Field Almanac route diagram. A tree counts as one variety toward field upgrades even with four hanging sites. Living orchard crowns also cast walkable understory shade without lowering ground headroom, so fungi such as mushrooms and truffles grow beneath them.

## Mixed rows and field upgrades

You can mix crops on the very first plot. Building permanent farm services across multiple rows unlocks plot-wide growth and quality bonuses. Care accumulated during growth moves harvests toward the top of each crop's existing yield range.

The table below shows the three field tiers and the infrastructure required for each tier.

| Field tier | Living varieties and rows | Required permanent service | Growth bonus |
| --- | --- | --- | ---: |
| Open field | Any planting mix | None | 0% |
| Mixed garden | At least 2 varieties across 2 marked rows | A connected Sprinkler reaches a plant, or a plant grows in a Water Bed | +25% |
| Thriving farm | At least 4 varieties across 3 marked rows | Water requirement above, plus a sheltered plant under Greenhouse Glass or an active Apiary in range | +50% |

Water, Greenhouse Glass, and Compost each add +25% speed to individual plants that can use them. Orchard understory shade stays always on, letting fungi grow beneath living crowns. Two ecological rules are opt-in through `rules.agronomy`. When `legume_nitrogen` is `true`, nitrogen-fixing legumes (soybean, climbing bean, and peanut) enrich neighboring non-legume beds within Manhattan distance 2. Enriched beds gain the compost speed and nutrient boost without spending Farmer compost. When `botanical_pollination` is `true`, wind-pollinated crops such as olive and grape skip the hive gate. Insect-pollinated crops such as sunflower, cranberry, and soybean then use an Apiary or vanilla beehive near flowers for the +25% bonus. Check the Field Desk Map layers (Field, Water, Glass, Pollen) to see exact tile coverage.

## Named crop strains and optional agronomy

Base Techarium keeps casual farms forgiving. Named crop strains stay on by default. Soil depletion, weeds, legume nitrogen, botanical pollination, and plant hazards stay off unless enabled in `rules.agronomy`.

Players can promote any active crop across four named strain tiers through the Field Desk Rows tab (`2`) or `/techarium select <crop> [focus]`. Each promotion spends harvested produce (`4`, `8`, or `16` by default) and can pick one focus: `Balanced`, `Bountiful`, `Hardy`, `Vigorous`, or `Thrifty`. Run `/techarium strain [crop]` to inspect a crop's current tier, focus, and promotion progress.

The table below lists the four strain tiers from base planting stock to top selection.

| Tier value | Strain name | How players reach it |
| ---: | --- | --- |
| `0` | `Wild` | Default planting stock before selection. |
| `1` | `Selected` | First promotion via Field Desk Rows tab or `/techarium select`. |
| `2` | `Prime` | Second promotion spending harvested stock. |
| `3` | `Heirloom` | Highest default tier (`grade_max: 3`). |

Packs that want stricter field management can enable any mix of optional agronomy rules. See [examples/agronomy/README.md](../examples/agronomy/README.md) for a preset turning all of them on.

- **Soil fertility and rotation**: When `soil_depletion` is enabled, harvests drain bed fertility while fallow rest restores it. Repeating the same crop applies `crop_rotation_penalty`.
- **Weeds and mulch**: When `weeds` is enabled, weeds sprout on active beds and can spread when `weed_spread` is on. Apply mulch with `/techarium mulch <row|all>` to suppress weeds, clear them with `/techarium weed [row|all]`, or assign a Farmer `weed` job.
- **Plant hazards and rot**: When `plant_hazards` is enabled, prolonged dry spells add drought stress, and `blight_spread` lets blight cross adjacent plants. Setting `lethal_stress` or `overripe_rot_ticks` above `0` lets extreme stress kill plants or overripe fruit rot.

## Buy starts at the Seed Market

The Seed Market is a 2-block timber and canvas stall where players buy starter seeds without hunting villages. Crafting routes still let you start crops without a stall.

1. Craft the Seed Market (`WWW / PCP / PSP`: wool awning, planks, chest, and wheat seeds) and place it on clear ground inside a claimed plot.
2. Hold 4 wheat or 1 emerald in one hotbar stack and leave an open inventory slot for the seeds.
3. Right-click the stall or open Field Desk tab `7` (Market), pick a crop, and press Buy 2.

The market draws its stock automatically from reachable starter crops in the assembled catalog (`assets/techarium/catalog/market.json`). Disabled crops, specialty crops, externally gated items, and station-only cultivars stay off the shelf. If payment succeeds but inventory delivery stalls, the plot holds the paid seeds in gate recovery until you collect them.

## Farm blocks and kitchen stations

Active gameplay keeps every placed block focused on one clear job on the farm. Base Techarium pairs 19 farm blocks with 10 active kitchen stations supporting all 734 recipes across 12 world cuisines.

The table below summarizes the 19 active farm blocks and 10 active kitchen stations.

| Category | Blocks | Role on the plot |
| --- | --- | --- |
| Plot boundary | `survey_stake`, `hedge`, `gate` | Claim corners, enclose the field, open map and gate recovery. |
| Beds and supports | `soil_bed`, `water_bed`, `trellis`, `trellis_beam` | Grow roots, field crops, paddies, upright vines, and overhead canopies. |
| Orchards | `orchard_trunk`, `orchard_bough` | Form standing tree trunks and cutout leafy crowns above hanging fruit. |
| Care services | `channel`, `sprinkler`, `greenhouse_glass`, `apiary` | Supply Water, Glass, and Pollen map layers plus bottled honey and comb. |
| Living estate | `trough`, `fishery`, `nursery` | Feed livestock, run pond catches, and prepare same-habit crop grafts. |
| Logistics and trade | `crate`, `dock`, `seed_market` | Store harvest stock, house a Farmer, and trade wheat or emeralds for starts. |
| Kitchen processing | `oven`, `counter`, `mill`, `press`, `vat`, `fermenter`, `loom`, `fryer`, `wok`, `steamer` | Bake, slice, grind, press, simmer, ferment, weave, fry, stir-fry, and steam across 12 cuisines. |

The `counter` absorbs the old separate cutting `board`. Deferred Wave 4 blocks (`grow_light`, `climate_controller`, `brewer`, `dryer`, `mixer`) remain out of the base loop. Items organize cleanly across four Creative Tabs: Farm and Seeds, Pantry and Spices, World Kitchen, and Sandwiches and Drinks.

## Living estate and nursery grafting

Wave 3 adds livestock troughs, pond fisheries, apiary honey bottling, and a plant nursery around the edges of a plot. Every estate cycle counts real loaded mobs, water blocks, flowers, and placed stations inside the claimed plot.

- **Trough (`trough`)**: Feeds nearby cows, sheep, and chickens using pantry grain or `techarium:animal_feed` (crafted at a Mill). Collects milk (with empty buckets), compost, wool, and eggs into the pantry.
- **Fishery (`fishery`)**: Needs nearby water blocks, loaded fish (cod, salmon, or tropical fish), and `techarium:fish_feed` (crafted at a Counter) to add periodic catches to the pantry.
- **Apiary (`apiary`)**: Combines flowers, bees, and empty glass bottles in the pantry to collect honey bottles and honeycomb alongside its Pollen map layer.
- **Plant Nursery (`nursery`)**: Run `/techarium graft <root> <donor>` with water and compost to pair two same-habit crops. Plant the waiting graft onto a suitable bed with a Farm Wrench for a one-time growth head start and donor strain carryover, or cancel it with `/techarium reclaim`.
- **Live inspection**: Right-click any estate block (or aim at it for the crosshair card) to read counts and timers, or run `/techarium estate` for the full plot summary.

## Automate rows with Farmers

A Farmer is a tracked 1-block-lane harvest bot stationed at a Dock. Place a Dock and a Harvest Crate inside the plot, keep a clear lane to your rows, and use a Farmer item on the Dock.

- Assign jobs from Field Desk tab `2` (Rows) or tab `3` (Farmers), or via `/techarium job`.
- Field jobs cover `harvest` (with optional `replant`), `plant`, `water`, `fertilize`, `pollinate`, and `weed` (when enabled).
- Carrier jobs move completed kitchen output between two crates into the pantry.
- Customize each Farmer with `/techarium worker <n> name <label>` and `/techarium worker <n> color <RRGGBB>`.
- Right-click a Dock empty-handed to pause or resume its Farmer, or run `/techarium recover <n>` to return the Farmer and its cargo to gate recovery.

By default, Farmers run without fuel charges. Modpacks can enable metered fuel (`charge_item` and `work_per_charge`) or require harvest tools in `rules.json`.

## Cook and schedule meals

Kitchen stations use pantry stock inside the plot. Right-clicking a station prepares one batch directly into the pantry. Running `/techarium cook` or queueing timed batches with `/techarium order` delivers finished meals to kitchen output, which you collect at a Counter or with `/techarium collect`.

Recipes support ingredient substitutes, container reuse (returning empty bottles or bowls first), and byproducts. You can reserve ingredients for an upcoming batch with `/techarium reserve <order ID>` or cancel it with `/techarium cancel <order ID>` to send held inputs to gate recovery.

## World cuisines, custom sandwiches, and diet

Base Techarium ships 734 recipes: 81 farmstead staples (including `animal_feed` and `fish_feed`), 119 pantry multipliers, and 534 world dishes. They produce 637 unique edible foods across 12 traditions: Chinese, Indian, Japanese, Korean, Southeast Asian, Italian, Mediterranean, Mexican and Latin, European, African, Sandwiches, and Farmhouse. Every dish shows its cuisine and nutrient groups on its item tooltip. Signature dishes also carry gentle effects (`warmth`, `nourish`, `focus`, `vitality`, `zest`).

- **Custom sandwiches**: Combine 1 bread, 1 to 4 fillings, and up to 2 sauces in any Minecraft crafting table to craft a `techarium:custom_sandwich`. Its name, hunger, saturation, ingredient tooltip, and nutrient mask calculate from your chosen items while returning empty jars or bottles.
- **Reward-first diet**: Finishing any edible meal (in main hand or offhand) updates six nutrient groups (`Grain`, `Protein`, `Vegetable`, `Fruit`, `Dairy & Oil`, `Spice & Ferment`) and logs the dish in your World Tasting Log. Keeping 4, 5, or 6 balanced groups grants ambient Haste, Speed, Regeneration, and Absorption buffs.
- **Optional fatigue**: Run `/techarium diet [cuisine]` to check your meters and tasting progress. Modpacks can enable meal repetition fatigue through `rules.diet` and build quest books from the generated `techarium-quests.json` manifest.

## Receipts, repair, and plot retirement

Marrow queues player inventory edits asynchronously, so Techarium tracks every paid deposit, withdrawal, and purchase in a per-plot hand journal.

- If an inventory edit does not match live slots after a tick, the plot pauses mutations and prompts you to run `/techarium receipt`.
- Once the listed slots match, the acting player runs `/techarium receipt confirm` to clear the hold without double-charging.
- Owners can run `/techarium repair` to restore missing crop stages in clear space, or `/techarium repair keep <x> <y> <z>` to keep a foreign block that replaced a queued edit.
- Owners can clear spent annual rows with `/techarium unmark <row ID>`, or release an emptied claim with `/techarium retire` followed by `/techarium retire <plot ID>` within 600 ticks.
