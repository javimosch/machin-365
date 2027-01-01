# North star: first task saved, no terminal needed

> **Someone new goes from one install command to their first saved task without
> typing another command.**

This is a direction, not a promise. **As of 2026-12-31 we meet it on both
supported systems** — the measurement below. See
[VISION.md](VISION.md) for why it matters and [ROADMAP.md](ROADMAP.md) for the
order of work.

The one install command is the exception for now. A non-technical person should
not need it either, and removing it is a later goal.

## The one number

**Extra terminal commands between installing and the first saved task.** The
target is **0**.

It is read with a pass condition: the task is still there after closing and
reopening the app. A run that loses it fails, whatever the count.

## Two guards

| Guard | Target |
|---|---|
| Known ways to lose or silently overwrite data | none open |
| Released programs that fail to run on a system we say we support | none |

**Supported systems:** Ubuntu 22.04 and 24.04, x86-64. We publish ARM64 builds
but have not run them, so we don't claim them yet.

## Where it stands (measured 2026-12-31)

The measurement below was run on clean Ubuntu 22.04 and 24.04 containers with
only the released files (suite 0.7.0 install command, launcher and Tasks as
published that day). Screenshots of every step were kept.

| Check | Today |
|---|---|
| Extra commands | ✅ **0 on both systems.** One install command, then only windows and clicks: open the launcher, Install Tasks, Open, type a task, close the window, reopen — no other command |
| Task still there after reopening | ✅ yes on both systems ("Buy milk" survived close and reopen; data in `~/.local/share/mdk-tasks/tasks.db`) |
| Data safety | ✅ no open known loss paths. [#37](https://github.com/javimosch/machin-365/issues/37) closed; drive sync lost data in 0.6.0 and was fixed in 0.6.1/0.6.2 with red-green regression tests (deletions need snapshot proof, conflicts keep both, local trash, shell injection removed) |
| Ubuntu 22.04 | ✅ first-use path passes end to end |
| Ubuntu 24.04 | ✅ first-use path passes end to end |

### Stuck points recorded during the measurement, good and bad

- **Tasks works without the storage service.** The launcher warns in Settings
  ("Storage is not set up yet") but nothing blocks installing, opening or
  saving. Good for the first task; sync across machines still needs storage.
- **Once on 24.04, Tasks failed to open** with "Tasks stopped with a problem";
  clicking Open again worked and the log was empty. Cause not found — watch
  for it in real use.
- **A session started before the install** may not have `~/.local/bin` in its
  PATH. Apps still open because the launcher falls back to the default
  location, but a person typing `machin-365` in an old terminal would not find
  it until they open a new one.
- ~~The measurement launched the window from the binary inside a virtual
  display, because a container has no application menu. The menu entry is
  installed (`machin-launcher.desktop`) but its click-through was not part of
  the run.~~ Closed 2027-01-01 — see below.
- A count of zero shows it *can* be done. Nobody non-technical has tried it
  yet — that is the next measurement, per "How to measure it" below.

## Menu click-through (measured 2027-01-01)

The gap the first run skipped, closed on a clean Ubuntu 24.04 container with a
real XFCE desktop (xfce4-session on Xvfb, xfwm managing windows), suite 0.8.0
and Tasks 0.3.1 exactly as published, driven by mouse clicks only:

1. The one install command wrote the `Machin 365` menu entry; `machin-365
   install tasks` added `Tasks`. Both appear under **Applications → Office**
   ([menu shot](north-star-menu/2-office-submenu.png)).
2. Clicking **Machin 365** opens the launcher window, decorated by the window
   manager, version 0.8.0 ([shot](north-star-menu/3-launcher-opened.png)).
3. Clicking **Tasks** opens the app, rendered and interactive
   ([shot](north-star-menu/4-tasks-opened.png)).

**Result: pass — the menu path needs no terminal either.** Honest scope note:
the clicks were synthetic (xdotool against screenshots), not a human hand, and
XFCE is one desktop of many — GNOME and KDE read the same `.desktop` files,
but only XFCE is measured.

## How to measure it

On a clean Ubuntu 22.04 and a clean 24.04 desktop, with only the released
files:

1. Run the one install command.
2. Using only windows, menus and buttons, reach Tasks and add a task.
3. Close Tasks, open it again and look for the task.

Record each extra command, each place where a person would be stuck, and the
result of step 3. Publish the result, including a bad one.

A count of zero shows that it **can** be done without a terminal. It does not
show that a person **understands** what to do. Once the count is zero, watch a
non-technical person try it, without helping them, and write down where they
stop.

## Why not usage numbers

The anonymous usage counts carry no installation identifier, so they cannot
tell whether the same person came back. We will not add one to get a metric.
