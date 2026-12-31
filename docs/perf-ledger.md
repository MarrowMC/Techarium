# Performance ledger

This ledger records measured performance experiments, cache verdicts, and worker-scaling ceilings for Techarium. Every candidate was measured with `perf.py ab` pinned to like cores on a quiet host and reverted unless it cleared the 5.0% bar with identical decoded output.

## Machine card and baseline

Benchmark host: `spark-1672` (`NVIDIA_DGX_Spark`, Linux ARM64, Cortex-X925 and Cortex-A725). Fast cores `15-19` share a 16 MB L3 cache and are used via `--pin 15-19` on every run.

The table below lists the hardware latencies measured by `perf.py card`.

| Operation | Measured cost |
| --- | ---: |
| Sequential read | 0.22 ns |
| Scattered independent read | 6.65 ns |
| Chained pointer read | 127.71 ns |
| Alloc and free | 7.06 ns |
| Branch misprediction | 3.89 ns |

Before optimization, `BLOOD_NO_VERDICT_CACHE=1 blood test --slowest 10` finished 51 tests in 14.87 s CPU time. The slowest test, `showcase.showcase renders and audits`, took 1482 ms (14x slower than the next test). On cores `15-19`, `showcase` took 169 ms (72% of total), `assemble` 26 ms (11%), `farm-art` 18 ms (8%), and `items` 16 ms (7%). Remaining stages (`ui-art`, `registry`, `farmer-art`) took 1 to 2 ms each.

An A-vs-A check on 3x `showcase` gave 0.521 s median, 1.0% spread, and verdict `NOISE` (twice the spread is 2.1%, well below the 5.0% bar).

After the World Culinary expansion and art compilers, the repo holds 139 tests, 732 recipes, 102 active crops, and 16 showcase PNGs. A fresh baseline on cores `15-19` took 513.9 ms across all CLI stages. `items` took 144.7 ms (28.2%), `assemble` 115.8 ms (22.5%), and `showcase` 108.7 ms (21.2%). Remaining stages took 49.3 ms for `check-assets`, 43.8 ms for `farm-art`, and 29.1 ms for `check-docs`. An A-vs-A check on the `assemble`, `farm-art`, and `items` core pinned to `16-19` gave 0.339 s median and 0.5% spread (`NOISE`, threshold 1.1%). After test-suite hardening and Wave 3 Living Estate, the repo holds 182 workspace tests across 30 test files plus 2 inline host tests (184 total). Recipe count is now 734, with 102 active crops and 16 showcase PNGs.

## Recorded tries

### 2026-12-28 - showcase-hoist-open-zip - rejected
- target: `tools/showcase/renders.blood:265` and `tools/showcase/font.blood:393`
- cause: cause 1 (too much work), opening the 41 MB vanilla JAR central directory 22 times and rebuilding showcase blocks and Farmer textures across sheets
- predicted: +6% to +10% off 3x `showcase` by parsing the JAR directory once and sharing block and Farmer maps
- measured: paired gain +4.8%, +2.7%, +4.2% (overall +3.6%, spread 1.5%), worst run +4.6%, memory -3.8%, verdict `BELOW BAR`, reverted
- retry only if: the remaining `showcase` time shrinks below 40 ms so a 15 ms ZIP-parse cut clears 5.0%

### 2026-12-28 - ui-color-zero-alloc - rejected
- target: `tools/ui_art/palette.blood:78` and `tools/showcase/ui_map.blood`
- cause: cause 5 (allocator), rebuilding the 54-entry color `Map` on every `ui_color` call
- predicted: +5% to +8% off 3x `showcase` by replacing `Map` allocations with a direct `match`
- measured: paired gain +2.1%, +2.2%, +2.7% (overall +2.2%, spread 0.5%), worst run +2.3%, memory +0.0%, verdict `BELOW BAR`, reverted
- retry only if: `ui_color` call share rises above 6% of total `showcase` run time

### 2026-12-28 - showcase-hoist-world-scrim - kept
- target: `tools/showcase/ui_audit.blood:116` (`ui_composite_world`)
- cause: cause 1 (too much work), running `alpha_over` per pixel across 594k pixels per world sheet (47.5% of total `showcase` time in `strace -r`)
- predicted: +15% to +25% off 3x `showcase` by pre-blending the scrim and drop-shadow once per gradient row (984x fewer divisions per sheet)
- measured: paired gain +17.1%, +16.7%, +17.1% (overall +16.9%, spread 0.4%, 0.524 s to 0.435 s), worst run +16.7%, CPU -16.8%, memory +0.0% (50 MB), 15/15 PNGs pixel-identical, verdict `KEPT`
- retry only if: already kept. Revisit only if `ui_composite_world` switches to a non-uniform backdrop

