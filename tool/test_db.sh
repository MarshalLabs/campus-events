#!/usr/bin/env bash
# Runs the SQL tests in parallel against the local stack. Each file rolls back.
cd "$(dirname "$0")/../supabase/tests" || exit 1
db=${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}
out=$(mktemp -d); pids=()
psql -q "$db" -c 'create extension if not exists pgtap with schema extensions' 2>/dev/null
for f in *_test.sql; do (psql -X -q "$db" -f "$f" >"$out/$f" 2>&1; echo "exit $?" >>"$out/$f") & done; wait
fail=0
for f in "$out"/*; do
  ok=$(grep -c '^ok' "$f"); bad=$(grep -cE '^not ok|ERROR|^# Looks|^exit [1-9]' "$f")
  echo "$(basename "$f"): $ok passed, $bad problems"; [ "$bad" = 0 ] || { fail=1; grep -vE '^ok|^$' "$f" | head -40; }
done; rm -r "$out"; exit $fail
