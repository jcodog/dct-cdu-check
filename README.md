# CDU Check

**English** · [Deutsch](docs/de/README.md) · [Français](docs/fr/README.md) · [Español](docs/es/README.md) · [Svenska](docs/sv/README.md) · [Suomi](docs/fi/README.md) · [Deutsch (Schweiz)](docs/de-CH/README.md) · [Afrikaans](docs/af/README.md)

CDU Check is a read-only cooling diagnostics mod for DataCenter Tycoon, by JCoNet LTD. The goal is to make every rack's cooling route understandable, from a starter air setup through a branched water plant. When something stops working, the Cooling page should tell you which racks are affected and the first stage it can prove is at fault.

[Experimental releases](https://github.com/jcodog/dct-cdu-check/releases) | [What we're building](docs/design.md) | [Player guide and settings](docs/player-guide.md) | [Roadmap and acceptance checks](docs/roadmap.md) | [Maintainer guide](docs/releases.md)

## Status

| Area | State |
| --- | --- |
| Cooling page in Company > Systems; Ctrl+F4 report | Implemented in the experimental build |
| Supply-line grouping, expandable stages and racks, relevant-only drainage | Implemented; covered by fixtures. Verify against real starter and water setups |
| Conditions, rack totals and fault attribution | Implemented where the game exposes the data. Complete rack-to-mains coverage and live fault recovery have not been demonstrated |
| Sidebar selection, title and refresh fixes | Implemented. In-game visual quality and responsiveness on large saves are still open |
| Host, guest and stable release | Not signed off. The moderator's earlier check was for 0.4.0, not the current build |

Both projects are experimental. A published ZIP and passing automated tests do not mean that the gameplay, performance or multiplayer checks have passed. GitHub releases are separate from DCT Launcher catalogue approval.