### 2026-12-28 - kit-image-stride-loops - kept
- target: `tools/kit/image.blood:67` (`fill_impl`, `blit_impl`, `scale_nearest`)
- cause: cause 1 and cause 4 (too much work and branch overhead), per-pixel bounds checks, `Rgba` copies, and full `alpha_over` calls inside hot raster loops
- predicted: +20% to +35% off 3x `showcase` by pre-clipping linear byte strides, fast-pathing alpha 0 and 255 in `blit_impl`, and row-replicating `scale_nearest`
- measured: paired gain +31.9%, +32.7%, +32.9% (overall +32.7%, spread 1.3%, 0.437 s to 0.294 s), worst run +32.0%, CPU -32.7%, memory -0.3% (50 MB), 15/15 PNGs pixel-identical, verdict `KEPT`
- retry only if: already kept. Further gains require SIMD intrinsics not yet exposed in Blood

### 2026-12-28 - showcase-hoist-open-zip-retry - rejected
- target: `tools/showcase/renders.blood:265` and `tools/showcase/font.blood:393`
- cause: cause 1 (too much work), retried after Try 3 and Try 4 cut the denominator by 44%
- predicted: +5% to +7% off the smaller 0.294 s `showcase` baseline
- measured: paired gain +0.3%, +0.9%, +2.9% (overall +0.9%, spread 1.4%), memory -0.2%, verdict `NOISE`, reverted
- retry only if: the vanilla JAR shrinks or PNG DEFLATE time drops so central-directory parsing exceeds 6% of total time

### 2026-12-28 - kit-image-composite-region - rejected
- target: `tools/kit/image.blood:159` (`Image.crop`), `tools/kit/image.blood:203` (`Image.resize_nearest`), and `tools/showcase/ui_chrome.blood:125` (`ui_nine_slice`)
- cause: cause 5 (allocator), eliminating temporary crop and resize images inside 9-slice panel blits
- predicted: +6% to +12% off 3x `showcase` by compositing atlas sub-rectangles directly into the target canvas
- measured: paired gain +3.9%, +4.8%, +4.7%, +4.2%, +5.1% (overall +4.7%, spread 2.7%, CPU -4.2%, memory -0.1%, flagged below setup resolution), verdict `NOISE`, reverted
- retry only if: `ui_nine_slice` grows to more than 10% of total `showcase` time

### 2026-12-28 - showcase-cumulative-base-to-try4 - kept
- target: `tools/showcase/ui_audit.blood` and `tools/kit/image.blood` (combined Try 3 and Try 4 vs baseline)
- cause: combined reduction of per-pixel alpha blending, bounds checks, and integer scaling overhead
- predicted: +43% to +45% off 3x `showcase` (1.78x faster)
- measured: paired gain +43.5%, +44.7% (overall +44.1%, spread 1.2%, 0.525 s to 0.296 s, 1.79x faster), best run +44.2%, +45.0%, worst run +43.5%, +43.6%, CPU -43.8%, memory -0.3% (50 MB), 15/15 PNGs pixel-identical, verdict `KEPT`
- retry only if: stopping condition reached. Remaining 98.5 ms is 51% stdlib DEFLATE (520 MB/s), 17% reading the 41 MB vanilla JAR (2.5 GB/s), and 32% spread across sub-5% stages that cannot clear the 5.0% bar

### 2026-12-30 - kit-staged-direct-writes - kept
- target: `tools/kit/fs.blood` (`write_staged_bytes`, `write_staged_text`), `tools/items/build.blood:334`, and `tools/farm_art/pack.blood:274`
- cause: cause 1 and cause 6 (wasted syscalls), running atomic temp-file renames (`renameat`, `getrandom`, `getpid`) plus double `ensure_parent` calls on 4,737 files inside an ephemeral staging dir (80 ms kernel time in `strace -c`)
- predicted: +14% to +20% off 2x stage core by pre-creating output dirs once and writing directly via `std.sys.Fs.open(.Truncate)`
- measured: paired gain +12.0%, +10.2% on 2x stage core pinned to `16-19` (overall +11.7%, spread 1.5%, 0.671 s to 0.595 s), best run +11.5%, +10.9%, worst run +11.1%, +2.0%, CPU -11.3%, memory -0.1% (64 MB), 4,878/4,878 staged files SHA-256 identical, verdict `KEPT`
- retry only if: already kept. Atomic `write_bytes` and `write_text_file` remain intact for user-facing outputs

