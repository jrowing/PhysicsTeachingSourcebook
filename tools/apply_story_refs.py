#!/usr/bin/env python3
"""Add references, corrections, flags and new stories to the "Stories to enrich" sections.

Run from the book root:  python3 tools/apply_story_refs.py
Data comes from tools/story_refs.json; the bibliography is references.json.
Each changed chapter is backed up to _originals/refs_backup/ before it is touched.
Safe to run again: it skips stories that already carry a *Sources:* line.
"""
import json, os, re, shutil, sys

ROOT = os.getcwd()
DATA = json.load(open(os.path.join(ROOT, "tools", "story_refs.json"), encoding="utf-8"))
CITE, FIX, FLAG, NEWTITLE, NEW = (DATA[k] for k in ("CITE", "FIX", "FLAG", "NEWTITLE", "NEW"))
BACKUP = os.path.join(ROOT, "_originals", "refs_backup")
CREDIT_START = "*Several of these stories are retold"

problems, report = [], []


def sources_line(keys):
    return "*Sources:* [" + "; ".join("@" + k for k in keys) + "]"


def flag_line(note):
    return "[⚠ **Check this story:** " + note + "]{.unverified}"


def lookup(mapping, title):
    """Return the value whose key is a prefix of the title (longest wins)."""
    best = None
    for pre, val in mapping.items():
        if title.startswith(pre) and (best is None or len(pre) > len(best[0])):
            best = (pre, val)
    return best


def process(fname):
    path = os.path.join(ROOT, fname)
    text = open(path, encoding="utf-8").read()
    orig = text
    text = text.replace("### ", "### ")

    m = re.search(r"^## Stories to enrich\n(.*?)(?=^## )", text, re.S | re.M)
    if not m:
        problems.append(f"{fname}: no Stories section")
        return
    section = m.group(1)

    credit = ""
    ci = section.find(CREDIT_START)
    if ci >= 0:
        credit = section[ci:].rstrip("\n")
        section = section[:ci]

    parts = re.split(r"(?m)^### ", section)
    pre, stories = parts[0], parts[1:]
    out = [pre]
    used_fix, used_cite, used_flag = set(), set(), set()
    n_cited = 0

    for st in stories:
        title, _, body = st.partition("\n")
        title = title.rstrip()
        body = body.rstrip("\n")
        already = "*Sources:*" in body or "{.unverified}" in body

        hit = lookup(FIX.get(fname, {}), title)
        if hit and not already:
            used_fix.add(hit[0])
            for old, new in hit[1]:
                if old in body:
                    body = body.replace(old, new, 1)
                elif new not in body:
                    problems.append(f"{fname} / {title}: fix text not found: {old[:60]!r}")

        newt = NEWTITLE.get(fname, {}).get(title)

        if not already:
            fl = lookup(FLAG.get(fname, {}), title)
            if fl:
                used_flag.add(fl[0])
                body += "\n\n" + flag_line(fl[1])
            ct = lookup(CITE.get(fname, {}), title)
            if ct:
                used_cite.add(ct[0])
                body += "\n\n" + sources_line(ct[1])
                n_cited += 1
            elif not fl:
                problems.append(f"{fname} / {title}: no source and no flag")
        out.append(f"### {newt or title}\n{body}\n\n")

    added = 0
    existing = {re.split(r"\n", s, 1)[0].strip() for s in stories}
    for t, b, keys in NEW.get(fname, []):
        if t in existing:
            continue
        out.append(f"### {t}\n\n{b}\n\n{sources_line(keys)}\n\n")
        added += 1

    if credit:
        out.append(credit + "\n\n")
    new_section = "".join(out)
    text = text[:m.start(1)] + new_section + text[m.end(1):]

    for kind, table, used in (("fix", FIX, used_fix), ("cite", CITE, used_cite), ("flag", FLAG, used_flag)):
        for pre in set(table.get(fname, {})) - used:
            # a prefix may have been used on an earlier run
            if not re.search(r"(?m)^### " + re.escape(pre), orig):
                problems.append(f"{fname}: {kind} prefix matched no story: {pre!r}")

    if text != orig:
        os.makedirs(BACKUP, exist_ok=True)
        bak = os.path.join(BACKUP, fname)
        if not os.path.exists(bak):
            shutil.copy2(path, bak)
        open(path, "w", encoding="utf-8").write(text)
    report.append(f"{fname:26s} stories={len(stories)+added:2d} cited={n_cited:2d} new={added}")


chapters = sorted(set(CITE) | set(FIX) | set(FLAG) | set(NEW) | set(NEWTITLE))
chapters += [f for f in ("Statics.qmd", "VibrationsWaves.qmd") if f not in chapters]
for f in chapters:
    process(f)

print("\n".join(report))
print("\nPROBLEMS:" if problems else "\nNo problems.")
print("\n".join(problems))
