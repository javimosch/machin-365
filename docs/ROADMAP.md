# Roadmap

Ordered by what most threatens the [north star](NORTH-STAR.md). The order is a
proposal and there are no dates. Checked 2026-12-31.

**Reproduced** means it was observed. **From reading** means the code suggests
it and nobody has reproduced it: reproduce it first, and drop it if you can't.
**Missing** means it is not built.

## Now: it must run, and keep your data

Done: the suite and storage server no longer crash on 22.04 when looking up a
server name (people on suite 0.4.0 there have to rerun the install script,
because its `update` crashes too), and Tasks and Chat 0.2.2 start on 22.04 and
24.04.

## Sheets, after 0.1.0

[0.1.0](apps/sheets/DOD.md) is an early version.

| Item | Evidence |
|---|---|
| Have the owner and a non-technical person try it on real files | missing |
| Try files from Microsoft Excel, both ways | missing |
| Sorting | missing |
~~Check that charts, pivot tables, macros and pictures survive a save~~ — done 2027-01-01: round-trip tested on real sample files (openpyxl charts+pictures, LibreOffice UNO pivot tables) — open in Sheets, edit a cell, save, diff every zip part. Charts, pictures, drawings and all five pivot/cache parts survive byte-identical, the worksheet's drawing reference node and rels survive, only the edited sheet and workbook.xml (forced recalc) change, and LibreOffice still opens the result with the edit in it. .xlsm macro files are refused loudly at open and never touched. The open-time warning already offers "Work on a copy" as the default-safe path | done |
| Saving a large file stops the window for up to about a second | reproduced |

## Next: no terminal

| Item | Evidence |
|---|---|
| ~~Release the launcher, so it does not have to be built from source, and have the install command add it~~ — done 2026-12-31, launcher released with suite 0.7.0 (amd64+arm64 assets, install.sh installs it with a menu entry) | done |
| Set up storage from the launcher | missing |
| Watch a non-technical person try the first-use path without helping, and write down where they stop | missing |
| ~~Run the [north star measurement](NORTH-STAR.md#how-to-measure-it) on both supported systems~~ — done 2026-12-31, **passes with 0 extra commands on both**; stuck points recorded in NORTH-STAR.md | done |

## Then: it should feel right

| Item | Evidence |
|---|---|
| ~~Changing section in the launcher can take up to about a second~~ — fixed in the desktop toolkit ([machin-desktop#7](https://github.com/javimosch/machin-desktop/pull/7)); the v0.7.0 launcher was built after the fix merged, so released launchers carry it | done |
| ~~Choosing an app that is already open does not bring its window forward~~ — done: `run` raises the existing window through SIGUSR2 when the app carries the mdk-raise-v1 marker; apps adopt as they rebuild ([machin-desktop#17](https://github.com/javimosch/machin-desktop/issues/17) tracks the close-crash found along the way) | reproduced, done |
| ~~Menu entries pass the suite folder and port in a key the desktop file format does not allow~~ — reproduced with desktop-file-validate, fixed: entries now use env(1) inside Exec, and prune reads both shapes | reproduced, done |
| ~~Show whose data is open, also after signing out~~ — done: the home page shows whose data is open; sign-out does not change it because it never switches the store | done |

## Later: pulled by real use

- Sign-in and sync controls in the launcher, with a result that says whether the
  last sync worked.
- An install that needs no terminal at all.
- A chat server a non-technical person can use.
- Optional profiles, if someone needs them ([accounts](VISION.md#accounts)).
- Other languages, more apps, other platforms.

What we have decided not to build is in [VISION.md](VISION.md#not-the-goal).
