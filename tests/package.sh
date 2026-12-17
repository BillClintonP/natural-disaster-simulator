#!/bin/sh
set -eu
release=${1:-..}
file "$release/Windows/Breakwater.exe" | grep 'PE32+.*x86-64'
test "$(head -c4 "$release/Windows/Breakwater.pck")" = GDPC
cmp "$release/Windows/Breakwater.pck" "$release/Linux/Breakwater.pck"
"$release/Linux/Breakwater.x86_64" --headless --quit-after 90
