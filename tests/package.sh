#!/bin/sh
set -eu
file ../Windows/Breakwater.exe | grep 'PE32+.*x86-64'
test "$(head -c4 ../Windows/Breakwater.pck)" = GDPC
cmp ../Windows/Breakwater.pck ../Linux/Breakwater.pck
../Linux/Breakwater.x86_64 --headless --quit-after 90
