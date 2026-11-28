# OmiPrint: a SolidCraft plugin (in development)

3D-printing tools: a printer profile with test pieces, a support check that says how to fix what would need support, screw holes and threaded inserts, and splitting parts too big for the bed.

**Nothing to install yet.** OmiPrint is planned. Its first release will target the SolidCraft release
current when it is ready (0.51 or later), and its progress is tracked in omicore: the
[OmiPrint issues](https://github.com/omigamedev/omicore/issues?q=is%3Aissue+label%3Aomiprint) and the
[milestones](https://github.com/omigamedev/omicore/milestones).

## What it will make

| Command | What it makes |
|---|---|
| `printer` | The printer profile every Omi plugin reads (nozzle, layer height, fits, overhang and bridge limits), and test pieces to tune it |
| `print-check` | Finds what would need support in the orientation you print, and says how to fix it; for Omi parts the fixes are edits to their inputs |
| `fastener` | Screw holes on any face: clearance, counterbored or countersunk, heat-set insert pockets, nut traps and side slots, pilot holes for self-tapping screws, with entry bevels and bridge layers so they print without support |
| `split` | Cuts a part too big for the bed into pieces that fit, joined by pins, dovetails, jigsaw edges, keys or bolted flanges |
| `edit` | Reopens the form of anything OmiPrint made, to change it |

Its holes, splits and checks work on any body, an Omi part or your own. The printer profile
it sets is a set of design parameters (`print_*`) that every Omi plugin reads, as they read the
scale (`omi_scale`). The details, with every parameter and its range, are in the
[plan](https://github.com/omigamedev/omicore/blob/main/docs/vehicle-parts-plan.md).

## How this repository works

OmiPrint's code is in [omicore](https://github.com/omigamedev/omicore), the library all the Omi plugins are built from.
This repository holds it in `core/` as a git submodule, pinned to the commit each release is built
from, beside what is OmiPrint's own: its Workshop listing (`solidcraft-workshop.json`) and
its release notes. Changes to the plugin are made, and issues opened, in omicore.

```bash
git clone --recursive https://github.com/omigamedev/omiprint
cd omiprint
./build.sh          # builds omiprint-<version>.zip from core/, once omicore has OmiPrint
```

## License

[MIT](LICENSE).
