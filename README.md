# CDU Check

Open **Tab → Company → Systems → Cooling**. Select **Drainage** to follow the outlet connections. Select another Company page or click Cooling again to return. Ctrl+F4 logs both routes and can show up to three CDU notifications. Restart after installation.

Follow the indented feed from mains through treatment and cooling equipment to individual racks. Drainage starts at the sewer and lists connected repeaters, collectors and consumers. Port counts describe occupied connections. They do not measure flow. Missing links can also mean the client cannot see the data.

Each cooling row shows its own demand, delivered cooling and capacity in kW. Effective capacity is listed separately. Known rack demand counts each downstream rack once per feed. Water pressure, flow, quality and served values are separate readings. Missing readings say “not exposed”.

The first measured shortage or offline stage is marked from the supply end. A branch warning alone does not prove every rack lost cooling. At a junction with multiple feeds, attribution restarts because another feed may compensate.

This read-only build needs in-game verification on host and guest, including reopening Company, changing maps and interrupting and restoring a stage on a disposable save.

## Launcher settings

Select this mod under **My mods → Settings** in DCT Launcher 0.3.0 or newer. Restart the game after changing settings. Missing, invalid or out-of-range settings use the defaults.

- **Show Cooling in Company:** Turn this off to use only the Ctrl+F4 log report.
- **Fault notifications per scan:** Applies to Ctrl+F4. Set 0 to write the report without any notifications.
- **Panel refresh interval:** Higher values reduce how often the open panel scans your cooling system.

## Releases

Regression test from the repo root: `(cd CduCheck && lua ../tests/systems.lua)`.

Build the launcher ZIP with `python tools/pack.py --test-release-mode`. The packer forces the dev-test switch to release mode in the ZIP, if present. It never edits local files. Commit the manifest version, changelog and release notes together, then push a matching numeric tag such as `CduCheck-v0.2.1`. Run **Release mod** from GitHub Actions on main and enter that tag. It defaults to a pre-release. Use stable only after an in-game smoke test. Do not replace published versions.

For launcher compatibility, the tag, ZIP name, mod folder and manifest must agree. Keep the first line of RELEASE_NOTES.md a plain one-sentence description of the mod; put version changes below it. Ship source Lua and the manifest only. Runtime defaults must work with no config.json. The launcher prefers stable releases over pre-releases, even if the pre-release has a higher version.

See the [DCT Launcher contributor guide](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md). Publishing on GitHub does not add this mod to the launcher catalogue; that requires a separate upstream sources.json entry and maintainer approval.
