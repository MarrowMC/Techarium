# Techarium live Minecraft 26.4.1 proof album

This directory holds original final-stage screenshots and verification receipts from one continuous headless Minecraft Java 26.4.1 visit running [dist/techarium.clot](../dist/techarium.clot). Open [index.html](index.html) to browse the curated 37-frame album offline.

## Visit summary

The table below reports exact metrics read from [results.json](results.json) and [captures.json](captures.json).

| Check | Measured result |
| --- | --- |
| Minecraft / Marrow | Minecraft Java `26.4.1`, Blood `0.0.26`, Marrow `0.3.25`, Echo `0.4.0`, Vessel `0.0.3` |
| Pack SHA-256 | `b31b0560b0c0f07473f8aabbdcbcd6d950a3bbb54735d70cf813ca60d595befe` (`7,495,296` bytes) |
| Driver checks | `69/69` passed (`relaunch=false`, exit code `0`, `clean_exit: true`) |
| Runtime health | `13` active mods, tick `4,684`, frame `14,141`, `0` traps, `0` quarantines, `0` dropped commands |
| Busy refusals | `0` declined commands or retries across the entire session |
| Captures | `37` curated original PNG frames kept from the `124`-frame visit in [index.html](index.html) |

## Verified gameplay behaviors

Every action used public player controls, real survival inventory checks, and committed `MSAV1` world saves verified after JVM exit.

- **Field Almanac and Field Desk**: Opened with `G` and `K`. Verified all 6 Almanac chapters, Field Notes checklist, all 7 Field Desk tabs (`Map`, `Rows`, `Farmers`, `Pantry`, `Kitchen`, `Orders`, `Market`), and `302/732` equipped Sunfield recipes without blocking on pending crop updates.
- **Sunfield and orchards**: Built `Sunfield` with `16` rows and `95` harvest sites across `22` verified block probes. Harvested `minecraft:apple` from row 11 and `techarium:pear` from row 12 while the full 16x16 `orchard_trunk` and 4-tier rounded `orchard_bough` dome stayed standing and fruiting boughs regrew from stage `0`.
- **Direct harvest and Farmer automation**: Harvested potatoes via accessible `/techarium use` and single-click `use-on-block`, harvested overhead kiwi and upright tomato vines, and ran Farmer 1 to harvest, replant row 2, and deliver `2` potatoes to the crate.
- **World kitchen, custom sandwiches, diet, and strains**: Placed `techarium:wok` and `techarium:steamer` on Sunfield, steamed `2` Mantou, stir-fried `1` Tomato Egg Stir Fry, and crafted a `Cooked Beef Mantou Sandwich` on a real Crafting Table with live dynamic tooltip and `minecraft:glass_bottle` remainder. Eating both dishes updated `/techarium diet` to `Grain 62 Protein 90 Vegetable 90 Fruit 34 DairyOil 34 SpiceFerment 62 Balanced 4/6 Tier 1 Tasted 1/637 dishes` (`1/71` Chinese). Promoted Potato to `Selected Vigorous Potato` via `/techarium select potato vigorous`.
- **Seed Market, mixed rows, and saves**: Refused disabled `techarium:cocoa`, paged the Seed Market to trade wheat and emerald for beetroot seeds, rice seeds, and blueberry cuttings, and improved the same Survival potato bed from Open field (`1,203` ticks, `2` potatoes) to Thriving farm (`802` ticks, `4` potatoes). Post-exit save inspection verified the 4-key `Ledger` (`schema`, `serial`, `plots`, `diets: 1`), `Sunfield` (`16` rows, `95` sites, `1` worker, `0` pending), and `Plot 2` (`3` rows, `5` sites, `0` pending).
