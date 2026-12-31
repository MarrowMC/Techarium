# Miniaturization protocol for advanced packs

Miniaturization is disabled by default. Base Techarium has no compression machine, conversion command, power account, or external item port. A downstream technology modpack supplies the machine, UI, power system, and durable writer, while Techarium provides the ownership journal and simulation hooks.

The physical plot and its stored miniature share one live `farm.Plot.garden`. Stored farms run without loaded source chunks and accumulate zero offline elapsed time. Every tick of stored work is explicitly paid for under a verified contract.

## Architecture and boundaries

Keep conversion disabled until a host mod can durably order world saves, block edits, receipts, and account debits together. Blood checks cannot turn unordered Minecraft writes into an atomic transaction.

The table below shows what becomes active at each integration level.

| Integration layer | What is active |
| --- | --- |
| Base Techarium | Physical farming only. Transfer structs in [mod/farm/src/transfer/](../mod/farm/src/transfer/) remain inert. |
| Pack layer (`examples/miniature-provider/`) | Sets `allow_miniature: true` and names a provider token. Still exposes no conversion action. |
| Pack plus Marrow service | Stock [mod/src/integration/installed.blood](../mod/src/integration/installed.blood) purchases 4-tick turns for already stored plots. |
| Full host mod plus `TECHARIUM_ADAPTER` | Enables physical capture, compression, paid turns, restoration, and interrupted-write recovery. |

## Custody contract and state machine

The transfer contract lives in [mod/farm/src/transfer/contract.blood](../mod/farm/src/transfer/contract.blood), [custody.blood](../mod/farm/src/transfer/custody.blood), and [effects.blood](../mod/farm/src/transfer/effects.blood). Each plot owns one `farm.Custody` record persisted beside `farm.Plot`, never inside a removable machine item.

Key ownership invariants:

- **Single authority**: Every physical tick, interaction, and inventory port gates on `custody.physical()`. During transfer, authority is `.Frozen` and both sides stop.
- **No saved capability**: `farm.TransferTerms` is rebuilt fresh from live server checks on every transaction. `TransferTerms.permits(owner)` requires pack approval, matching provider token and version, verified owner, online host, and ordered storage.
- **Immutable installation contract**: `TransferHost` pins `provider`, `version`, `id`, `rules`, `resource`, `per_tick`, and `max_ticks`. Changing rules or tariff suspends stored turns until the original contract returns or a migration runs.
- **Footprint integrity**: `TransferPlan` records up to `65,536` unique cells (`TRANSFER_CELL_LIMIT`), each with explicit `installed` and `vacant` states and affirmative loaded observations (`.Owned` to compress, `.Clear` to restore). Missing readings never look like air.
- **Durable prefix cursor**: Transfers step through `.Preserve`, `.Move` (one cell at a time by `TransferId`), and `.Activate` to `.Committed`. A proven fenced `.Blocked` outcome transitions to `.Undo` (reversing only the touched prefix) and `.Release` to `.Cancelled`.
- **No silent rollback**: An ambiguous write records `.Unknown` and sets `.Quarantined`. Recovery calls `custody.reconcile(terms)` to probe the original `TransferId` receipt. Absence of a receipt never authorizes compensation.

## Staging and server visits

To wire a downstream provider mod into Techarium:

1. Enable `allow_miniature: true`, set a unique `rules.id`, and set `miniature_provider` in `rules.json` to match `providers` in `pack.json`. Use package-safe ASCII tokens up to 256 bytes (letters, digits, dots, underscores, hyphens, slashes, with no colons or `@`).
2. Ship a Marrow mod with `has_services: true` and `provides: ["<token>"]` that checks `marrow.Core.mod_id`, side, service hash, and op code before touching world-bound accounts.
3. For full physical compression and restoration, supply a trusted Blood file in namespace `techarium` via `TECHARIUM_ADAPTER` during [tools/stage.sh](../tools/stage.sh). Staging replaces only the staged copy of [mod/src/integration/installed.blood](../mod/src/integration/installed.blood).

