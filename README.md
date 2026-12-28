# Daughter of the Unlight

A stealth hunting game for [PICO-8](https://www.lexaloffle.com/pico-8.php).

You are a primordial spider, and you are hungry. Stay in the dark, feel for prey through
the tremors in your silk, and strike before their light finds you.

![The title screen and two moments from a hunt](screenshot.png)

## Playing

You need PICO-8. Download [build/shelob.p8.png](build/shelob.p8.png), put it in your carts
folder, then type `load shelob.p8.png` and `run`.

| Control | Keyboard | Does |
|---|---|---|
| D-pad | arrow keys | walk, faster on your own silk |
| O | Z | start a line of silk, and again to tie it down |
| X | X | strike |

- **Hunger is your life.** It always drains. Eating restores it, wounds cost it.
- **Light gives you away.** An eye opens above you while you are being noticed. Pillars cast
  shadows you can hide in.
- **Stand still with a leg on your silk** to feel what touches it. Some prey can't be seen
  any other way.
- **Kills are loud.** Know where you will hide before you strike.

There are ten rites. After each one you choose a gift. If you starve, you try the same rite
again.

## Building

The commented source is in `src`, and `shelob.p8` includes it, so you can run that cart
directly while you work. The build strips the comments to fit PICO-8's limits. It needs
Python 3, and PICO-8 for the `.png` and the compressed size check.

```
tools/build.py --png    # release cart, in build/
tools/debug.sh          # the same with a level select in the pause menu
```

The release uses 8,189 of PICO-8's 8,192 tokens, so new code means trimming old code.
