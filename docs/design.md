# What CDU Check is meant to do

**English** · [Deutsch](de/design.md) · [Français](fr/design.md) · [Español](es/design.md) · [Svenska](sv/design.md) · [Suomi](fi/design.md) · [Deutsch (Schweiz)](de-CH/design.md) · [Afrikaans](af/design.md)

CDU Check should answer three questions without making you trace every hose by hand: which racks share a supply, how much cooling is demanded and delivered, and where a shortfall first appears. It should work with an empty starter room, a small air loop and a larger facility with shared water equipment.

## Cooling routes

- Show one top-level row per real supply line. Expand it to see branches, devices and racks. For example, one cryo plant feeding three tanks connected to 5, 8 and 8 racks is one supply line with three branches.
- Follow verified connections through endpoints, manifolds and treatment equipment all the way back to mains where possible. Show shared equipment once and count each connected rack once. Show unconnected equipment separately.
- Keep air ducting distinct from the CDU water chain. Show drainage separately only when a drain exists or connected equipment explicitly requires one. An air-only starter room should not show water rows or drainage faults.

## Measurements and faults

Show directly observed demand, delivery and capacity with units. Label downstream rack demand as a total, not as a device's own reading. Pressure, flow and cooling kW are different measurements. An unknown reading or link is not zero or a confirmed fault. Explain which racks are affected and point to the first stage with verified evidence of a shortfall. Avoid blaming one feed when another path could compensate.

## UI and scope

Give Cooling its own native-looking Company > Systems page, including a sidebar icon, readable labels and expandable detail. Keep navigation responsive, avoid rescanning while hidden and don't let data from one save spill into another. Ctrl+F4 stays available as a quick report. The mod diagnoses problems; it does not rewire equipment, change settings, or patch the game.
