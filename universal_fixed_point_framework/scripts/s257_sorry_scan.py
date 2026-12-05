# -*- coding: utf-8 -*-
"""全库 sorry 全文扫描（第 279 批 §227 的第二条独立判据）。

与 `p7_lean_olean_audit.py` 的判据不同：后者只看行首 `sorry`（`strip` 后 `startswith`），
本脚本用正则 `\bsorry\b` 扫任意位置，先剥 `/- -/` 块注释、再剥 `--` 行注释，
因此能覆盖 `by sorry`、`exact sorry` 这类非行首写法。

同时统计全库声明量（行首 `theorem` / `lemma` / `def`），供状态文件记账。

用法：D:\pyenv\pyenv-win\versions\3.11.8\python.exe scripts\s257_sorry_scan.py
"""

import os, glob, re
SRC = r"E:\workspace\hyper-resolution\universal_fixed_point_framework\formal_proof\MUFPFormalization\src"
files = sorted(glob.glob(os.path.join(SRC, "**", "*.lean"), recursive=True))
hits = []
tok = re.compile(r"\bsorry\b")
blocks = re.compile(r"/-.*?-/", re.S)
for f in files:
    t = open(f, encoding="utf-8", errors="ignore").read()
    t2 = blocks.sub(lambda m: "\n" * m.group(0).count("\n"), t)
    t2 = re.sub(r"(?m)--.*$", "", t2)
    for i, line in enumerate(t2.split("\n"), 1):
        if tok.search(line):
            hits.append((os.path.basename(f), i, line.strip()[:40]))
print("files", len(files))
print("BROAD_SORRY_HITS", len(hits))
for h in hits[:12]: print("  ", h)
# 结构：def/theorem/lemma 计数与重复命名抽查
cnt = {"theorem":0, "lemma":0, "def":0}
for f in files:
    t = open(f, encoding="utf-8", errors="ignore").read()
    for k in cnt:
        cnt[k] += len(re.findall(r"(?m)^%s " % k, t))
print(cnt)