#!/usr/bin/env python3
"""Build the release cartridge of a PICO-8 game from its commented source.

The development cart may have as many comments as you like, in the cart itself or in
the files it pulls in with #include. This script writes a copy that

  - has the #include files pasted in, so it is a single file
  - has no comments, blank lines or indentation
  - does exactly the same: the code is compared token by token before writing it

and then reports how much of each PICO-8 limit it uses. It fails if a limit is broken.

usage:
  tools/build.py                 build shadow_regnant.p8 -> build/shadow_regnant.p8
  tools/build.py --png           also make build/shadow_regnant.p8.png, to share
  tools/build.py --html          also make the web page in docs/, for github pages
  tools/build.py cart.p8 -o x.p8 any other cart

Comments that stay: the first two lines of the cart, if they are comments (PICO-8
prints them on the picture of a .p8.png), and any comment that starts with --!

The compressed size can only be measured by PICO-8 itself. It is looked for in $PICO8,
on the PATH and in ~/pico-8. Without it that one check is skipped.
"""
import argparse, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

MAX_CHARS, MAX_TOKENS, MAX_COMPRESSED = 65535, 8192, 15616

# one lexical element of PICO-8 Lua. order matters: longer ones first
LEX = re.compile(r"""
  (?P<comment> --\[(?P<c>=*)\[.*?\](?P=c)\] | --[^\n]* | //[^\n]* )
| (?P<string>  "(?:\\.|[^"\\\n])*" | '(?:\\.|[^'\\\n])*' | \[(?P<s>=*)\[.*?\](?P=s)\] )
| (?P<number>  0[xX][0-9a-fA-F]*(?:\.[0-9a-fA-F]*)? | 0[bB][01]*(?:\.[01]*)?
             | (?:\d+\.?(?!\.)\d*|\.\d+)(?:[eE][+-]?\d+)? | \d+ )
| (?P<name>    [A-Za-z_\x80-\U0010ffff][\w\x80-\U0010ffff]* )
| (?P<newline> \n )
| (?P<space>   [ \t\r]+ )
| (?P<op>      \.\.\.= | >>>= | <<>= | >><= | \.\.\. | >>> | <<> | >>< | \.\.= | <<= | >>= | \^\^=
             | == | ~= | != | <= | >= | \.\. | << | >> | \^\^ | :: | [-+*/%^\\|&]= | . )
""", re.X | re.S)


def lex(code):
    """Split code into (kind, text) pairs. Nothing is lost: the texts add up to code."""
    pos, out = 0, []
    while pos < len(code):
        m = LEX.match(code, pos)
        text = m.group()
        if m.lastgroup == "op" and text in "\"'":
            sys.exit(f"unfinished string on line {code.count(chr(10), 0, pos) + 1}")
        kind = next(k for k in ("comment", "string", "number", "name", "newline", "space", "op")
                    if m.group(k) is not None)
        out.append((kind, text))
        pos = m.end()
    return out


def meaning(code):
    """The part of the code that PICO-8 acts on: its tokens, and where lines end.

    Line ends matter, as `if (a) b` and `?a` run until the end of the line.
    """
    out = []
    for kind, text in lex(code):
        if kind == "newline" or (kind == "comment" and "\n" in text):
            if out and out[-1] != "\n":
                out.append("\n")
        elif kind not in ("comment", "space"):
            out.append(text)
    while out and out[-1] == "\n":
        out.pop()
    return out


def strip(code):
    """Remove comments, blank lines and indentation."""
    out = []
    for kind, text in lex(code):
        if kind == "comment" and not text.startswith("--!"):
            text = "\n" if "\n" in text else " "
            kind = "space"
        out.append((kind, text))
    # tidy line ends, without looking inside strings that contain some
    res = ""
    for kind, text in out:
        if kind in ("space", "newline"):
            if "\n" in text:
                res = res.rstrip(" \t") if not res.endswith("\n") else res
                res += "" if res.endswith("\n") or not res else "\n"
            elif res and res[-1] not in "\n ":
                res += " "
        else:
            res += text
    return res.strip() + "\n"


def count_tokens(code):
    """Count tokens the way PICO-8 does."""
    toks = [(k, t) for k, t in lex(code) if k not in ("comment", "space", "newline")]
    free = {",", ".", ":", ";", "::", ")", "]", "}", "end", "local"}
    n = 0
    for i, (kind, text) in enumerate(toks):
        if kind != "string" and text in free:
            continue
        # the minus sign of a negative number is free
        if text in "-~" and i + 1 < len(toks) and toks[i + 1][0] == "number":
            before = toks[i - 1] if i else ("op", "(")
            if before[0] == "op" and before[1] not in ")]}" or before[1] in (
                    "return", "and", "or", "not", "in", "then", "else", "do"):
                continue
        n += 1
    return n


