## 0.4.2

- Give Cooling and AI Platform separate pages under Systems. Preserve the selected cooling or drainage view and page number when switching between them.

## 0.4.1

- Share the Company sidebar with AI Platform and cache equipment between scans.
- Split scans and table updates across frames. Reuse cells and show 14 equipment or detail rows per page.
- Prefer numeric runtime readings for cooling stages.

## 0.4.0

- Move Cooling into the Company sidebar under Systems. Show readings in columns on a dedicated page.
- Trace drainage through live cable inputs. List standalone drains even when an outlet is missing.

## 0.3.0

- Open Cooling overview in Company with a mouse click. Close it from the same button.
- Follow shared feeds, stage readings, branch faults and separate drain connections. In-game verification is pending.

## 0.2.3

Uses the local HUD in multiplayer and reports mount failures. The panel shows the full cooling trace even when no fault is active. Ctrl+F4 still writes the same report.

# CDU Check changelog

## 0.2.2

- Adds launcher controls for the Tab panel, its refresh interval and Ctrl+F4 notifications.

## 0.2.1

- Trace cooling supply from racks through intermediate stages to the mains, with a separate drain path.
- Identify shared sections, partial paths and measurable shortages without double-counting downstream racks.
- Test-build status: graph regression checks passed; live widget and water links still need verification.

## 0.2.0

- Add a Cooling Diagnostics panel in the Tab company menu.
- Use device classes, game alert causes and water-stage state instead of English keyword matching.

## 0.1.0

- Initial read-only diagnostic hotkey.
