# machin-drive — Definition of Ready state

- [x] Named user + tasks — BRIEF.md, plan approved by owner 2026-12-22,
      folder-scope requirement (single drive folder, never root) recorded
- [x] Fixture server: `spikes/fixture-server.sh` — verified start/login/stop
      2026-12-22, plus a seeded file tree (files with binary content, nested
      folders, unicode names — no private data)
- [x] Mockups drawn 2026-12-22 — `mockups/mockups.html`, browse / upload
      progress / share sheet / empty / offline / quota-full + the deliberate
      omissions. hart: https://hart.intrane.fr/a/machin/drive-mockups
      **APPROVED by owner 2026-12-22** — the sign-in moment is deliberately absent
      — **server provenance ANSWERED by owner 2026-12-22**: non-technical users either enter a URL someone gives them, run a wizard from a hosted instance (todo), or use the local db by default. Local-first is the default — which makes machin-bkn the critical runtime, see the local-mode spike below
- [x] Will-not-do list — in BRIEF.md
- Toolkit spikes (all three run 2026-12-22):
  - [x] **Bytes both ways against a live bkn-drive: PASS.** Pure-MFL program
        logged in (cookie session), multipart-uploaded 100 KB of random binary,
        followed the 302 signed-URL and downloaded it — md5 identical end to
        end. Evidence: /tmp/spike-drive/mfl/spike.src run against scratch bkn
        :4519 + bkn-drive :4520. One caveat found: nothing in the framework
        could do it — see the upstream gap below.
  - [x] Cookie-session login held by an MFL process: PASS (Set-Cookie read via
        hs_header, plain `Cookie:` header onward — no cookie machinery needed)
  - [x] machin-desktop file-picker / drag-in: **drag-in FIXED upstream**
        (javimosch/machin-desktop#13 — SDL drop events wired per-frame,
        verified end to end with scripted multi-file drops). Picker decision:
        zenity shellout for v1 (stock on Ubuntu 22.04/24.04 GNOME, zero
        toolkit work; kdialog fallback on KDE), mdk-native browser widget only
        if zenity proves absent in practice. Marked **assumed** pending owner.
