#!/usr/bin/env python3
"""take the words of the game out to a text file, and put them back after editing.

  tools/script.py export [file]   write them to a file (script.txt)
  tools/script.py import [file]   put them into src. nothing is changed if there are
                                  mistakes. run tools/build.py afterwards

entries look like this, and end where the next one starts:

  context [speaker]: first line
  second line

import finds entries by their context. it ignores speakers and lines in (round
brackets), and puts right what word processors do to quotes, dashes and capitals.
"""
import re, sys
from pathlib import Path

SRC = Path(__file__).resolve().parent.parent / "src"
NUM = "I II III IV V VI VII VIII IX X XI XII".split()
HER, GAME, CARRIER = "daughter", "game", "carrier"

# texts in the code: section, context, speaker, file, code before and after, letters
CODE = [
    ("title", "title, first line", GAME, "screens", r'center\("\\\^w\\\^t', r'",87,7\)', 16),
    ("title", "title, second line", GAME, "screens", r'center\("\\\^w\\\^t', r'",99,7\)', 16),
    ("title", "title, below the name", GAME, "screens", r'center\("', r'",112,13\)', 31),
    ("title", "title, before the x button", GAME, "screens", r'best<#rites and "', r' "\.\.gx', 28),
    ("title", "pause menu, back to the title", GAME, "main", r'menuitem\(1,"', r'",function', 16),
    ("found", "heading of a note just found", GAME, "screens", r'mode<3 and "', r'" or numerals', 31),
    ("help", "first rite, after the o button", GAME, "screens", r'center\(go\.\." ', r'",94,13\)', 28),
    ("help", "first rite, after the x button", GAME, "screens", r'center\(gx\.\." ', r'",102,13\)', 28),
    ("gifts", "gifts, heading", GAME, "screens", r'center\("\\\^t', r'",10,7\)', 31),
    ("gifts", "gifts, after the x button", GAME, "screens", r'"\.\.gx\.\." ', r'",114,8\)', 21),
    ("death", "death, heading", GAME, "screens", r'center\("', r'",86,8\)', 31),
    ("death", "death, after the x button", GAME, "screens", r'center\(gx\.\." ', r'",108,7\)', 28),
    ("death", "death, after the o button", GAME, "screens", r'center\(go\.\." ', r'",116,5\)', 28),
    ("end", "ending, heading", GAME, "screens", r'center\("\\\^t', r'",84,10\)', 31),
    ("end", "ending, after the number of notes", GAME, "screens", r'center\(notes\.\." ', r'"\.\.\(noted', 20),
    ("end", "ending, if one note is new", GAME, "screens", r'noted and "', r'" or ""', 8),
    ("end", "ending, before the number of last rites", GAME, "screens", r'center\("', r' "\.\.runs', 14),
    ("end", "ending, before the time", GAME, "screens", r'runs\.\."  ', r' "\.\.took', 7),
    ("end", "ending, last line but one", GAME, "screens", r'center\("', r'",114,8\)', 31),
    ("end", "ending, last line", GAME, "screens", r'center\("', r' "\.\.gx,121,st%80<56 and 8 or 2\)\nend', 28),
]
SECTIONS = {
    "title": "title screen and pause menu. the two lines of the title and the pause menu have "
             "up to 16 letters, the three choices 21, the others 28",
    "help": "help before the first rite, up to 28 letters",
    "rites": "the rites: a name, and her words before the hunt. a line has up to 31 letters, "
             "and there is room for 9 lines, but only 6 in rite i",
    "gifts": "the gifts: the cards are narrow, so up to 2 lines of 8 letters",
    "death": "when she starves, up to 26 letters",
    "end": "when the last rite is finished. the heading has up to 31 letters",
    "found": "when she finds a note",
    "notes": "the notes, in the order they are found: up to 6 lines of 29 letters, "
             "and one line of 31 for her answer",
}
INTRO = """(daughter of the unlight: all the words in the game)
(edit what comes after each colon. leave the part before the [speaker] as it is, because it says where the words go. speakers can be changed freely, as the game does not show them.)
(line breaks are kept, and an empty line is a gap. lines in round brackets are remarks that the game never sees.)
(please avoid these signs inside the text: | ; \\ and curly brackets. capitals do not matter, as the game has only one kind of letter.)
"""


