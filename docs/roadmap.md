# Roadmap and acceptance checks

**English** · [Deutsch](de/roadmap.md) · [Français](fr/roadmap.md) · [Español](es/roadmap.md) · [Svenska](sv/roadmap.md) · [Suomi](fi/roadmap.md) · [Deutsch (Schweiz)](de-CH/roadmap.md) · [Afrikaans](af/roadmap.md)

These checks are required for release sign-off. Fixtures cover some of them, but they do not prove how the game behaves on a real save.

1. **Starter through late game.** On a disposable empty or air-only save, check that Cooling opens promptly and shows no phantom drain or water stage. On a water-cooled save, check shared feeds and independent lines against actual wiring. Verify the rack-to-mains view on each supported location and that switching maps clears the previous layout.
2. **Fault and recovery.** Interrupt one stage on a copied save. Verify the correct branch and affected racks, then restore the stage and watch the fault clear. Test a disconnected link, an unknown reading and a junction with multiple feeds. Keep pressure and capacity distinct.
3. **Navigation and performance.** Compare cold launch, warm reopen, tab switching, expansion and scrolling on a starter save and a larger facility. Check the title and icon, one selected sidebar entry, no duplicate controls and no recurring scans when hidden. Record comparable timings and errors rather than counting simulated passes as live evidence.
4. **Multiplayer and approval.** Test host and guest separately. Report what each can see without claiming that missing guest telemetry is an equipment failure. Keep releases experimental until the current build is reviewed and the live checks pass.
