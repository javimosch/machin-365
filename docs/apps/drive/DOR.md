# machin-drive — Definition of Ready state

- [x] Named user + tasks — BRIEF.md, plan approved by owner 2026-12-22,
      folder-scope requirement (single drive folder, never root) recorded
- [ ] Sample files — not yet collected; need a throwaway bkn-drive server with
      a fixture tree, no private data
- [ ] Mockups approved by the owner — not yet drawn. Candidates: browse window,
      upload progress, share-link sheet, empty drive, offline/error states,
      quota bar. (hart-mockup method from machin-track is available)
- [x] Will-not-do list — in BRIEF.md
- [ ] Toolkit spikes, each tried small:
  - [ ] MFL HTTP client carrying file bytes both ways against a real bkn-drive
        (multipart upload through `/api/upload`, download via the signed-URL 302)
  - [ ] Cookie-session login held by an MFL process (bknfetch/auth.src reuse?)
  - [ ] machin-desktop: does a file-picker/drag-in path exist, or is that a
        toolkit gap to fix upstream?
- [ ] Speed targets — proposed: list a 100-entry folder < 1 s, upload shows
      progress within 200 ms of dropping a file; measurement method unwritten (**assumed**)

Nothing before .2 app code except spikes. Biggest open product question: where
a non-technical user's server comes from (BRIEF.md, open decisions).
