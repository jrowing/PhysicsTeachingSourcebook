#!/usr/bin/env python3
"""Append 'Classic demonstrations from 1938' (after Sutton 1938) to chapters, and add the
bibliography entry. Run from the book root: python3 tools/add_sutton_demos.py (safe to re-run)."""
import json, os, shutil
data = json.load(open("tools/sutton_demos.json", encoding="utf-8"))
os.makedirs("_originals/sutton_backup", exist_ok=True)
for ch, sec in data.items():
    t = open(ch, encoding="utf-8").read()
    if "## Classic demonstrations from 1938" in t:
        print("skip", ch); continue
    bak = os.path.join("_originals/sutton_backup", ch)
    if not os.path.exists(bak): shutil.copy2(ch, bak)
    open(ch, "w", encoding="utf-8").write(t.rstrip() + "\n\n" + sec.rstrip() + "\n")
    print("added", ch, sec.count("\n### "))
refs = json.load(open("references.json", encoding="utf-8"))
if not any(r["id"] == "sutton1938" for r in refs):
    refs.append({"id": "sutton1938", "type": "book", "title": "Demonstration Experiments in Physics",
                 "editor": [{"family": "Sutton", "given": "Richard Manliffe"}],
                 "publisher": "McGraw-Hill (for the American Association of Physics Teachers)",
                 "publisher-place": "New York", "issued": {"date-parts": [[1938]]}})
    json.dump(refs, open("references.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("added sutton1938 to references.json")
