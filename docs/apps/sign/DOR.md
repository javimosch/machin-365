# machin-sign — Definition of Ready state

- [ ] Named user + tasks — drafted in BRIEF.md, **assumed**, owner has not confirmed
- [x] Sample files — `machin-sign/test/fixtures/` (office PDF from LibreOffice, hand-built 3-page), no private data; survival rules in the fixture README
- [x] Mockups approved by the owner 2026-12-21 — `mockups/` contact sheet (empty, signing, pad, error, verify)
- [x] Will-not-do list — in BRIEF.md
- [x] THE critical toolkit spike: PDF write engine — DONE 2026-12-21 (`machin-sign/spike/`):
      incremental-update stamping works on real office PDFs, verified in poppler + pdfium,
      original bytes provably intact, re-stamp chains work. Caveats: classic xref tables only
      (xref streams/object streams detected + refused — coverage of real-world compressed
      PDFs untested), Chrome/pdf.js rendering untested.
- [ ] Speed targets — **not written yet** (suggestion: open < 1 s for a 5 MB PDF, stamp+save < 300 ms)

Remaining before .2 app code: owner answers on the brief, mockups approved, speed targets.
