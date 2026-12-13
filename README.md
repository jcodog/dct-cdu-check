# CDU Check

Open the Tab company menu and click Cooling diagnostics. The panel is separate from Agent Ops. Ctrl+F4 logs the complete view and shows up to three CDU faults, spaced 350 ms apart. Restart after upgrading. No settings, machines, or saves are changed; UI widgets and notifications are local. Works as a read-only mod in co-op, limited to data the guest actually receives (not yet verified in a co-op session).

The panel uses actual device references (CoolingSource, CoolingRoot, InputSource, WaterSource), not proximity or English alert keywords. If a live reference is absent, a branch may remain incomplete; do not assume its devices are disconnected. Treat direct kW readings and aggregate downstream rack demand as different measurements. A question mark means not exposed. Served and InputQuality are shown as raw values, not labelled as kW. An overload is shown as a measured shortfall only when draw and supply are both available. Other blockage causes are from the game's localized device alerts or the CDU's own Problem field. Cooling air and chilled water are not treated as the same link.

Validation still required in the installed build: open and close Tab across all stock pages and after changing maps, then verify one cryo unit feeding three tanks and eight racks on one tank. Disconnect power or water on a disposable save; confirm that the first affected stage and downstream racks match the physical setup. Check one non-English UI and one co-op guest. If the panel cannot mount, Ctrl+F4 remains available and the log records the widget boundary that failed.

0.2.1 follows split/combined supply inputs and displays the separate drain route. A mains or sewer endpoint is only labelled when recognised; an unexposed connection is shown as an unresolved route, not guessed. Water pressure and game warning text are not presented as kW.

Open **Tab → Cooling diagnostics** while in a save. The panel is separate from Agent Ops. Ctrl+F4 still writes the full cooling report.

## Launcher settings

Select this mod under **My mods → Settings** in DCT Launcher 0.3.0 or newer. Restart the game after changing settings. Missing, invalid or out-of-range settings use the defaults.

- **Show Cooling Diagnostics in Tab:** Turn this off to use only the Ctrl+F4 log report.
- **Fault notifications per scan:** Applies to Ctrl+F4. Set 0 to write the report without any notifications.
- **Panel refresh interval:** Higher values reduce how often the open panel scans your cooling system.

## Releases

Regression test from the repo root: `(cd CduCheck && lua ../tests/systems.lua)`.

Build the launcher ZIP with `python tools/pack.py --test-release-mode`. The packer forces the dev-test switch to release mode in the ZIP, if present. It never edits local files. Commit the manifest version, changelog and release notes together, then push a matching numeric tag such as `CduCheck-v0.2.1`. Run **Release mod** from GitHub Actions on main and enter that tag. It defaults to a pre-release. Use stable only after an in-game smoke test. Do not replace published versions.

For launcher compatibility, the tag, ZIP name, mod folder and manifest must agree. Keep the first line of RELEASE_NOTES.md a plain one-sentence description of the mod; put version changes below it. Ship source Lua and the manifest only. Runtime defaults must work with no config.json. The launcher prefers stable releases over pre-releases, even if the pre-release has a higher version.

See the [DCT Launcher contributor guide](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md). Publishing on GitHub does not add this mod to the launcher catalogue; that requires a separate upstream sources.json entry and maintainer approval.