def table(src, name):
    """find a table of text rows: returns its rows and where they are in the file"""
    m = re.search(r"(?ms)^" + name + r"=rows\[\[(.*?)\]\]", src)
    return [r.split("|") for r in m[1].split("\n")], m.span(1)


def slots(files):
    """list all texts: (section, context, speaker, letters, lines, text now, where)"""
    out = []
    for sec, ctx, who, f, a, b, n in CODE:
        found = list(re.finditer("(" + a + ')((?:[^"\\\\\n]|\\\\.)*?)(?=' + b + ")", files[f]))
        assert len(found) == 1, f"{ctx}: found {len(found)} times in {f}.lua"
        out.append((sec, ctx, who, n, 1, found[0][2].replace('\\"', '"'), (f, a, b)))
    modes = re.search(r'(?m)^modes=split"(.*)"', files["config"])[1].split(",")
    for i, ctx in enumerate(("title, choice of a whole game", "title, choice of the last two rites",
                             "title, choice of the notes")):
        out.append(("title", ctx, GAME, 21, 1, modes[i], ("modes", i)))

    def row(sec, ctx, who, n, lines, name, i, col):
        text = table(files["config"], name)[0][i][col].replace(";", "\n")
        out.append((sec, ctx, who, n, lines, text, (name, i, col)))

    for i in range(len(table(files["config"], "rites")[0])):
        row("rites", f"rite {NUM[i]}, name", GAME, 31, 1, "rites", i, 0)
        # the first one has the help below it
        row("rites", f"rite {NUM[i]}, before the hunt", HER, 31, 9 if i else 6, "rites", i, 4)
    for i, g in enumerate(table(files["config"], "gifts")[0]):
        row("gifts", f"gift {i+1} ({g[3]}), name", GAME, 8, 1, "gifts", i, 0)
        row("gifts", f"gift {i+1} ({g[3]}), what it does", GAME, 8, 2, "gifts", i, 1)
    for i in range(len(table(files["config"], "story")[0])):
        row("notes", f"note {NUM[i]}", CARRIER, 29, 6, "story", i, 0)
        row("notes", f"note {NUM[i]}, answer", HER, 31, 1, "story", i, 1)
    return out


def export(files, path):
    out = [INTRO]
    all_ = slots(files)
    for sec, about in SECTIONS.items():
        out.append(f"\n(----- {about} -----)\n")
        for s, ctx, who, n, lines, text, _ in all_:
            if s == sec:
                out.append(f"{ctx[0].upper() + ctx[1:]} [{who}]: {text}\n")
    path.write_text("\n".join(out), encoding="utf-8")
    print(f"wrote {len(all_)} texts to {path}")


def tidy(s):
    """undo what word processors do to plain text"""
    for a, b in (("\u2018\u2019\u201a\u2032", "'"), ("\u201c\u201d\u201e\u2033", '"'),
                 ("\u2010\u2011\u2012\u2013\u2014\u2015\u2212", "-"),
                 ("\u00a0\u2002\u2003\u2009\t", " "), ("\u2026", "..."),
                 ("\u200b\u200e\u200f\ufeff\u00ad", "")):
        for c in a:
            s = s.replace(c, b)
    return s.replace("\r\n", "\n").replace("\r", "\n").replace("\u2028", "\n").replace("\v", "\n").replace("\f", "\n").lower()


