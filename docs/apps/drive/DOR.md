# machin-drive — Definition of Ready state

- [x] Named user + tasks — BRIEF.md, plan approved by owner 2026-12-22,
      folder-scope requirement (single drive folder, never root) recorded
- [ ] Sample files — not yet collected; need a throwaway bkn-drive server with
      a fixture tree, no private data. NOTE: the spike instance at
      /tmp/spike-drive (bkn on :4519, bkn-drive on :4520, user
      spike@example.org) is a working recipe — promote it into a repeatable
      fixture script
- [x] Mockups drawn 2026-12-22 — `mockups/mockups.html`, browse / upload
      progress / share sheet / empty / offline / quota-full + the deliberate
      omissions. hart: https://hart.intrane.fr/a/machin/drive-mockups
      **awaiting owner approval** — the sign-in moment is deliberately absent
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
  - [x] machin-desktop file-picker / drag-in: **GAP CONFIRMED, goes upstream.**
        host.c wires no SDL_DROPFILE and there is no OS file dialog anywhere in
        the toolkit. Options recorded for the upstream issue: (a) SDL drop
        events in host.c — small; (b) zenity/kdialog shellout for picking —
        stock on Ubuntu; (c) an mdk-native file-browser widget — no OS
        integration but zero deps. Probably (a)+(c) for drop-in, (b) for pick.
- [ ] **Upstream machin gap to file: `hs_open_bin`.** httpstream.hs_open takes
      the request body as a string, so no binary upload is possible; every
      layer beneath it is already bytes-based (hs_write_bytes). The spike
      carries a working copy of the one-function patch (spike.src, verbatim
      hs_open + bytes body — including the framing-state else-branch, which a
      partial copy silently breaks). Same shape as the suite rule: toolkit gaps
      go upstream, not around.
- [ ] Speed targets — proposed: list a 100-entry folder < 1 s, upload progress
      visible within 200 ms of dropping a file; measurement method unwritten (**assumed**)

Remaining before app code: owner approves mockups + answers server provenance
(BRIEF.md open decisions), hs_open_bin filed upstream, file-picker path decided
upstream, fixture server script, speed targets written down.
