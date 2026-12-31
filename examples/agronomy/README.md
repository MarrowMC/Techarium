# Agronomy showcase preset

This optional pack enables the full `rules.agronomy` suite on top of the base catalog. Base Techarium keeps ecological penalties and plant hazards off so first plots stay forgiving. Use this preset for packs that want crop rotation, weeds, mulch, drought stress, and rot.

## Enabled agronomy knobs

The [rules layer](rules.json) sets `id` to `techarium:agronomy` and turns on every agronomy switch. The table below lists each knob, its preset value, its valid range, and its role.

| Knob | Preset | Range | Effect |
| --- | ---: | --- | --- |
| `allow_grades` | `true` | bool | Allows promoting crops through named strains. |
| `botanical_pollination` | `true` | bool | Gates insect-pollinated crops on bees or pollen brushes. |
| `legume_nitrogen` | `true` | bool | Lets nitrogen-fixing legumes enrich nearby beds. |
| `soil_depletion` | `true` | bool | Drains bed fertility on harvest and rewards fallow recovery. |
| `weeds` | `true` | bool | Grows weeds on active beds until cleared. |
| `weed_spread` | `true` | bool | Lets neglected weeds spread to neighboring beds. |
| `plant_hazards` | `true` | bool | Activates drought stress, lethal stress, and blight hazards. |
| `blight_spread` | `true` | bool | Lets blighted sites infect adjacent plants. |
| `grade_select_cost` | `4` | `1..64` | Harvest items spent to select the next crop strain. |
| `grade_max` | `3` | `0..3` | Highest strain tier (`0` Wild to `3` Heirloom). |
| `soil_drain_per_harvest` | `25` | `0..100` | Fertility points drained from a bed per harvest. |
| `soil_fallow_recovery` | `5` | `0..100` | Fertility points recovered while a bed sits fallow. |
| `crop_rotation_penalty` | `20` | `0..100` | Extra fertility penalty for repeating the same crop. |
| `weed_interval_ticks` | `800` | `100..100000` | Active ticks between weed growth checks. |
| `mulch_suppression` | `75` | `0..100` | Percent reduction in weed chance on mulched beds. |
| `drought_stress_ticks` | `1200` | `100..100000` | Active dry ticks before a plant gains drought stress. |
| `lethal_stress` | `4` | `0..5` | Stress level that kills a plant (`0` disables death). |
| `overripe_rot_ticks` | `4800` | `0..100000` | Active ripe ticks before unpicked fruit rots (`0` disables rot). |

## Build with this preset

Stage or build Techarium from the repository root with `--pack examples/agronomy`.

```bash
bash tools/stage.sh --pack examples/agronomy
bash tools/build.sh --pack examples/agronomy
```

See [docs/modpack-api.md](../../docs/modpack-api.md) for layering partial `rules.agronomy` overrides with other packs. See [docs/gameplay.md](../../docs/gameplay.md) for player guidance on named strains, mulching, weeding, and Farmer weed jobs.