### 2026-12-30 - kit-zip-read-at-names - kept
- target: `tools/kit/zip_file.blood` (`list_zip_names_file`) and `tools/pack/unlocks.blood:8`
- cause: cause 1 and cause 3 (too much work and memory), reading all 41 MB of `minecraft-26.4.1-client.jar` into RAM solely to list Central Directory entry names (~300 KB)
- predicted: +6.5% to +8.5% off 2x stage core and -60% peak RSS by scanning only the ZIP tail and Central Directory via `std.sys.Fs.read_at`
- measured: paired gain +6.9%, +8.1% on 2x stage core pinned to `16-19` (overall +7.4%, spread 0.9%, 0.583 s to 0.540 s), best run +7.9%, +7.2%, worst run +5.4%, +7.5%, CPU -7.3%, memory -62.4% (64 MB to 24 MB), 4,878/4,878 staged files SHA-256 identical, verdict `KEPT`
- retry only if: already kept. Revisit only if Blood adds zero-copy archive indexing faster than `read_at`

### 2026-12-30 - kit-zip-read-at-entries - kept
- target: `tools/kit/zip_file.blood` (`read_zip_entries_file`), `tools/showcase/font.blood:118`, and `tools/showcase/renders.blood:358`
- cause: cause 1 and cause 3 (too much work and memory), loading the full 41 MB vanilla JAR and re-parsing its directory 22 times to extract 23 files (~150 KB total)
- predicted: +15% to +22% off 3x `showcase` and -60% peak RSS by reading only the Central Directory and 23 local payloads via `std.sys.Fs.read_at`
- measured: paired gain +23.2%, +22.9% on 3x `showcase` pinned to `16-19` (overall +23.1%, spread 0.2%, 0.326 s to 0.250 s, 83.5 ms per run), best run +23.6%, +22.8%, worst run +23.9%, +22.8%, CPU -23.1%, memory -58.3% (50 MB to 21 MB), 16/16 PNGs SHA-256 identical, verdict `KEPT`
- retry only if: stopping condition reached. Post-C3 single-run breakdown is `items` 110 ms, `assemble` 90 ms, `showcase` 80 ms, `farm-art` 30 ms, with remaining work split across stdlib DEFLATE, JSON parsing, and mandatory file writes

## Cache verdicts

The table below summarizes every cache reviewed under `perf-cache-verdict`.

| Cache | Hit rate `h` | Work `W` vs lookup `L` | Memory and staleness | Verdict |
| --- | ---: | --- | --- | --- |
| `Region.field` (`mod/src/server/session.blood:25`, `mod/src/server/active.blood:23`) | 0.90 | `W` ~200 to 1000 us (1000+ host `get_block` calls and BFS) vs `L` 0.22 ns (`Option<Field>` read), break-even 5.8 ns | ~24 KB per active plot on one server thread. Invalidated by `changed_land` block ring, `pause_plot`, and 40-tick TTL | **KEEP** |
| Proposed `ui_color` memo table | ~0.98 | `W` ~2.2% of `showcase` total (measured in Try 2) | Rebuilding or hashing string keys fails the 5.0% bar | **DO NOT ADD** |
| Proposed ZIP entry map cache | ~0.95 | `W` ~0.9% of `showcase` total (measured in Try 5) | Below noise floor on 23 JAR lookups | **DO NOT ADD** |

For `Region.field`, all three cheaper alternatives fail. Work cannot hoist across server ticks, and host `WorldRead.get_block` FFI calls cannot vanish inside a tick. Live player-edited plots also cannot be precomputed at load time.

## Worker scaling verdict

For the full staging pipeline (`assemble`, `farm-art`, `items`, `farmer-art`, `ui-art`, `registry`, `showcase`), `assemble`, `registry`, and serial I/O represent a 28.0% unshared floor. Running `perf.py ceiling --serial 28 --workers 2,4,8` gives an Amdahl ceiling of 1.56x for 2 workers (78% efficiency), 2.17x for 4 workers (54%), 2.70x for 8 workers (34%), and 3.57x maximum.

Parallelizing `showcase` would also copy the 41 MB vanilla JAR buffer per worker (`+41 MB` per lane), add allocator contention, and increase total CPU time. Single-threaded `perf-less-work` and `perf-data-shape` changes already achieved 1.79x on `showcase` while cutting CPU time by 43.8% and memory by 0.3%. Verdict: **DO NOT PARALLELIZE**.
