# Techarium base art and UI spec

Every texture, block model, robot rig, and GUI widget in Techarium follows one cohesive visual base. Production assets come from single-source canonical Blood generators under `tools/`: [tools/kit/palette.blood](../tools/kit/palette.blood), [tools/kit/contracts.blood](../tools/kit/contracts.blood), [tools/farm_art/](../tools/farm_art/), [tools/items/](../tools/items/), [tools/farmer_art/build.blood](../tools/farmer_art/build.blood), [tools/ui_art/build.blood](../tools/ui_art/build.blood), and [tools/registry/build.blood](../tools/registry/build.blood). The PNGs in [design/base/renders/](../design/base/renders/) form a thin showcase rendered directly from `tools/` by [tools/showcase/](../tools/showcase/) so art never forks. All UI screens draw through the shared Marrow kit in [mod/src/ui/kit.blood](../mod/src/ui/kit.blood) and [mod/src/ui/map_palette.blood](../mod/src/ui/map_palette.blood).

This spec exists to prevent visual drift and generic AI-generated UI clutter. It locks the palette, geometry constraints, Farmer anatomy, Marrow UI atlas, and typography rules before bulk asset production begins.

## Showcase renders in design/base

The table below maps each showcase render group in [design/base/renders/](../design/base/renders/) to the Blood package that draws it. Rebuild the full set with `.toolchain/techarium-tools showcase`.

| Render group | Source package | What it shows |
| --- | --- | --- |
| `palette.png` | [tools/showcase/](../tools/showcase/) over [tools/kit/palette.blood](../tools/kit/palette.blood) | 9 locked material ramps with vanilla JAR readers. |
| `items_hotbar.png`, `world_culinary.png` | [tools/showcase/](../tools/showcase/) over [tools/items/](../tools/items/) and [tools/farm_art/](../tools/farm_art/) | Hero 16x16 items, 30 world dishes on Minecraft inventory slots, wok, steamer, and orchard blocks. |
| `sunfield_blocks.png`, `sunfield_harvest.png`, `sunfield_living.png` | [tools/showcase/](../tools/showcase/) over [tools/farm_art/](../tools/farm_art/) | Canonical textures, models, and projection. |
| `farmer_turntable.png`, `farmer_scale.png` | [tools/showcase/](../tools/showcase/) over [tools/farmer_art/](../tools/farmer_art/) | Option A Linen and Copper textures and 21 parts. |
| `ui_atlas.png`, `ui_desk_map.png`, `ui_desk_market.png`, `ui_guide.png`, `ui_map_layers.png`, `ui_widgets.png` | [tools/showcase/](../tools/showcase/) over [tools/ui_art/](../tools/ui_art/) | Field Desk, Market, Field Almanac, map layers, and HUD toast. |

Open [design/base/ui_preview.html](../design/base/ui_preview.html) to inspect the reference UI renders beside the live in-game captures from `proof/`.

## Daylight color ramps

All world assets share the 9 calibrated material ramps in [tools/kit/palette.blood](../tools/kit/palette.blood). Every ramp shifts from a cooler shadow hue toward a warmer sunlit highlight while staying matched to Minecraft 26.4.1 Plains brightness. Never use pure black `#000000`, pure white `#ffffff`, or high-chroma neon accents.

The table below lists the 9 ramps and their target use across blocks, crops, and items.

| Ramp key | Shadow to highlight | Primary surfaces |
| --- | --- | --- |
| `oak_wood` | `#3a2519` to `#d1ad6d` | Crates, Seed Market carpentry, trellis posts and beams, UI frames. |
| `brick_clay` | `#683232` to `#d08264` | Oven masonry and terracotta accents. |
| `hearth_slate` | `#1b1a1d` to `#747372` | Oven deck, forged iron grates, tool steel. |
| `copper` | `#542923` to `#eec486` | Trellis fittings, Farmer pauldrons and ear-dials, UI pins. |
| `foliage` | `#1e3824` to `#87b540` | Hedges, kiwi canopy, tomato and vine foliage. |
| `market_cloth` | `#254d38` to `#d8caa8` | Seed Market awning, emerald weave, sun-warmed linen trim. |
| `living_soil` | `#28150c` to `#b08358` | Soil Bed furrows and subsoil bridging cleanly into `minecraft:dirt`. |
| `produce_red` | `#680f20` to `#f69c7c` | Focal red produce such as tomatoes and ripe berries. |
| `produce_gold` | `#72491e` to `#ebd074` | Focal golden crops such as barley and ripe grain. |

## Items and vanilla rule

Vanilla Minecraft items stay completely untouched. Never replace or redraw vanilla apples, potatoes, carrots, wheat, shears, compasses, clocks, pies, or vanilla crop stages.

