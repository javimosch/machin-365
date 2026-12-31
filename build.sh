#!/usr/bin/env bash
# build.sh — compile the machin-365 CLI to a single native binary.
#
#   ./build.sh            → build/machin-365
#   MACHIN=/path/machin ./build.sh
set -euo pipefail
cd "$(dirname "$0")"
MACHIN="${MACHIN:-machin}"
mkdir -p build

# Bundled catalog: generated from catalog.json, not committed
# (same pattern as machin-bkn's gen_qjs / the isomorphic boilerplate's host_gen).
python3 - <<'PY' > src/catalog_gen.src
import json
# ensure_ascii=False: MFL string literals are UTF-8 but do not decode \uXXXX
# escapes, so the default ascii escaping would land as literal "u2014" text.
print("func catalog_json() (s) {")
print("    s = " + json.dumps(open("catalog.json").read(), ensure_ascii=False))
print("}")
PY

# App icons: one committed SVG per app in icons/, embedded exactly like the
# catalog above — menu entries reference them by hicolor name at install time.
python3 - <<'PY' > src/icons_gen.src
import json, os
print("func app_icon_svg(id) (s) {")
print('    s = ""')
for f in sorted(os.listdir("icons")):
    if f.endswith(".svg"):
        appid = f[:-4]
        svg = open("icons/" + f).read().strip()
        print('    if id == "' + appid + '" { s = ' + json.dumps(svg, ensure_ascii=False) + " }")
# generic fallback tile so apps without a drawn icon still get a distinct,
# non-flashcard entry in the menu instead of the stock science flask
fb = '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256"><rect x="16" y="16" width="224" height="224" rx="52" fill="#5A5A66"/><circle cx="128" cy="128" r="52" fill="#FFFFFF"/></svg>'
print('    if s == "" { s = ' + json.dumps(fb) + " }")
print("}")
PY

# Suite version stamp: generated, not committed — same pattern as
# catalog_gen.src above. Resolution order: MACHIN_365_VERSION override,
# `git describe --tags --always` (the exact tag on release builds,
# nearest-tag + commit count + sha otherwise), a committed VERSION file
# for tarball builds, then "unknown" when no source exists at all.
VERSION="${MACHIN_365_VERSION:-}"
if [ -z "$VERSION" ] && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    VERSION="$(git describe --tags --always --dirty 2>/dev/null || true)"
fi
if [ -z "$VERSION" ] && [ -f VERSION ]; then
    VERSION="$(head -n 1 VERSION | tr -d '[:space:]')"
fi
[ -n "$VERSION" ] || VERSION="unknown"
python3 - "$VERSION" <<'PY' > src/version_gen.src
import json, sys
print("func cli_version() (s) {")
print("    s = " + json.dumps(sys.argv[1], ensure_ascii=False))
print("}")
PY

# App icons for the menu entries: icons/<id>.svg, bundled like the catalog.
python3 - <<'PY' > src/icons_gen.src
import glob, json, os
print("func app_icon_svg(id) (s) {")
print('    s = ""')
for p in sorted(glob.glob("icons/*.svg")):
    name = os.path.splitext(os.path.basename(p))[0]
    print("    if id == %s { s = %s }" % (json.dumps(name), json.dumps(open(p).read(), ensure_ascii=False)))
print("}")
PY

"$MACHIN" encode src/*.src > build/machin-365.mfl
"$MACHIN" build build/machin-365.mfl -o build/machin-365 --static
echo "built build/machin-365"
