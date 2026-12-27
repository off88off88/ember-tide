#!/usr/bin/env python3
"""掃描專案用到的字，從 Noto TC 變體字型切出小字型。
用法：make_fonts.py <放有 NotoSansTC.ttf 與 NotoSerifTC.ttf 的資料夾>"""
import sys
from pathlib import Path
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

root = Path(__file__).resolve().parent.parent
src = Path(sys.argv[1])
chars = {chr(c) for c in range(32, 127)}
for p in [*root.glob("scripts/*.gd"), root / "project.godot"]:
    chars |= set(p.read_text(encoding="utf-8"))
chars |= set("　，。、！？：；「」『』（）《》〈〉…—·・％＋－×÷→←↑↓★☆●○◆◇■□▲▼✓✕")
chars -= {"\n", "\t"}
for name, out, w in [("NotoSansTC.ttf", "body.ttf", 600), ("NotoSerifTC.ttf", "title.ttf", 900)]:
    f = TTFont(src / name)
    o = subset.Options(); o.layout_features = ["kern", "liga"]; o.notdef_outline = True
    s = subset.Subsetter(o); s.populate(text="".join(chars)); s.subset(f)
    f = instantiateVariableFont(f, {"wght": w})
    miss = [c for c in chars if ord(c) not in f.getBestCmap()]
    f.save(root / "assets/fonts" / out)
    print(out, len(chars), "缺字:", "".join(miss))
