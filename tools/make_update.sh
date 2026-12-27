#!/usr/bin/env bash
# 產生遊戲內自動更新用的內容包與 latest.json，放到 build/update。
# 需要環境變數 VERSION（顯示用版本）；版本編號與基底取自 build.json。
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
OUT=build/update
rm -rf "$OUT" && mkdir -p "$OUT" && touch build/.gdignore
N=$(python3 -c 'import json;print(json.load(open("build.json"))["build"])')
# 遊戲內容沒有平台差異，電腦與手機共用同一包
"$GODOT" --headless --export-pack Windows "$OUT/game-$N.pck"
python3 - "$OUT" "$N" "$VERSION" <<'P'
import hashlib, json, os, sys
out, n, ver = sys.argv[1], int(sys.argv[2]), sys.argv[3]
f = f"game-{n}.pck"
b = open(os.path.join(out, f), "rb").read()
assert len(b) > 1_000_000, "更新包太小"
d = {"build": n, "version": ver, "base": json.load(open("build.json"))["base"],
     "pack": {"file": f, "size": len(b), "sha256": hashlib.sha256(b).hexdigest()}}
json.dump(d, open(os.path.join(out, "latest.json"), "w"), indent=1)
P
cat "$OUT/latest.json"
