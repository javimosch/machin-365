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
      pending the server-provenance answer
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

Remaining before app code: owner approves mockups + answers server provenance
(BRIEF.md open decisions), hs_open_bin filed upstream, file-picker path decided
upstream, fixture server script, speed targets written down.
