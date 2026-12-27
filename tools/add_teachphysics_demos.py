#!/usr/bin/env python3
"""Append the 'More demos and ideas' sections (adapted from teachphysics.org) to each chapter.
Run from the book root: python3 tools/add_teachphysics_demos.py   (safe to re-run)"""
import json, os, shutil
data = json.load(open("tools/teachphysics_demos.json", encoding="utf-8"))
os.makedirs("_originals/demos_backup", exist_ok=True)
for ch, sec in data.items():
    t = open(ch, encoding="utf-8").read()
    if "## More demos and ideas" in t:
        print("skip", ch); continue
    bak = os.path.join("_originals/demos_backup", ch)
    if not os.path.exists(bak): shutil.copy2(ch, bak)
    open(ch, "w", encoding="utf-8").write(t.rstrip() + "\n\n" + sec.rstrip() + "\n")
    print("added", ch, sec.count("\n### "))
