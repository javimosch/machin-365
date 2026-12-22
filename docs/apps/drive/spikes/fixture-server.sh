#!/usr/bin/env bash
# fixture-server.sh — a throwaway bkn + bkn-drive pair for drive development.
# Recipe verified 2026-12-22 during the byte spike. Everything lives under
# /tmp/machin-drive-fixture; nothing here is private data.
#
#   ./fixture-server.sh start   # bkn on :4519, bkn-drive on :4520, user ready
#   ./fixture-server.sh stop
#
# Sign in as spike@example.org / spike-pass-1. The personal drive id is printed
# by start (drive ops need it explicitly — "user:me" only resolves inside the
# web session, not for bare API callers).
set -euo pipefail
ROOT=/tmp/machin-drive-fixture
BKN="${BKN:-$HOME/ai/bkn/bin/bkn}"
BKNDRIVE="${BKNDRIVE:-$HOME/ai/bkn-drive/bkn-drive}"
export BKN_DATA=$ROOT/bkn.db

case "${1:-}" in
start)
  mkdir -p "$ROOT"
  if curl -s --max-time 2 http://127.0.0.1:4519/_health >/dev/null; then
    echo "already running"; exit 0
  fi
  "$BKN" serve --port 4519 --host 127.0.0.1 >"$ROOT/bkn.log" 2>&1 &
  for i in $(seq 1 20); do curl -s --max-time 1 http://127.0.0.1:4519/_health >/dev/null && break; sleep 0.3; done

  # the drive domain: two scripts + one hook, from the bkn repo examples
  "$BKN" script create drive --file "$HOME/ai/bkn/examples/drive/drive.js" --run-access user >/dev/null 2>&1 || true
  "$BKN" script create drive-upload --file "$HOME/ai/bkn/examples/drive/drive-upload.js" >/dev/null 2>&1 || true
  "$BKN" hooks create drive-upload --script drive-upload --max-bytes 26214400 --rate-limit 60 >/dev/null 2>&1 || true

  # the blob namespace needs a signing key or every download 422s; there is no
  # `files ns update`, so recreate when missing (fixture data is disposable)
  if ! "$BKN" files ns list 2>/dev/null | grep -q drive-blobs; then
    "$BKN" files ns create drive-blobs --signing-key auto >/dev/null
  fi

  # a user in an org
  echo 'spike-pass-1' | "$BKN" auth user create spike@example.org --password-stdin >/dev/null 2>&1 || true
  "$BKN" auth org create spikeorg >/dev/null 2>&1 || true
  "$BKN" auth member add spikeorg spike@example.org >/dev/null 2>&1 || true
  UID_JSON=$("$BKN" auth user list 2>/dev/null | grep -o '"id":"[^"]*"' | head -1)
  UIDV=$(echo "$UID_JSON" | cut -d'"' -f4)

  BKN_URL=http://127.0.0.1:4519 PORT=4520 "$BKNDRIVE" serve --port 4520 >"$ROOT/drive.log" 2>&1 &
  for i in $(seq 1 20); do curl -s --max-time 1 http://127.0.0.1:4520/_health >/dev/null && break; sleep 0.3; done
  echo "fixture up: bkn :4519, bkn-drive :4520"
  echo "sign in: spike@example.org / spike-pass-1   drive id: user:$UIDV"
  ;;
stop)
  pkill -f "bkn-drive serve --port 4520" 2>/dev/null || true
  PID=$(ss -ltnp 2>/dev/null | grep :4519 | grep -oP 'pid=\K[0-9]+' | head -1 || true)
  [ -n "${PID:-}" ] && kill "$PID" 2>/dev/null || true
  echo "fixture stopped"
  ;;
*) echo "usage: fixture-server.sh start|stop" >&2; exit 80;;
esac
