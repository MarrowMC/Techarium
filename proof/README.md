# Techarium live Minecraft 26.4.1 proof album

This directory holds original final-stage screenshots and verification receipts from one continuous headless Minecraft Java 26.4.1 visit running [dist/techarium.clot](../dist/techarium.clot). Open [index.html](index.html) to browse the curated 38-frame album offline.

## Visit summary

The table below reports exact metrics read from [results.json](results.json) and [captures.json](captures.json).

| Check | Measured result |
| --- | --- |
| Minecraft / Marrow | Minecraft Java `26.4.1`, Blood `0.0.28`, Marrow `0.3.25`, Echo `0.4.0`, Vessel `0.0.3` |
| Pack SHA-256 | `798b8f0ee3e6c6e3da2852088e7c358846eef7254e3cbc1359f6106b6e9bddc7` (`7,454,208` bytes) |
| Driver checks | `71/71` passed (`relaunch=false`, exit code `0`, `clean_exit: true`) |
| Runtime health | `13` active mods, tick `5,123`, frame `15,461`, `0` traps, `0` quarantines, `0` dropped commands |
| Busy refusals | `0` declined commands or retries across the entire session |
| Captures | `38` curated original PNG frames kept from the `125`-frame visit in [index.html](index.html) |

## Verified gameplay behaviors

Every action used public player controls, real survival inventory checks, and committed `MSAV1` world saves verified after JVM exit.

- **Field Almanac and Field Desk**: Opened with `G` and `K`. Verified all 6 Almanac chapters, Field Notes checklist, all 7 Field Desk tabs (`Map`, `Rows`, `Farmers`, `Pantry`, `Kitchen`, `Orders`, `Market`), and `304/734` equipped Sunfield recipes without blocking on pending crop updates.
- **Sunfield and orchards**: Built `Sunfield` with `16` rows and `95` harvest sites across `22` verified block probes. Harvested `minecraft:apple` from row 11 and `techarium:pear` from row 12 while the full 16x16 `orchard_trunk` and 4-tier rounded `orchard_bough` dome stayed standing and fruiting boughs regrew from stage `0`.
- **Direct harvest and Farmer automation**: Harvested potatoes via accessible `/techarium use` and single-click `use-on-block`, harvested overhead kiwi and upright tomato vines, and ran Farmer 1 to harvest, replant row 2, and deliver `2` potatoes to the crate.
- **World kitchen, custom sandwiches, diet, and strains**: Placed `techarium:wok` and `techarium:steamer` on Sunfield, steamed `2` Mantou, stir-fried `1` Tomato Egg Stir Fry, and crafted a `Cooked Beef Mantou Sandwich` on a real Crafting Table with live dynamic tooltip and `minecraft:glass_bottle` remainder. Eating both dishes updated `/techarium diet` to `Grain 62 Protein 90 Vegetable 90 Fruit 34 DairyOil 34 SpiceFerment 62 Balanced 4/6 Tier 1 Tasted 1/637 dishes` (`1/71` Chinese). Promoted Potato to `Selected Vigorous Potato` via `/techarium select potato vigorous`.
- **Wave 3 living estate, spatial zones, and nursery grafting**: Cooked `4` `techarium:animal_feed` at the Mill and `4` `techarium:fish_feed` at the Counter. Placed `techarium:trough`, `techarium:fishery`, and `techarium:nursery` on Sunfield with a sunken depth-2 pond and live cows, sheep, chickens, cod, and bees. Verified `/techarium estate` (`Zones: 1 pasture, 1 pond, 2 apiary`), all four live block status cards (`pen 240t · 90% comfort`, `pond 1w d2 · 32% health`, `forage 21 (2 kinds)`), and all five pantry payouts (`milk_bucket`, `compost`, `white_wool`, `egg`, `honey_bottle`, `honeycomb`, `cod`). Crafted a Carrot x Potato graft with cow-produced compost, planted `techarium:crop_carrot_0` with the Farm Wrench, and verified Carrot promoted to `Selected Vigorous Carrot`.
- **Seed Market, mixed rows, and saves**: Refused disabled `techarium:cocoa`, paged the Seed Market to trade wheat and emerald for beetroot seeds, rice seeds, and blueberry cuttings, and improved the same Survival potato bed from Open field (`1,198` ticks, `2` potatoes) to Thriving farm (`802` ticks, `4` potatoes). Post-exit save inspection verified the 4-key `Ledger` (`schema`, `serial`, `plots`, `diets: 1`), `Sunfield` (`16` rows, `95` sites, `1` worker, `0` pending), and `Plot 2` (`3` rows, `5` sites, `0` pending).
