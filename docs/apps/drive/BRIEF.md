# machin-drive — brief

## Who

The non-technical suite user who has files that matter on one computer and
wants them safe, reachable from elsewhere, and easy to hand to someone else.
The freelancer shape of them: sending a big file to a client means a share
link, not an email attachment that bounces. They should never need to know
what a token, a hook or a signed URL is.

## What it is

A window onto their **bkn-drive** server ([repo](https://github.com/javimosch/bkn-drive)),
and later one magic folder. The drive domain — entries, quotas, sharing — lives
in bkn; the server already solves sessions, upload hooks and signed downloads.
This app is a desktop face over it, not a reimplementation of the domain.

## Shape (owner-approved 2026-12-22)

1. **Drive engine** — headless MFL library + CLI face (`machin-drive ls/up/down/share`),
   an HTTP client of a bkn-drive server. Dual-face, agent-first, like sign.
2. **The window** — native GUI on the engine. Browse, upload, download, share
   links. A complete product on its own: files live in one place, so there is
   no conflict problem at this stage.
3. **The folder** — one local folder mirrored to **one chosen folder in the
   drive — never the drive root** (owner requirement, 2026-12-22). Conflict UI
   lives in the window, which by then exists.

## Tasks (v1, the window)

1. Enter their drive's address and sign in once; the app remembers them.
2. See their files and folders, newest first, with sizes.
3. Upload a file by dragging it in or picking it.
4. Download a file to a folder they choose.
5. Make a folder, rename, move, delete (with the drive's own warn counts).
6. Create a share link for a file, copy it, and understand in plain words who
   can open it.
7. See how much of their quota is used.
8. (agent) every operation through the CLI without a display.

## Tasks (v2, the folder)

1. Pick a folder in the drive (not root) and a folder on this computer; they
   become the same thing.
2. Changes on either side appear on the other, without the user doing anything.
3. When both sides changed the same file, the window asks, or keeps both with
   clear names — data is never silently lost (vision principle 5).
4. Pause sync, and see at a glance whether it is current.

## Will not do (v1)

- No sync at all in v1 — the window only.
- No drive-root sync ever: the sync root is always a single chosen folder.
- No multiple simultaneous synced folders in v2; one pair.
- No editing files inside the window — it is a file manager, not an editor.
- No end-to-end encryption design; the trust position matches bkn-drive's
  (the server operator can read files — said honestly in the UI).
- No mobile, no system-tray presence in v1.

## Open decisions

- **Engine talks to the bkn-drive HTTP API** (login + `/api/drive` ops, cookie
  session held by the app — the same trust position as the browser) rather than
  reimplementing the drive domain against raw bkn. Marked **assumed** pending
  owner; the alternative costs a domain reimplementation for no user-visible gain.
- Where the server comes from for a non-technical user (hosted default? their
  intrane? enter-an-address?) — biggest product question, affects task 1.
