# CDU Check

Open **Tab → Company → Systems → Cooling** and select a supply line to see its branches and racks. Use Previous and Next for long routes. Drainage appears for drain equipment, connections or explicit requirements. Ctrl+F4 makes a fresh report and can show up to three CDU notifications.

Line totals count each connected rack once. Expand a line for individual device demand, delivery and capacity in kW. Blank cells mean no reading. A measured zero appears as 0.0. Effective capacity and water pressure are separate.

The first measured fault is traced from the supply end. Attribution restarts at a junction with multiple feeds because another feed may compensate. A missing link can also mean the client cannot see the data.

Live performance, visual layout and host and guest behaviour still need testing on disposable saves.

## Launcher settings

Select this mod under **My mods → Settings** in DCT Launcher 0.3.0 or newer. Restart the game after changing settings. Missing, invalid or out-of-range settings use the defaults.

- **Show Cooling in Company:** Turn this off to use only the Ctrl+F4 log report.
- **Fault notifications per scan:** Applies to Ctrl+F4. Set 0 to write the report without any notifications.
- **Panel refresh interval:** Higher values reduce how often the open panel scans your cooling system.

## Releases

Regression test from the repo root: `(cd CduCheck && lua ../tests/systems.lua)`.

Each push to main runs **Release mod**. Playable builds use the manifest version if it is higher than existing tags. Otherwise the workflow increments the highest patch number and records it in a GitHub-signed manifest commit. It packages the tagged version and publishes the ZIP as an [Experimental] prerelease. A manual run on main can retry an interrupted release.

For a local ZIP, run `python tools/pack.py --test-release-mode`. The packer forces the dev-test switch off in the ZIP and leaves the source unchanged.

For launcher compatibility, the tag, ZIP name, mod folder and manifest must agree. Keep the first line of RELEASE_NOTES.md a plain one-sentence description of the mod; put version changes below it. Ship source Lua and the manifest only. Runtime defaults must work with no config.json. The launcher prefers stable releases over pre-releases, even if the pre-release has a higher version.

See the [DCT Launcher contributor guide](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md). Publishing on GitHub does not add this mod to the launcher catalogue; that requires a separate upstream sources.json entry and maintainer approval.
