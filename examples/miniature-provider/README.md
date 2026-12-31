# Heliograph plot array

This optional Blood package demonstrates how an external technology mod can
host a working Techarium farm. Version 1 charges 40 joules per active tick.
The direct provider API accepts one to five four-tick turns. Techarium's
stock service client purchases one turn at a time for 160 joules.

Use the [miniaturization guide](../../docs/miniaturization.md#heliograph-reference-package)
for callback signatures, registration and recovery. The [pack layer](rules.json)
selects `heliograph.plot_array.v1`. A pack must supply a Marrow mod
exporting that service, authorize the installation and bind a durable
writer. Keep conversion disabled on servers without those guarantees.

| Operation | Entry point |
| --- | --- |
| Inspect a plot or its proposed restoration | [`Array.offer`](src/parcel.blood) with `.Compress` or `.Restore` |
| Confirm a fresh inspection under lock | [`Array.accept`](src/parcel.blood) |
| Service one journal entry or recover a lost receipt | [`Array.service_plot`](src/writer.blood) |
| Commit paid work and account balance together | [`Array.power_plot`](src/writer.blood) |

The [generic transfer helpers](src/transfer.blood) and [metered reducer](src/power.blood)
illustrate the lower-level [custody protocol](../../docs/miniaturization.md#custody-contract-and-state-machine)
for a different farm record format. Techarium's plot entry points already
handle the shared garden clock and current planting state.
