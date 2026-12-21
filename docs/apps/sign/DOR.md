# machin-sign — Definition of Ready state

- [x] Named user + tasks — BRIEF.md confirmed by owner 2026-12-21
- [x] Sample files — `machin-sign/test/fixtures/` (office PDF from LibreOffice, hand-built 3-page), no private data; survival rules in the fixture README
- [x] Mockups approved by the owner 2026-12-21 — `mockups/` contact sheet (empty, signing, pad, error, verify)
- [x] Will-not-do list — in BRIEF.md
- [x] THE critical toolkit spike: PDF write engine — DONE 2026-12-21 (`machin-sign/spike/`):
      incremental-update stamping works on real office PDFs, verified in poppler + pdfium,
      original bytes provably intact, re-stamp chains work. Caveats: classic xref tables only
      (xref streams/object streams detected + refused — coverage of real-world compressed
      PDFs untested), Chrome/pdf.js rendering untested.
- [ ] Speed targets — proposed: open < 1 s for a 5 MB PDF, stamp+save < 300 ms; measurement method not yet written (**assumed**)

DECISION 2026-12-21: page rendering is a **minimal machin renderer** bounded to the
office-export corpus (owner picked it over pdftoppm-shellout). Fallback for anything
outside the corpus is the approved error screen. This is the next spike.

Remaining before .2 app code: owner answers on the brief, mockups approved, speed targets.
