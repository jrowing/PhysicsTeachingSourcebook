#!/usr/bin/env python3
"""Turn inline "Age range: ... Apparatus required: ..." text into Quarto Practical Info
callouts, and merge Gravity-style separate Equipment / Age range callouts into one.

Run from the book folder:  python3 tools/add_practical_boxes.py  [files...]
With no files given it processes every .qmd in the folder. Changed files are backed up
to _originals/ first (an existing backup is never overwritten).
"""
import glob
import os
import re
import shutil
import sys

STAR = "{{< fa star >}}"
KS = [("KS3", 11, 14), ("KS4", 14, 16), ("KS5", 16, 18)]
START = re.compile(r"(Age range\s*:|Apparatus(?: required)?\s*:)", re.I)
ITEM_SPLIT = re.compile(r"\s*(?:•|·|\^[o0O]\^|(?<=\s)'|^'|\x95)\s*")


def ks_stars(ages):
    out = []
    for name, lo, hi in KS:
        best = 0.0
        for a, b in ages:
            best = max(best, max(0, min(b, hi) - max(a, lo)) / (hi - lo))
        out.append((name, 1 if best == 0 else 2 + round(3 * best)))
    return out


def callout(equip_lines, age_lines):
    return [
        "",
        '::::::: {.callout-note collapse="true"}',
        "## Practical Info:",
        "",
        ":::::: columns",
        '::: {.column width="45%"}',
        "**Equipment**",
        "",
        *equip_lines,
        ":::",
        "",
        '::: {.column width="10%"}',
        "<!-- empty column to create gap -->",
        ":::",
        "",
        '::: {.column width="45%"}',
        "**Age range / Keystage**",
        "",
        *age_lines,
        ":::",
        "::::::",
        ":::::::",
        "",
    ]


def practical_callout(text):
    text = re.sub(r"(^|\n)\s*>\s?", r"\1", text)
    text = re.sub(r"\s+", " ", text).strip()
    m = re.search(r"Apparatus(?: required)?\s*:?", text, re.I)
    app_txt, head = (text[m.end():], text[:m.start()]) if m else ("", text)
    a = re.search(r"Age range\s*:\s*(.*)", head, re.I)
    age_txt = a.group(1).strip() if a else ""
    ages = [(int(x), int(y)) for x, y in re.findall(r"(\d{1,2})\s*[-–—]+\s*(\d{1,2})", age_txt)]
    items = []
    for i in ITEM_SPLIT.split(app_txt):
        i = i.strip(" ,;.")
        if i and i not in items:
            items.append(i)
    if not items and not age_txt:
        return None
    equip = []
    for i in items or ["*Not listed*"]:
        equip += ["-   " + i, ""]
    age = []
    if ages:
        for k, n in ks_stars(ages):
            age += ["%s: %s" % (k, " ".join([STAR] * n)), ""]
    if age_txt:
        age += ["*Age range: %s*" % age_txt, ""]
    if not age:
        age = ["*Not given*", ""]
    return callout(equip, age)


def raw_practicals(lines):
    out, i, in_div = [], 0, 0
    while i < len(lines):
        line = lines[i]
        fence = re.match(r"^\s*(:{3,})\s*(.*)$", line)
        if fence:
            in_div += 1 if fence.group(2).strip() else -1
            in_div = max(in_div, 0)
        m = START.search(line)
        if not m or in_div or line.lstrip().startswith("#"):
            out.append(line)
            i += 1
            continue
        prefix = line[:m.start()]
        if prefix.strip() not in ("", ">"):
            out.append(prefix.rstrip())
        block = [line[m.start():]]
        j = i + 1
        while j < len(lines):
            l = lines[j].strip()
            nxt = next((x.strip() for x in lines[j + 1:j + 4] if x.strip()), "")
            if l in ("", ">"):
                if nxt.startswith(">") and (START.search(nxt) or re.match(r">\s*[•'·]", nxt)):
                    j += 1
                    continue
                break
            if START.search(l) or re.match(r"^>?\s*[•'·^]", l):
                block.append(l)
                j += 1
                continue
            break
        box = practical_callout("\n".join(block))
        out += box if box else block
        i = j
    return out


PAIR = re.compile(
    r"^:::+ *\{?\.?callout-\w+[^\n]*\n#{1,6} *Equipment:?[^\n]*(?P<eq>(?:(?!\n:::).)*?)\n:::+ *\n\s*\n*"
    r"^:::+ *\{?\.?callout-\w+[^\n]*\n#{1,6} *Age range[^\n]*(?P<age>(?:(?!\n:::).)*?)\n:::+ *$",
    re.M | re.S)


def merge_pairs(text):
    def rep(m):
        eq = [l for l in m.group("eq").strip().split("\n")] if m.group("eq").strip() else ["*Not listed*"]
        age = [l for l in m.group("age").strip().split("\n")]
        return "\n".join(callout(eq + [""], age + [""])).strip("\n")
    return PAIR.sub(rep, text)


def tidy_stars(text):
    text = text.replace("{{\\< fa star \\>}}", STAR)
    return re.sub(r"(\{\{< fa star >\}\})(?=\{\{<)", r"\1 ", text)


def split_front_matter(src):
    m = re.match(r"^---\n.*?\n---\n", src, re.S)
    return (src[:m.end()], src[m.end():]) if m else ("", src)


def process(path):
    src = open(path, encoding="utf-8").read()
    fm, body = split_front_matter(src)
    body = tidy_stars(body)
    body = merge_pairs(body)
    body = "\n".join(raw_practicals(body.split("\n")))
    body = re.sub(r"\n{3,}", "\n\n", body)
    new = fm + body
    if new == src:
        return 0
    os.makedirs("_originals", exist_ok=True)
    backup = os.path.join("_originals", os.path.basename(path))
    if not os.path.exists(backup):
        shutil.copy2(path, backup)
    open(path, "w", encoding="utf-8").write(new)
    return new.count("## Practical Info:") - src.count("## Practical Info:")


if __name__ == "__main__":
    files = sys.argv[1:] or sorted(glob.glob("*.qmd"))
    total = 0
    for f in files:
        n = process(f)
        if n:
            print("%-26s +%d boxes" % (f, n))
            total += n
    print("total new boxes:", total)
