# machin-sign — brief

## Who

The same non-technical suite user, plus the freelancer/small-association shape
of them: someone who receives a PDF and must send it back signed, or who needs
their own signature on a quote/contract they wrote. Their document is a file
they own; it must never need to leave their machine unencrypted.

## Tasks (v0, self-signing only)

1. Open a PDF someone sent them.
2. See its pages, place a signature where the sender expects it (visible x/y placement).
3. Draw a signature with the mouse (reused across documents once drawn).
4. Type their name as an alternative signature form.
5. Save as `<name>-signed.pdf` — never overwriting the original.
6. Reopen the signed file and see the signature there.
7. Verify a file: what was signed, when, and that the original bytes are inside it.
8. (agent) the same operations through the CLI without a display.

Not in v0: sending to third parties for their signature (the encrypted-relay
design is captured in epic machin-365-mwi.3), fill-and-sign form fields,
visible timestamps/text next to the signature, qualified (QES) signatures.