def include(code, folder):
    """Paste in the files of #include lines."""
    def paste(m):
        f = folder / m[1].strip()
        if not f.is_file():
            sys.exit(f"#include: {f} doesn't exist")
        if f.suffix != ".lua":
            sys.exit(f"#include: only .lua files are supported, not {f.name}")
        return f.read_text(encoding="utf-8").rstrip("\n")
    return re.sub(r"^[ \t]*#include[ \t]+(.+)$", paste, code, flags=re.M)


def find_pico8(given):
    for c in (given, os.environ.get("PICO8"), shutil.which("pico8"),
              Path.home() / "pico-8/pico8"):
        if c and Path(c).is_file():
            return str(c)


def export(pico8, cart, target):
    """Let PICO-8 convert a cart, without a window and away from your own settings."""
    env = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy")
    target.unlink(missing_ok=True)
    with tempfile.TemporaryDirectory() as home:
        try:
            # it only accepts a plain file name, so run it in the target's folder
            r = subprocess.run([pico8, "-home", home, str(cart.resolve()), "-export",
                                target.name], cwd=target.parent, env=env,
                               capture_output=True, text=True, timeout=30)
            said = r.stdout + r.stderr
        except subprocess.TimeoutExpired:
            said = "pico-8 didn't finish"
    if not target.is_file():
        sys.exit(f"pico-8 could not export {target.name}:\n{said}")


def compressed_size(pico8, cart):
    """Read the size of the compressed code from the header PICO-8 gives it."""
    with tempfile.TemporaryDirectory() as tmp:
        rom = Path(tmp) / "x.p8.rom"
        export(pico8, cart, rom)
        code = rom.read_bytes()[0x4300:0x8000]
    if code[:4] == b"\0pxa":
        return code[6] * 256 + code[7]
    return len(code.rstrip(b"\0"))  # so short that PICO-8 didn't compress it


def main():
    root = Path(__file__).resolve().parent.parent
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cart", nargs="?", type=Path, default=root / "shadow_regnant.p8")
    ap.add_argument("-o", "--output", type=Path, help="default: build/ next to the cart")
    ap.add_argument("--png", action="store_true", help="also export a .p8.png")
    ap.add_argument("--html", action="store_true", help="also export a web page to docs/")
    ap.add_argument("--pico8", help="path of the pico8 program")
    a = ap.parse_args()

    out = a.output or a.cart.parent / "build" / a.cart.name
    if out.resolve() == a.cart.resolve():
        sys.exit("the output would overwrite the commented cart")
    src = a.cart.read_text(encoding="utf-8")
    m = re.match(r"(.*?^__lua__\n)(.*?)(^__(?:gfx|gff|label|map|sfx|music|meta\w*)__\n.*|\Z)",
                 src, re.S | re.M)
    if not m:
        sys.exit(f"{a.cart} has no __lua__ section")
    head, code, data = m.groups()

    title = []
    for line in code.split("\n")[:2]:
        if not line.startswith("--") or line.startswith("--["):
            break
        title.append(line)
    full = include(code, a.cart.parent)
    small = strip(full)
    if meaning(small) != meaning(full):
        sys.exit("bug in build.py: the stripped code is different. nothing written")
    small = "\n".join(title + [small])

    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(head + small + data, encoding="utf-8")

    sizes = [("characters", len(full), len(small), MAX_CHARS),
             ("tokens", count_tokens(full), count_tokens(small), MAX_TOKENS)]
    pico8 = find_pico8(a.pico8)
    if pico8:
        sizes.append(("compressed", None, compressed_size(pico8, out), MAX_COMPRESSED))
    print(f"{out}\n{'':12}{'source':>8}{'release':>9}{'limit':>8}")
    for name, before, after, limit in sizes:
        print(f"{name:12}{before if before is not None else '':>8}{after:>9}{limit:>8}"
              f"{after / limit:>6.0%}{'  TOO BIG' if after > limit else ''}")
    if not pico8:
        print("compressed size not checked: pico-8 not found, see --help")
    if any(after > limit for _, _, after, limit in sizes):
        sys.exit(1)
    if a.png:
        if not pico8:
            sys.exit("--png needs pico-8, see --help")
        png = out.with_suffix(".p8.png")
        export(pico8, out, png)
        print(png)
    if a.html:
        if not pico8:
            sys.exit("--html needs pico-8, see --help")
        page = a.cart.parent / "docs/index.html"
        page.parent.mkdir(exist_ok=True)
        export(pico8, out, page)
        # the exported page has no name, and is grey
        html = page.read_text(encoding="utf-8")
        words = title[0].lstrip("- ").split() if title else [a.cart.stem]
        name = " ".join(w if w in ("of", "the", "and") else w.capitalize() for w in words)
        for old, new in (("<title>PICO-8 Cartridge</title>", f"<title>{name}</title>"),
                         ("background-color:#222;", "background-color:#000;")):
            if old not in html:
                print(f"warning: the exported page has no {old}")
            html = html.replace(old, new, 1)
        page.write_text(html, encoding="utf-8")
        # github should serve the files as they are
        (page.parent / ".nojekyll").touch()
        print(page)


if __name__ == "__main__":
    main()
