#!/usr/bin/env python3
"""play the game without a window and check that it behaves.

  tests/run.py              run all checks
  tests/run.py rules note   run some of them
  tests/run.py --shots      also save pictures of all screens to build/shots.png
  tests/run.py --bot        let a simple bot play the last rites, and count how it does

each test is a cart of its own: the game without comments, harness.lua and the test. pico-8
runs no cart over 8192 tokens, so functions a test does not need are left empty.
"""
import os, re, struct, subprocess, sys, tempfile, threading, zlib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(ROOT / "tools"))
import build

SCREENS = "drawmask drw.title drw.gift drw.dead drw.reign drw.rite drw.note drawash center"
CAVERN = "drawcavern drawneeds drawshe drawweb drawprey sigil drawburst drawphial"
# test: file, what it leaves out, words to fill in
ALL = SCREENS + " " + CAVERN
TESTS = {
    **{n: (n, ALL, {}) for n in ("rules", "enemies", "phials", "unseen", "groups", "replay", "note",
                                 "debuffs", "goods", "music")},
    "follow1": ("follow", ALL, {"FROM": 1, "TO": 10}),
    "follow2": ("follow", ALL, {"FROM": 11, "TO": 20}),
    "speed": ("speed", SCREENS, {}),
    **{f"walk{i+1}": ("walk", ALL, {"FROM": i * 4 + 1, "TO": i * 4 + 4}) for i in range(4)},
}
SHOTS = {"shots": ("shots", CAVERN.replace(" sigil", ""), {}), "shots2": ("shots2", SCREENS.replace(" drawash center", "").replace(" drw.dead", ""), {})}
BOT = {f"bot{n}{s}": ("bot", ALL, {"NOTES": n, "SEED": s})
       for n in (0, 3, 6, 9) for s in (1, 2)}


def cart(file, leave_out, words):
    dev = (ROOT / "shadow_regnant.p8").read_text(encoding="utf-8")
    code = "".join((ROOT / f).read_text(encoding="utf-8") + "\n"
                   for f in re.findall(r"^#include (.*)$", dev, re.M))
    code = re.sub(r"(?m)^ *--.*\n", "", code)
    for f in leave_out.split():
        code, n = re.subn(r"(?ms)^function " + re.escape(f) + r"\(.*?^end\n",
                          f"function {f}() end\n", code)
        assert n == 1, f
    test = (HERE / f"{file}.lua").read_text(encoding="utf-8")
    for a, b in words.items():
        test = re.sub(rf"\b{a}\b", str(b), test)
    return ("pico-8 cartridge // http://www.pico-8.com\nversion 43\n__lua__\n" + code
            + (HERE / "harness.lua").read_text(encoding="utf-8") + test + "\n"
            + dev[dev.index("__gfx__"):])


def play(path, seconds, home):
    env = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy")
    p = subprocess.Popen([build.find_pico8(None), "-home", str(home), "-x", str(path)], env=env,
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
    timer = threading.Timer(seconds, p.kill)
    timer.start()
    out = []
    # pico-8 does not stop by itself when a cart is wrong
    for line in p.stdout:
        out.append(line)
        if line.startswith("INFO: done") or re.search("rror|too large", line):
            out += [p.stdout.readline() for _ in range(3 if "done" not in line else 0)]
            break
    late = not timer.is_alive()
    timer.cancel()
    p.kill()
    p.wait()
    return "".join(out) + ("(still running)" if late else "")


def run(name, spec):
    with tempfile.TemporaryDirectory() as d:
        p = Path(d) / f"{name}.p8"
        p.write_text(cart(*spec), encoding="utf-8")
        out = play(p, 45, d)
    return [l.removeprefix("INFO: ") for l in out.split("\n")]


def boots(path):
    """a cart that starts well is still running when the time is up"""
    with tempfile.TemporaryDirectory() as d:
        out = play(path, 4, d)
    return out.endswith("(still running)") and "rror" not in out, out


def picture(lines, to):
    """turn the screens that pg() printed into one png, four to a row"""
    rgb = [bytes.fromhex(x) for x in
           ("000000 1d2b53 7e2553 008751 ab5236 5f574f c2c3c7 fff1e8 ff004d ffa300 ffec27 00e436 "
            "29adff 83769c ff77a8 ffccaa 291814 111d35 422136 125359 742f29 49333b a28879 f3ef7d "
            "be1250 ff6c24 a8e72e 00b543 065ab5 754665 ff6e59 ff9d81").split()]
    pal = [0, 129, 130, 128, 132, 133, 134, 7, 136, 4, 9, 11, 12, 141, 8, 15]  # as in _init
    pal = [rgb[c if c < 16 else c - 112] for c in pal]
    shots = [lines[i + 1:i + 129] for i, l in enumerate(lines) if l == "shot"]
    zoom, rows = 3, []
    while len(shots) % 4:
        shots.append(["0" * 128] * 128)
    for a in range(0, len(shots), 4):
        for y in range(130):
            row = b"".join(pal[int(c, 16)] * zoom for s in shots[a:a + 4]
                           for c in (s[y] if y < 128 else "0" * 128) + "00")
            rows += [b"\0" + row] * zoom
    part = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    to.write_bytes(b"\x89PNG\r\n\x1a\n"
                   + part(b"IHDR", struct.pack(">IIBBBBB", 520 * zoom, len(rows), 8, 2, 0, 0, 0))
                   + part(b"IDAT", zlib.compress(b"".join(rows))) + part(b"IEND", b""))
    print(f"{len([l for l in lines if l == 'shot'])} pictures in {to}")


def main():
    args = sys.argv[1:]
    todo = {k: v for k, v in TESTS.items() if not args or k in args or v[0] in args}
    if "--shots" in args:
        todo.update(SHOTS)
    if "--bot" in args:
        todo.update(BOT)
    if not todo:
        sys.exit(__doc__)
    good = bad = 0
    shots = []
    # pico-8 mostly waits for its own clock, so more of them than processors is fine
    with ThreadPoolExecutor(8) as pool:
        carts = {} if args else {n: pool.submit(boots, ROOT / n) for n in
                                 ("shadow_regnant.p8", "build/shadow_regnant.p8", "build/shadow_regnant_debug.p8")
                                 if (ROOT / n).is_file()}
        jobs = {n: pool.submit(run, n, s) for n, s in todo.items()}
        for name, job in jobs.items():
            out = job.result()
            fails = [l for l in out if l.startswith("FAIL")]
            if "done" not in out:
                fails.append("FAIL did not finish: " + " / ".join(l[:200] for l in out[-6:] if l and len(l) < 300))
            oks = sum(l.startswith("ok ") for l in out)
            good, bad = good + oks, bad + len(fails)
            print(f"{name:9}{oks:4} ok", *fails, *[l for l in out if l.startswith("--")], sep="\n  ")
            if name in SHOTS:
                shots += out
        for name, job in carts.items():
            fine, out = job.result()
            good, bad = good + fine, bad + (not fine)
            print(f"{name}: {'starts' if fine else 'FAIL ' + out[-300:]}")
    if shots:
        picture(shots, ROOT / "build/shots.png")
    print(f"{good} ok, {bad} failed")
    sys.exit(bad > 0)


if __name__ == "__main__":
    main()
