"""AutoHotkey variable names ignore case: T and t are the SAME variable.
This flags identifiers used with different capitalisation, which caused the
v1.4.0 'local variable has not been assigned' crash. Run: python scripts/check_case.py yens_macros.ahk"""
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
src = re.sub(r'"[^"\n]*"', '""', src)                # drop strings
src = re.sub(r"'[^'\n]*'", "''", src)
src = re.sub(r";[^\n]*", "", src)                    # drop comments
seen = {}
for name in re.findall(r"(?<![A-Za-z0-9_.])[A-Za-z_][A-Za-z0-9_]*", src):
    seen.setdefault(name.lower(), set()).add(name)
# AutoHotkey keywords/built-ins that are fine in any case
ok = {"if", "else", "return", "for", "in", "while", "try", "catch", "finally", "global", "static", "loop", "throw",
      "true", "false", "and", "or", "not", "is", "break", "continue", "switch", "case", "default", "until", "local"}
bad = {k: v for k, v in seen.items() if len(v) > 1 and k not in ok}
for k, v in sorted(bad.items()):
    print("Same variable, different case:", ", ".join(sorted(v)))

# In AutoHotkey v2 functions and variables share names: a local called Row hides the function Row()
funcs = {m.lower() for m in re.findall(r"^([A-Za-z_]\w*)\(.*\)\s*(?:\{|=>)", src, re.M)}
assigned = {m.lower() for m in re.findall(r"(?<![\w.\[])([A-Za-z_]\w*)\s*:=", src)}
loops = {v.lower() for pair in re.findall(r"\bfor\s+(\w+)(?:\s*,\s*(\w+))?\s+in", src) for v in pair if v}
params = set()
for plist in re.findall(r"^[A-Za-z_]\w*\(([^)]*)\)\s*\{", src, re.M):
    for prm in plist.split(","):
        m = re.match(r"\s*&?([A-Za-z_]\w*)", prm)
        if m:
            params.add(m.group(1).lower())
clash = sorted((assigned | loops | params) & funcs)
for c in clash:
    print("Variable has the same name as a function:", c)

if bad or clash:
    sys.exit(1)
print("Names OK")
