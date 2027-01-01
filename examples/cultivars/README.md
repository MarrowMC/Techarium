# Tomato cultivars

Give a cook a choice between two tomatoes. Early fruit arrives sooner. Late vines produce more per picking. Both vines use the ordinary trellis, and both return `techarium:tomato` for every recipe that calls for tomato.

| Cultivar | Kitchen Counter batch for 2 packets | First / repeat in ticks | Yield per site |
| --- | --- | ---: | ---: |
| Early Tomato | 1 tomato + 1 wheat seed · 200 ticks | 1,400 / 700 | 1–2 |
| Late Tomato | 1 tomato + 1 bone meal · 300 ticks | 2,300 / 1,100 | 2–4 |

Each cultivar has an ID and fixed growing times. The player picks a line by saving seeds at the counter. There is no breeding step or stat roll. The base pack ships without this add-on.

## Build the layer

From the project root with Blood v0.0.29 installed, run

```bash
bash tools/pack/blood-addon.sh examples/cultivars/crop.blood build/example/cultivars-crops.json
bash tools/build.sh --pack build/example/cultivars-crops.json --pack examples/cultivars
```

The [Blood definition](crop.blood) calls `farm.register_crop` twice. Both lines use the vine preset. The second layer adds [two batches](recipes.json). Keep ordinary tomatoes, the kitchen and the counter available so the grower can start a line.

## Stock and propagation

`techarium:early_tomato_seeds` and `techarium:late_tomato_seeds` have explicit counter recipes. This keeps them out of automatic starter crafts, harvest-to-seed crafts and the Seed Market. The market still offers the ordinary tomato. Each variety needs its own planting item and crop path, while sharing a harvest item keeps the kitchen recipes simple.
