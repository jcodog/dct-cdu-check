# Maintain and package CDU Check

**English** · [Deutsch](de/releases.md) · [Français](fr/releases.md) · [Español](es/releases.md) · [Svenska](sv/releases.md) · [Suomi](fi/releases.md) · [Deutsch (Schweiz)](de-CH/releases.md) · [Afrikaans](af/releases.md)

From the repo root, run `(cd CduCheck && lua ../tests/systems.lua)` for the supply-line tests. Use the panel, overview and settings fixtures for relevant changes. Build a local ZIP with `python tools/pack.py --test-release-mode`. The packer disables dev-test mode in the archive without editing the source.

Non-skipped main pushes and manual runs can publish an experimental prerelease. The workflow matches the tag, asset and manifest versions, increments the patch when needed and signs the generated version commit on GitHub. Keep the first line of RELEASE_NOTES.md a plain description for launcher users. Ship source Lua and the manifest only; defaults must work without config.json. A docs-only commit can use `[skip ci]` to avoid generating a version and ZIP.

[Catalogue contribution rules](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md)
