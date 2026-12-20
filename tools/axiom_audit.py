#!/usr/bin/env python3
"""
axiom_audit — print the axioms behind every theorem in biocert/ and fail on anything non-standard.

Allowed: propext, Classical.choice, Quot.sound (Lean's three standard axioms).
Rejected: sorryAx, Lean.ofReduceBool (native_decide), and any user `axiom`.
"It compiles in Lean" is not enough; this is the second half of the check.
"""
import glob, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
B = os.path.join(ROOT, "biocert")
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}

names = []
for f in sorted(glob.glob(os.path.join(B, "BioCert", "*.lean")) + glob.glob(os.path.join(B, "Projects", "*.lean"))):
    src = open(f).read()
    ns = re.findall(r"^namespace ([\w.]+)", src, re.M)
    for m in re.finditer(r"^(?:@\[[^\]]*\]\s*)?theorem ([\w']+)", src, re.M):
        # resolve the innermost namespace open at the theorem's position
        stack = []
        for line in src[:m.start()].splitlines():
            if line.startswith("namespace "): stack.append(line.split()[1])
            elif line.startswith("end ") and stack and line.split()[1] == stack[-1]: stack.pop()
        names.append(".".join(stack + [m.group(1)]))

probe = os.path.join(B, ".axiom_probe.lean")
open(probe, "w").write("import BioCert\nimport Projects\n" + "".join(f"#print axioms {n}\n" for n in names))
r = subprocess.run(["lake", "env", "lean", probe], cwd=B, capture_output=True, text=True)
os.remove(probe)
out = r.stdout + r.stderr
if r.returncode != 0:
    print(out); sys.exit(1)
used, bad = set(), []
for block in re.split(r"\n(?=')", out):
    m = re.match(r"'([^']+)' (?:depends on axioms: \[(.*?)\]|does not depend on any axioms)", block, re.S)
    if not m: continue
    axs = {a.strip() for a in (m.group(2) or "").replace("\n", " ").split(",") if a.strip()}
    used |= axs
    if axs - ALLOWED: bad.append((m.group(1), sorted(axs - ALLOWED)))
print(f"audited {len(names)} theorems; axioms used anywhere: {sorted(used) or 'none'}")
for n, a in bad: print(f"  NON-STANDARD: {n} uses {a}")
sys.exit(1 if bad else 0)
