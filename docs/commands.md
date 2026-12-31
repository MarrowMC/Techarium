# Farm commands

Run commands in Minecraft chat with either `/techarium` or `/farm`. Values in `<angle brackets>` are required, and values in `[square brackets]` are optional. All coordinates are absolute world coordinates.

Worker, crate, and page numbers start at `1`. Row and order IDs stay bound to the original row or order. Short crop or recipe IDs default to the `techarium:` namespace. Write the full `namespace:id` for vanilla or third-party items.

## Explore and inspect

These commands work anywhere in the world, as handled in [mod/src/server/commands.blood](../mod/src/server/commands.blood).

The table below lists general navigation, guide, and creative inspection commands.

| Command | Action |
| --- | --- |
| `help` | Show a short list of common commands and shortcuts. |
| `guide` | Open the handbook (`G`) while keeping the current field report. |
| `clear` | Clear unfinished building corners, bed selections, and temporary markers. |
| `plan <name> [x z]` | Preview a construction footprint, material bill, and clear-lane check without placing blocks. |
| `use <x> <y> <z>` | Use your held item (or empty hand) on a reachable Techarium block in line of sight. |
| `diet [cuisine]` | Show your six nutrient meters, nourishment tier, and World Tasting Log counts overall or for one cuisine. |
| `example` | In Creative mode, build a sample plantation on a clear 21x17 site south of you. |

## Manage a plot

Stand at the Farm Gate or inside a plot you own or share. The server checks plot boundaries, custody, and build permissions before acting.

The table below lists plot inspection, sharing, and Field Desk commands.

| Command | Action |
| --- | --- |
| `desk [tab] [page]` | Open the Field Desk (`K`) on `map`, `rows`, `workers`, `pantry`, `cook`, `orders`, or `market`. |
| `status` | Show plot name, rows, ripe sites, pantry and output totals, Farmer count, and active issues. |
| `estate` | Show live trough, pond fishery, apiary, nursery, animal counts, feed stock, and last payout. |
| `outline` | Print `status` and mark the plot perimeter, up to 44 rows, and ripe sites up to 64 marks. |
| `progress` | Show the current mixed-farm upgrade tier and what the plot needs for the next tier. |
| `buy <crop>` | At a Seed Market inside the plot, spend 4 wheat or 1 emerald from the held stack for 2 starts. |
| `preview <crop> <x> <z>` | Check bed suitability, headroom, branches, fruit tiles, yield, and lane clearance before planting. |
| `name <plot name>` | Owner only. Set a single-line plot name up to 48 UTF-8 bytes. |
| `share <player>` | Owner only. Grant an online player permission to tend the plot and manage contents. |
| `unshare <player>` | Owner only. Revoke one online guest's access, or pass `unshare all` to revoke all guests. |
| `unmark <row ID>` | Owner only. Remove a cleared row and its spent annual sites after reassigning row-filtered workers. |
| `strain [crop]` | Inspect a crop's named strain tier, focus, and promotion progress. |
| `select <crop> [focus]` | Promote a crop from Wild toward Heirloom with an optional focus when `allow_grades` is on. |
| `mulch <row or all>` | Mulch living planting beds to suppress weeds or drought stress when agronomy rules enable them. |
| `weed [row or all]` | Clear weeds from a planting bed or row when a pack enables `weeds`. |

Inside the Field Desk, keys `1` through `7` switch tabs and arrow keys select rows and actions. Press `Enter` to submit, `P` to deposit one held item in Pantry, `Page Up` and `Page Down` to turn pages, and `R` to refresh.

## Move supplies

Amounts default to `1` and accept `1` to `64` items per command. Keep inventory space open before withdrawing.

The table below lists pantry, kitchen output, and gate recovery transfer commands.

| Command | Action |
| --- | --- |
| `put [count]` | Deposit plain items from the selected hotbar stack into the plot pantry. |
| `take <item> [count]` | Withdraw an item from the pantry. |
| `collect <item> [count]` | Withdraw finished meals from kitchen output. |
| `recovery <item> [count]` | Withdraw returned Farmers, held harvest, or paid seeds from gate recovery. |
| `stock [store] [page]` | List `pantry` (default), `output`, or `recovery` contents, or pass `<namespace:item>` for one item. |

## Assign and configure Farmers

