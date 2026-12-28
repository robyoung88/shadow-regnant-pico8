#!/bin/sh
# make build/shelob_debug.p8: the game plus src/debug.lua, which adds "level select"
# to the pause menu
#
# pico-8 runs no cart over 8192 tokens, so to make room the mask on the title and end
# screens is left out.
cd "$(dirname "$0")/.." || exit 1
tmp=debug_tmp.p8 # must be here, as #include paths start from the cart
scr=src/debug_tmp.lua
trap 'rm -f "$tmp" "$scr"' EXIT
sed '/^function drawmask(/,/^end/c function drawmask() end' src/screens.lua > "$scr"
sed -e 's|^#include src/screens.lua|#include src/debug_tmp.lua|' \
 -e '/^#include src\/main.lua/a #include src/debug.lua' shelob.p8 > "$tmp"
tools/build.py "$tmp" -o build/shelob_debug.p8
