#!/usr/bin/env bash
# runlog_test.sh — the run-logging contract: every app run must leave
# evidence. A crash with an empty log is undiagnosable — this is the
# regression test for the transient "stopped with a problem" class of bug.
#
# Uses a fake app (a shell script) installed with --bin, so no GUI or
# network is needed. Exits non-zero on any failure.
set -u
PASS=0; FAIL=0
chk() {
  if [ "$2" = "$3" ]; then PASS=$((PASS+1)); printf "   \033[32mok\033[0m   %s\n" "$1"
  else FAIL=$((FAIL+1)); printf "   \033[31mFAIL\033[0m %s — got: %s want: %s\n" "$1" "$(echo "$2"|head -c 100)" "$3"; fi
}
HERE="$(cd "$(dirname "$0")/.." && pwd)"
M365="${M365:-$HERE/build/machin-365}"
[ -x "$M365" ] || { echo "no binary at $M365 — run ./build.sh"; exit 1; }

W=$(mktemp -d /tmp/m365-runlog.XXXXXX)
trap 'rm -rf "$W"' EXIT
export MACHIN_365_HOME="$W/home"
# menu entries are per-user by design — without this the test would write
# them into the real ~/.local/share/applications
export XDG_DATA_HOME="$W/xdg"

mkdir -p "$W/fake"
cat > "$W/fake/machin-tasks" <<'APPEOF'
#!/bin/sh
echo "fake-out $*"
echo "fake-err" >&2
exit 3
APPEOF
chmod +x "$W/fake/machin-tasks"

echo "=== run logging ==="
"$M365" install tasks --bin "$W/fake/machin-tasks" >/dev/null 2>&1
chk "install fake app" "$?" "0"

out=$("$M365" run tasks 2>/dev/null); rc=$?
chk "exit code propagates through the pipe, not tee's" "$rc" "3"
chk "stdout reaches the caller live" "$(echo "$out" | grep -c fake-out)" "1"

LOG="$MACHIN_365_HOME/run/tasks.log"
chk "log file exists" "$([ -f "$LOG" ] && echo yes)" "yes"
chk "log carries stdout" "$(grep -c fake-out "$LOG" 2>/dev/null)" "1"
chk "log carries stderr" "$(grep -c fake-err "$LOG" 2>/dev/null)" "1"
chk "log records the exit code" "$(grep -c 'exited with code 3' "$LOG" 2>/dev/null)" "1"
chk "log has a start line" "$(grep -c 'starting at' "$LOG" 2>/dev/null)" "1"

err=$("$M365" run tasks 2>&1 >/dev/null)
chk "stderr points at the log on failure" "$(echo "$err" | grep -c "run/tasks.log")" "1"

# a clean exit is quiet — no error line, but the log still records it
cat > "$W/fake/machin-tasks" <<'APPEOF'
#!/bin/sh
echo "clean"
exit 0
APPEOF
chmod +x "$W/fake/machin-tasks"
cp "$W/fake/machin-tasks" "$MACHIN_365_HOME/apps/tasks/bin/machin-tasks"
out=$("$MACHIN_365_HOME/apps/tasks/bin/machin-tasks" 2>/dev/null)
rout=$("$M365" run tasks 2>/dev/null); rc=$?
chk "clean exit propagates 0" "$rc" "0"
chk "clean app stdout byte-clean through run" "$rout" "clean"
chk "log records clean exit too" "$(grep -c 'exited with code 0' "$LOG" 2>/dev/null)" "1"

# args pass through to the app
cat > "$W/fake/machin-tasks" <<'APPEOF'
#!/bin/sh
echo "got-args:$*"
exit 0
APPEOF
chmod +x "$W/fake/machin-tasks"
cp "$W/fake/machin-tasks" "$MACHIN_365_HOME/apps/tasks/bin/machin-tasks"
chk "args pass through" "$("$M365" run tasks --size 800 600 2>/dev/null)" "got-args:--size 800 600"

# rotation: a fat log moves aside, a fresh one starts, one generation kept
python3 -c "open('$LOG','w').write('x'*300000)" 2>/dev/null ||   head -c 300000 /dev/zero | tr '\0' x > "$LOG"
"$M365" run tasks >/dev/null 2>&1
chk "rotation keeps one generation" "$([ -f "$LOG.1" ] && echo yes)" "yes"
chk "fresh log restarted small" "$([ $(stat -c%s "$LOG") -lt 10000 ] && echo yes)" "yes"
chk "old log preserved" "$(stat -c%s "$LOG.1" 2>/dev/null)" "300000"

echo
echo "runlog: $PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