Place a Dock and a Harvest Crate inside the plot, then use a Farmer on the Dock. For row arguments, omit `[rows]` or pass `all` for every eligible row, `2` for one row, or `2,4,7` for a list.

The table below lists Farmer job, lane, customization, and recovery commands routed through [mod/src/dispatch/workers.blood](../mod/src/dispatch/workers.blood).

| Command | Action |
| --- | --- |
| `job <n> harvest [rows] [replant]` | Pick ripe sites. With `replant`, return one matching planting item to spent beds when available. |
| `job <n> plant [rows]` | Pull seeds from the pantry and replant spent beds with their original crop. |
| `job <n> water [rows]` | Water dry growing sites. |
| `job <n> fertilize [rows]` | Carry compost from the pantry to growing crops. |
| `job <n> pollinate [rows]` | Brush compatible buds that need pollination. |
| `job <n> weed [rows]` | Clear weeds on assigned rows when a pack enables `weeds`. |
| `job <n> carrier <pickup crate> <item> [count]` | Move kitchen output from one crate into the worker's receiving pantry crate (up to 128 units). |
| `row <id>` | Toggle hand-only tending on a row without erasing its plants or saved assignments. |
| `teach <x> <z> [x2 z2]` | Add a clear lane tile or straight segment to preferred Farmer routes. Pass `teach clear` to reset routes. |
| `worker <n>` | Inspect the worker's name, job, priority, dock, crate, cargo, and status. |
| `worker <n> start` | Resume a paused worker (`worker <n> pause` stops it at the last confirmed tile). |
| `worker <n> name <name>` | Set a plain-text worker name up to 48 UTF-8 bytes. |
| `worker <n> color <RRGGBB>` | Tint the Farmer chassis (`FFFFFF` restores the default Linen and Copper finish). |
| `worker <n> priority <0-15>` | Raise route-planning precedence for this worker. |
| `worker <n> crop <id or all>` | Filter field jobs to one crop ID or clear the filter with `all`. |
| `worker <n> tool <tool or all>` | Limit harvesting to `dig`, `pick`, `reach`, `reap`, `tap`, or `all`. |
| `worker crates [page]` | List surveyed crate numbers and coordinates (`worker <n> crate <num>` sets the drop-off crate). |
| `recover <n>` | Remove worker `n` and move the Farmer item plus its cargo to gate recovery. |

After recovering a Farmer, check worker numbers again because later workers shift down by one.

## Cook and schedule orders

A plot needs a Harvest Crate pantry and the matching station block for every recipe. These commands route through [mod/src/dispatch/kitchen.blood](../mod/src/dispatch/kitchen.blood).

The table below lists recipe inspection, cooking, order scheduling, and nursery grafting commands.

| Command | Action |
| --- | --- |
| `recipe <recipe> [page]` | Show output, station, active ticks, ingredient substitutes, and current pantry readiness. |
| `cook <recipe> [batches]` | Run immediate batches at an available station and send finished items to kitchen output. |
| `order <recipe> [batches] [interval]` | Queue timed batches. A positive `interval` repeats the order every N active ticks. |
| `orders [page]` | List order IDs, remaining batches, status, and repeat intervals. |
| `reserve <order ID>` | Lock pantry ingredients for the next batch of a queued order. |
| `cancel <order ID>` | Cancel an order and move pending inputs or outputs to gate recovery. |
| `graft <root> <donor>` | At a watered nursery, prepare a same-habit graft using two planting items and compost. |
| `reclaim` | Return an unplanted graft's root planting item to the pantry. |

## Receipts, repair, and retirement

Use these commands to clear asynchronous inventory holds, fix obstructed crop blocks, or release a plot claim.

The table below lists recovery and cleanup commands.

| Command | When to use it |
| --- | --- |
| `receipt [page]` | Inspect a stalled hand transfer's affected slots, expected counts, and live counts. |
| `receipt confirm` | Acting player only. Confirm exact live inventory slots to release a transfer under review. |
| `repair` | Owner only. Re-survey the plot and restore missing crop stages in clear air. |
| `repair keep <x> <y> <z>` | Owner only. Drop one queued edit that conflicts with a foreign block so the foreign block stays. |
| `retire` | Owner only. Check that the plot is empty of live sites, workers, stocks, and charges, and print its ID. |
| `retire <plot ID>` | Owner only. Confirm release within 600 ticks (about 30 seconds). Physical blocks remain standing. |