Mod-specific items compile through the data-driven pure-Blood sprite pipeline under [tools/items/](../tools/items/). External art sources live in [tools/items/art/](../tools/items/art/). They split into semantic materials (`materials.json`), indexed part masks (`parts/`), layered presets (`presets.json`), item specs (`items/`), and standalone 16x16 PNG overrides (`overrides/`). [tools/kit/oklch.blood](../tools/kit/oklch.blood) derives hue-shifted Jappa ramps anchored to the 9 locked material ramps. [tools/showcase/](../tools/showcase/) renders the six showcase heroes (`tomato`, `kiwi`, `barley_seeds`, `pruning_shears`, `surveyor`, `apple_pie`) and 30 world dishes:

- Keep crisp 1px dark hue-shifted outlines around silhouettes with clean 1px slot margins and automatic contact shading.
- Light forms from top-left with a chroma bell curve: cool deep shadow, vivid midtone, and warm specular peak.
- Size items cleanly inside the 16x16 frame so they read at 1x and 2x hotbar scale beside vanilla food and tools.

## Blocks and crop geometry

Blocks sit cleanly in a vanilla Minecraft world without noisy micro-voxels or floating parts. Follow the canonical generators under [tools/farm_art/](../tools/farm_art/):

- **Full-cube blocks stay 1-element cubes.** Blocks like `oven`, `crate`, and `hedge` use standard 16x16x16 block geometry with depth painted cleanly in the texture rather than carved 3D fireboxes or floating flames.
- **Soil Beds use flush 15px height.** `soil_bed` sits at `0..15` vertically like vanilla farmland, with damp furrowed loam on top and subsoil sides that meet `minecraft:dirt` without a dark cliff.
- **Seed Market is 2 blocks tall.** `seed_market` uses one tall declarative model spanning `y=0..32` in [tools/farm_art/art/blocks.json](../tools/farm_art/art/blocks.json) (counter, seed bins, burlap sack, tall honey-oak posts, striped emerald-linen awning, valance, and sign) so a player or villager stands comfortably behind the counter.
- **Trellises and pergolas show real joinery.** `trellis` and `trellis_beam` use chamfered oak posts, copper straps, and training wires. Hanging canopy vines (`kiwi`, `grape`, `gourd`) hug the beam with a thin runner and airy 2D crossed curtains compiled by [tools/farm_art/botany.blood](../tools/farm_art/botany.blood) from [tools/farm_art/art/stamps.json](../tools/farm_art/art/stamps.json) and [tools/farm_art/art/crops.json](../tools/farm_art/art/crops.json), modeled on vanilla cave vines with zero chunky 3D hanging boxes.
- **Orchard trees match Plains forest craft.** `orchard_trunk` is a full 16x16 vertical-grooved bark column (`orchard_trunk.png` in [tools/farm_art/art/textures/](../tools/farm_art/art/textures/)). `orchard_bough` is a 1-element cutout leaf cube (~24% open sky holes, zero interior bars) forming a rounded 4-tier crown (`h=2..5`). All 22 fruiting tree boughs (`crop_<tree>_<0..3>`) are single cutout leaf cubes with species blossoms and fruit stamped from [tools/farm_art/art/stamps.json](../tools/farm_art/art/stamps.json) directly into the foliage, matching vanilla flowering azalea craft.
- **World kitchen stations and dishes stay cohesive.** `wok`, `steamer`, `fryer`, and all architectural blocks compile declaratively through [tools/farm_art/blocks.blood](../tools/farm_art/blocks.blood) and [tools/farm_art/art/](../tools/farm_art/art/) (`materials.json`, `stamps.json`, `crops.json`, `blocks.json`, and 16x16 PNGs in `textures/`). Global produce, planting items, pantry staples, and all world dishes compile through [tools/items/compositor.blood](../tools/items/compositor.blood) and [tools/items/art/](../tools/items/art/) with zero pure black or pure white pixels.
- **Ground crops and bushes use crisp 2D cutout planes.** Row crops (`root`, `field`, `wet`, `vine`) use vanilla `#` 4-plane geometry rooted flush at `y=-1..15` into 15px beds, and berry bushes use rounded crossed foliage modeled on sweet berry bushes with zero 3D fruit cubes or wooden sticks.

## Farmer robot rig

The approved Farmer finish is **Option A: Linen and Copper** in [tools/farmer_art/build.blood](../tools/farmer_art/build.blood). It keeps the exact 21-part GTRobots articulated hierarchy and `18 px/block` scale (`~1.16` blocks tall) used by `draw.blood`, `pose.blood`, and `farmer.bin`. At this scale it fits 1-block lanes and clears the 3-block overhead pergola. Staging bakes `farmer.bin` through `.toolchain/techarium-tools farmer-art`.