```bash
set -euo pipefail
source tools/env.sh
TECHARIUM_ADAPTER="$PACK_WRITER" bash tools/stage.sh --pack examples/miniature-provider
cp -a "$PROVIDER_MOD" build/mods/heliograph
marrow fuse --sdk "$MARROW_SDK" --compile --mc 26.4.1 --release --opt=2 \
  --db "$ROOT/.toolchain/fuse-db" --lock "$ROOT/build/marrow.lock" \
  --dispatch "$ROOT/build/dispatch.blood" "$ROOT/build/mods" -o "$ROOT/dist/techarium-array.clot"
```

Every fourth server tick, `on_server_tick` in [mod/src/hooks.blood](../mod/src/hooks.blood) calls [mod/src/integration/host.blood](../mod/src/integration/host.blood) right after `advance_server` under the plot lease. Plots with pending hand transfers or queued block edits are skipped. Replacement adapters stage changes on a private copy and return `.Ok(.Some(next_plot))` only after a durable commit.

## Paid service operations

The stock client in [mod/src/integration/power.blood](../mod/src/integration/power.blood) calls the provider service synchronously with UTF-8 JSON. Requests fit within Marrow's 262,144-byte limit, and replies must fit within 1 to 4,096 bytes with no unknown fields.

The table below defines the two paid-turn service op codes.

| Op code | Name | Request payload | Required reply |
| --- | --- | --- | --- |
| `0x5444` | `ARRAY_QUOTE` | `ArrayVisit` (`version: 1`, `plot`, `owner`, `serial`, `sequence`, `tick`, `ticks: 4`, `host`) | Read-only `ArrayQuote` echoing `visit`, `authorized: true`, `ordered: true`, `account_revision`, and available `units`. |
| `0x5445` | `ARRAY_COMMIT` | `ArrayPayment` (`receipt` plus complete staged `garden`) | Exact `ArrayReceipt` (`quote`, `remaining`, and `garden_checksum` via `xxh64`). |

After a valid quote, the client queries configured climate services at the original gate and stages one 4-tick turn through [mod/farm/src/miniature/production.blood](../mod/farm/src/miniature/production.blood). The provider validates installation, authorization, tariff, revision, serial, sequence, and tick again at commit, then persists account debit, sequence, and garden atomically. Providers must deduplicate by world, plot, installation, serial, and sequence so a lost reply returns the identical receipt for an identical payment without double-charging.

## Heliograph reference package

The pure Blood package in [examples/miniature-provider/](../examples/miniature-provider/) implements a reference provider (`heliograph.plot_array.v1`, `40` joules per tick, `max_ticks: 20`, `160` joules per 4-tick stock turn).

Across separate server transactions, a host calls:

1. `array.offer(db, index, book, link, .Compress, capture, read, verify)?` to inspect loaded blocks and quote a `TransferPlan`.
2. `array.accept(mut db, index, book, link, plan, capture, read, verify, save)?` after owner confirmation to freeze custody and persist the `.Preserve` record.
3. `array.service_plot(mut db.plots[index], book, link, reload, receipt, execute, save)?` once per writer turn until `.Committed` or `.Cancelled`.

The table below lists the server callbacks expected by [examples/miniature-provider/src/writer.blood](../examples/miniature-provider/src/writer.blood) and [parcel.blood](../examples/miniature-provider/src/parcel.blood).

| Callback | Required behavior |
| --- | --- |
| `capture(plot)` | Return fresh terrain and ordered `miniature.Part` fixtures (compression only). |
| `read(at)` | Return `.Managed`, `.Terrain`, `.Unsafe`, or `.Unloaded` from a loaded site. |
| `verify(plot, direction, survey)` | Perform independent whole-volume and permission checks before setting `complete`. |
| `save(staged_plot)` | Persist the plot and parcel reservation together under the writer lease. |
| `reload(plot_id)` | Read the authoritative durable plot back before moving any cell. |
| `receipt(id)` | Query the durable receipt journal for an operation `TransferId`. |
| `execute(effect)` | Apply one deduplicated edit or final handoff and return `TransferOutcome`. |
| `commit_account(next_array, staged_plot)` | Commit updated joule balance and staged plot together (do not combine with stock service turns). |
