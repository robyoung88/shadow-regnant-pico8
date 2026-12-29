# Shadow Regnant

A stealth hunting game for [PICO-8](https://www.lexaloffle.com/pico-8.php).

You are a primordial spider, and you are hungry. Stay in the dark, feel for prey through
the tremors in your silk, and strike before their light finds you.

![The title screen and two moments from a hunt](screenshot.png)

## Playing

**[Play it in your browser](https://robyoung88.github.io/shadow-regnant-pico8/)**, with a
keyboard, a gamepad or a touch screen.

If you have PICO-8, you can also download [build/shadow_regnant.p8.png](build/shadow_regnant.p8.png), put it in your carts
folder, then type `load shadow_regnant.p8.png` and `run`.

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

Once you finish the last rite, the title screen also offers the last two rites on their own.
You start them without any gifts.

Listen for a bell in the last two rites: someone is carrying a note.

## Building

The commented source is in `src`, and `shadow_regnant.p8` includes it, so you can run that cart
directly while you work. The build strips the comments to fit PICO-8's limits. It needs
Python 3, and PICO-8 for the `.png` and the compressed size check.

```
tools/build.py --png    # release cart, in build/
tools/build.py --html   # the web page too, in docs/. github pages serves that folder
tools/debug.sh          # the same with a level select in the pause menu, the last rites
                        # unlocked, and a save that is gone when it stops
```

`tests/run.py` plays the game without a window and checks its rules. With `--shots` it also
saves pictures of all screens, and with `--bot` a simple bot plays the last rites.

The build reports how much of each limit is used, and fails if the cart is too big.

To edit the words of the game as plain text, take them out with `tools/script.py export`,
change `script.txt`, and put them back with `tools/script.py import`.