def parse(raw, known):
    """read entries: returns {context: text} and a list of mistakes"""
    lines = [l.strip() for l in tidy(raw).split("\n")]
    got, bad, cur = {}, [], None
    for no, l in enumerate(lines, 1):
        if l.startswith("("):
            if not l.endswith(")"):
                bad.append(f"line {no}: a remark starts here, but the line has no ) at its end")
            continue
        m = re.match(r"([^\[\]]+?)\s*\[([^\]]*)\]\s*:\s*(.*)$", l)
        if m:
            cur = re.sub(r"\s+", " ", m[1])
            if cur not in known:
                bad.append(f'line {no}: there is no place called "{cur}"')
            elif cur in got:
                bad.append(f'line {no}: "{cur}" is there twice')
            got[cur] = [m[3]]
        elif cur is not None:
            got[cur].append(l)
        elif l:
            bad.append(f'line {no}: "{l}" comes before the first entry')
    # some exports put an empty line after every line
    pairs = [(a, b) for t in got.values() for a, b in zip(t, t[1:])]
    if pairs and not any(a and b for a, b in pairs) and any(a or b for a, b in pairs):
        if any(len("\n".join(t).strip().split("\n")) > 1 for t in got.values()):
            got = {k: t[::2] for k, t in got.items()}
    return {k: re.sub(r"\n{3,}", "\n\n", "\n".join(t).strip()) for k, t in got.items()}, bad


def import_(files, path):
    all_ = slots(files)
    got, bad = parse(path.read_text(encoding="utf-8-sig"), {s[1].lower() for s in all_})
    changed, missing = [], []
    for sec, ctx, who, n, most, old, where in all_:
        new = got.get(ctx.lower())
        if new is None:
            missing.append(ctx)
            continue
        lines = new.split("\n")
        if len(lines) > most:
            bad.append(f"{ctx}: {len(lines)} lines, but there is room for {most}")
        for l in lines:
            if len(l) > n:
                bad.append(f'{ctx}: "{l}" has {len(l)} letters, but there is room for {n}')
        odd = sorted({c for c in new if c != "\n" and not " " <= c <= "~" or c in "|;\\{}"})
        if where[0] == "modes" and "," in new:
            odd.append(",")
        if "]]" in new:
            odd.append("]]")
        if odd:
            bad.append(f"{ctx}: the game can't have {' '.join(odd)} here")
        if not new and ctx.endswith(("name", "line")):
            bad.append(f"{ctx}: is empty")
        if new != old:
            changed.append((ctx, old, new, where))
    if bad:
        print("nothing was changed, because of these mistakes:")
        for b in bad:
            print("  " + b)
        sys.exit(1)
    for ctx, old, new, where in changed:
        if where[0] in ("rites", "gifts", "story"):
            name, i, col = where
            rows, (a, b) = table(files["config"], name)
            rows[i][col] = new.replace("\n", ";")
            files["config"] = files["config"][:a] + "\n".join("|".join(r) for r in rows) + files["config"][b:]
        elif where[0] == "modes":
            def put(m):
                v = m[1].split(",")
                v[where[1]] = new.replace('"', '\\"')
                return 'modes=split"' + ",".join(v) + '"'
            files["config"] = re.sub(r'(?m)^modes=split"(.*)"', put, files["config"])
        else:
            f, a, b = where
            files[f] = re.sub("(" + a + ')((?:[^"\\\\\n]|\\\\.)*?)(?=' + b + ")",
                              lambda m: m[1] + new.replace('"', '\\"'), files[f])
        print(f"{ctx}:\n  - {old!r}\n  + {new!r}")
    # read everything back before it is saved
    now = {s[1]: s[5] for s in slots(files)}
    assert all(now[c] == new for c, _, new, _ in changed), "could not put the words back"
    for f, s in files.items():
        (SRC / f"{f}.lua").write_text(s, encoding="utf-8")
    print(f"{len(changed)} texts changed")
    if missing:
        print("not in the file, so left as they were: " + "; ".join(missing))
    if changed:
        print("now run tools/build.py --png")


if __name__ == "__main__":
    if len(sys.argv) not in (2, 3) or sys.argv[1] not in ("export", "import"):
        sys.exit(__doc__)
    path = Path(sys.argv[2]) if len(sys.argv) == 3 else SRC.parent / "script.txt"
    files = {f: (SRC / f"{f}.lua").read_text(encoding="utf-8") for f in ("config", "screens", "main")}
    (export if sys.argv[1] == "export" else import_)(files, path)
