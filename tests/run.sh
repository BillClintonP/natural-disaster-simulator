#!/bin/sh
set -eu
log=$(mktemp)
trap 'rm -f "$log"' EXIT
for test in course options speed; do
    status=0
    timeout 30 godot --headless --fixed-fps 60 -s tests/$test.gd >"$log" 2>&1 || status=$?
    head -40 "$log"
    if grep -qE 'ERROR|FAIL' "$log" || [ "$status" -ne 0 ]; then exit 1; fi
done
