"""Scan the Godot source tree for Win7-blocker symbols. Prints file:line:line."""
import os
import re
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else r"G:\godot\compiling\Godot 4.7.2 mono\godot-4.7.2-src"
PATTERN = sys.argv[2]
EXTS = {".cpp", ".h", ".c", ".cc", ".mm", ".py", ".rs", ".txt", ".toml", ".in", ".SConstruct", ".SConscript"}
SKIP_DIRS = {".git", "bin", ".godot", "__pycache__", "obj"}

rx = re.compile(PATTERN)
count = 0
for dirpath, dirnames, filenames in os.walk(ROOT):
    dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
    for fn in filenames:
        if os.path.splitext(fn)[1] not in EXTS and fn not in ("SConstruct", "SConscript"):
            continue
        path = os.path.join(dirpath, fn)
        try:
            with open(path, "r", encoding="utf-8", errors="ignore") as f:
                for i, line in enumerate(f, 1):
                    if rx.search(line):
                        rel = os.path.relpath(path, ROOT)
                        print(f"{rel}:{i}: {line.strip()[:180]}")
                        count += 1
        except OSError:
            pass
print(f"-- matches: {count} --")

