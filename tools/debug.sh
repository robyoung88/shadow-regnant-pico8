#!/bin/sh
# make build/shadow_regnant_debug.p8: the game plus src/debug.lua, which adds "level select"
# and "three more notes" to the pause menu. there is no room for the mask and
# the falling ash in it
cd "$(dirname "$0")/.." || exit 1
tmp=debug_tmp.p8 lua=src/debug_tmp.lua # must be here, as #include paths start from the cart
trap 'rm -f "$tmp" "$lua"' EXIT
sed '/^function drawmask/,/^end/d; /^ drawmask(/d; /^ drawash()/d' src/screens.lua > "$lua"
sed 's/^#include src\/screens.lua/#include src\/debug_tmp.lua/
/^#include src\/main.lua/a #include src/debug.lua' shadow_regnant.p8 > "$tmp"
tools/build.py "$tmp" -o build/shadow_regnant_debug.p8