- [x] **Upstream machin gap: `hs_open_bin` — PR filed 2026-12-22**
      (javimosch/machin#927), binary echo test included. Was: httpstream.hs_open takes
      the request body as a string, so no binary upload is possible; every
      layer beneath it is already bytes-based (hs_write_bytes). The spike
      carries a working copy of the one-function patch (spike.src, verbatim
      hs_open + bytes body — including the framing-state else-branch, which a
      partial copy silently breaks). Same shape as the suite rule: toolkit gaps
      go upstream, not around.
- [x] Speed targets (measurement: scripted runs against the fixture server,
      wall-clock around the CLI face — the GUI adds one frame at 60fps, noise
      at this scale):
      list a 100-entry folder < 1 s; upload progress visible within 200 ms of
      the drop; a 20 MB upload over loopback > 10 MB/s (no memory copies
      dominating); download of the same < 2 s end to end including the 302.

- [x] **Local-mode spike: the drive domain runs on machin-bkn — PASS
      2026-12-22.** Full round trip with zero Go anywhere: scripts + hook +
      signed drive-blobs namespace installed into a machin-bkn scratch db,
      100 KB random binary uploaded through the hook and downloaded through
      the signed URL — md5 identical. mkdir/stat/mv/rm/bin/quota all correct,
      including `$inc` quota atomics and unicode names/content end to end
      (facture-décembre.txt round-tripped). This validates the owner's
      local-db-by-default answer: the drive works offline out of the box.
      Cost: two upstream machin-bkn divergences found and fixed at the source
      (see below). Evidence: /tmp/spike-local/ + repeatable setup-fresh.sh.
- [x] **Upstream machin-bkn fixes (2026-12-22, same rule: gaps go upstream):**
      1. `bkn.files.sign` missing in BOTH layers — the JS prelude in
         vendor/bkn_qjs.c and the host op in src/script.mfl — so the download
         op died with "TypeError: not a function". Added with Go parity
         (ttl duration strings, 24h default).
      2. `files.put` ignored `encoding: "base64"` and read `.content_type`
         where the Go contract is `.contentType` — every binary upload
         silently stored its base64 text instead of the bytes (133336 bytes
         stored for a 100000-byte file — the exact tell). Fixed with
         encoding/contentType/metadata passthrough.
      Parity gate after the fixes: t-store 36/36, t-kv 7/7 unmodified.

Remaining before app code: hs_open_bin merged upstream (PR open, CI green
pending), baseline-comparison of pre-existing t-files/t-runtime gaps
(orthogonal — those suites were already "not yet implemented").

## App progress log

- 2026-12-22: **engine + CLI face v0.1 exists** — `~/ai/machin-drive` (not yet
  pushed/released). First workflow complete end to end: login/ls/mkdir/up/
  down/mv/rm/quota/status against a local machin-bkn, byte-identical binary
  round-trip, unicode clean, 16/16 smoke assertions in test/smoke.sh. Design
  deviation recorded in its AGENTS.md: engine speaks the bkn-native dialect,
  not the bkn-drive proxy API — the local-first answer superseded the
  assumption. Next: the window (machin-desktop GUI), then catalog entry.
- 2026-12-22: **the window v0.2** — browse/navigate/drop-upload/click-download
  verified end to end under the shot harness against a live fixture.
- 2026-12-24: **local-first v0.3 — the zero-setup first run is real.** The
  sign-in screen's "Use this computer" button runs the whole provisioning
  chain: discover the suite's local machin-bkn (config.json port + token,
  service start if needed), install the drive domain through the CLI against
  the live db, create the machine-only user, plain HTTP login, save config.
  Verified under xvfb: one click from first run to the empty-drive browser,
  drop-upload round-tripped byte-identical. Same chain exposed to agents as
  the `local` CLI verb. Two upstream-relevant findings: machin exec/system
  deadlock inside goroutines (filed javimosch/machin#954 — chain runs
  synchronously on the main thread), and the drive script needing
  --run-access user at install or every op fails blurred as "no such
  script" (the original spike predated machin-bkn's auth hardening, which
  is why it passed back then). Remaining before the dash: push + release
  (owner approval), catalog entry, share-links UI (v1.x), the folder (v2).
- 2026-12-24 (later): **repos pushed, release machinery in motion.**
  machin-bkn files.sign/files.put fixes upstream as v0.3.4 (musl release
  binaries); machin-365 master pushed; javimosch/machin-drive created public
  with ci+release workflows (mbkn fixture consumed from the v0.3.4 release).
  Share links: CLI verbs verified end to end (full lifecycle byte-exact);
  GUI share sheet renders per mockup but carries two open harness/runtime
  issues documented in machin-drive AGENTS.md. Remaining: green CI → tag
  v0.1.0 → catalog entry with pinned sha256 → dash.
- 2026-12-28: **v0.1.0 shipped, in the dash, first real usage — and the
  first real bug.** machin-365 v0.6.0 carries the catalog entry; drive
  installs and opens from the launcher. Same day the owner dragged a file
  in and hit a segfault: root-caused to machin-desktop's host.c freeing
  SDL3-owned drop memory (double-free, corruption surfacing mid-upload).
  Fixed upstream as machin-desktop#15, harness ownership semantics repaired
  so the regression is testable. Upload-files button shipped in the same
  release (detached zenity picker — machin#954 makes the goroutine route
  impossible; the poll-for-marker design sidesteps it). v0.1.1 cut with
  both. Harness lesson worth keeping: scripted input that doesn't carry
  production memory ownership proves nothing about memory bugs.
- 2026-12-29: **v0.2.0 — the selection-model rework.** Click selects
  (ctrl toggles, shift ranges), double-click opens folders or downloads;
  downloads always ask where (zenity --directory, same detached shape);
  multi-file selections zip client-side in staging with a detached pipeline;
  delete with inline confirm (rm moves to the bin, words say so); inline
  new-folder form, autofocused. Interaction regression harness
  (test/guiflow.sh, 7 checks) drives it all with real clicks — required
  machin-desktop's new --clickm modifier-aware injection. Found and worked
  around: bold() corrupts sibling row text (machin-desktop#16). Owner's
  folder question answered by the work itself: sub-paths were always
  supported; what was missing was creation, now in.