Key anatomy and finish rules:

- **Chassis**: Warm sun-bleached linen enamel (`#7c7262` to `#e4dac1`) so `/techarium worker color <RRGGBB>` multiply tints read cleanly without muddying into dark brown.
- **Hardware**: Hammered copper pauldrons, ear-dials, and fasteners (`copper` ramp) with dark-slate crawler treads and telescoping brass forearms.
- **Face and hat**: Recessed dark-slate visor with friendly seafoam eyes (`#72e0b6` / `#dcfff0`) and a woven straw hat tilted `-5°` cleanly above the visor so the face always reads from eye level.
- **Garments and cargo**: Pixel-painted botanical forest-emerald gardener's apron with stitched sprout badge on the chest, paired with a honey-oak harvest crate mounted on the back.

## In-game UI system

All Techarium screens draw through Marrow's native sprite and item primitives (`Ui.sprite`, `Ui.item`) using the 256x256 atlas built by [tools/ui_art/build.blood](../tools/ui_art/build.blood) and Minecraft 26.4.1's `assets/minecraft/textures/font/ascii.png` bitmap font.

The UI separates surfaces by physical material instead of repeating one beige panel everywhere:

- **Field Desk and Seed Market**: Honey-oak outer carpentry frame (`#936b3c`) around a calm honed garden limestone worktop (`#dbd8d0`, low chroma) with cool-neutral mineral item slots (`#9a968e`) so warm golden crops pop by simultaneous contrast.
- **Plot Map**: Pinned deckled parchment inside a recessed cedar tray, using monotonic luminance tiers across tiles plus shape cues (including the sunlit leafy crown and oak trunk marker for orchard trunks) for readability.
- **Field Almanac (`G`)**: Botanical forest-cloth hardcover (`#36664b`) framing clean rag-ivory paper spreads (`#f5f0e2`) with curled page corners and brass clasps.
- **HUD Toast**: Exact 32px vanilla `toast/recipe.png` geometry with 2px notched corners, uniform 2px honey-oak rim, limestone face, and 16x16 item slot.
- **Primary action color**: Restrained botanical emerald (`#2f6343`) is reserved for the single primary call to action (such as Buy 2) and positive status text.

## Gridlines and anti-slop rules

Every new or updated screen must pass optical alignment and anti-slop checks before shipping:

- **Single-bevel Mojang button anatomy**: Model buttons directly on vanilla `stonecutter/recipe.png` (1px dark hairline border, clean 1px inner top-left highlight and bottom-right shade). Never draw chunky double-layered extruded button bases.
- **Optical ink centering**: Measure actual drawn glyph ink (`measure_text - 1px` to strip the trailing advance space) and use odd button heights (`15px`, `17px`, `19px`) for the 7px cap height of `ascii.png` so labels center within `<= 1px` horizontally and vertically.
- **Named shared rails**:
  - **Field Desk (`478×300`)**: Protruding Creative-style tabs occupy `y = 0..20` (`3px` gaps, shared label baseline `y + 8`). All interior content (header, divider, summary, map/list well, notice, footer buttons, and pagination) locks to `[x + 12 .. x + w - 12]`. Hide pagination on single-page screens.
  - **Field Almanac (`446×282`)**: Outer cloth rail `[x + 8 .. x + w - 8]` shared by header controls, chapter tabs, paper spread, and footer hints. Both paper leaves use `8px` inner rails (`+8`, `-8`) with viewport height snapped to whole `12px` text lines so no line clips mid-row.
  - **Field Notes (`368×252`)**: `29px` cloth header band (`15px` controls centered at `y + 7`, zero seam bleed into paper), paper `[x + 8 .. x + w - 8]`, and all interior content locked to `[x + 16 .. x + w - 16]`.
  - **HUD Toast (`176×32`)**: Mojang 2px notched corners, `18×18` mineral slot at `(x + 7, y + 7)` with centered `14×14` icon at `(x + 9, y + 9)`, title at `y + 7`, body at `y + 18` matching vanilla recipe toasts.
- **Zero decorative accent bars**: Never add colored stripes along the left, top, or bottom edge of cards, tabs, or toasts. Use protruding Creative-style tabs and 1px hammered-copper selection borders instead.
- **Plain, scannable copy**: Never use middot (`·`) metadata chains, em dashes, diamond dividers, sci-fi corner brackets, or pill-badge clutter. Write direct labels and real catalog numbers.
- **Contrast floor**: Maintain at least 4.5:1 WCAG contrast on every readable text label (current base achieves 5.34:1 to 13.74:1).
