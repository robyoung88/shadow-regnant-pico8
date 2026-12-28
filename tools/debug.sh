#!/bin/sh
# make build/shelob_debug.p8: the game plus src/debug.lua, which adds "level select"
# to the pause menu
cd "$(dirname "$0")/.." || exit 1
tmp=debug_tmp.p8 # must be here, as #include paths start from the cart
trap 'rm -f "$tmp"' EXIT
sed '/^#include src\/main.lua/a #include src/debug.lua' shelob.p8 > "$tmp"
tools/build.py "$tmp" -o build/shelob_debug.p8
