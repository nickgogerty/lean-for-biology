#!/usr/bin/env python3
"""
conservation — SBML stoichiometry → exact conservation laws → kernel-checked Lean (project 08).

  python3 tools/conservation.py audit path/to/model.xml [asserted.json]

For each model:
  1. read the stoichiometric matrix from SBML (Level 2/3 core; boundary species excluded),
  2. compute a basis of the left null space over exact rationals and scale it to integers,
  3. classify every asserted invariant as implied or NOT implied,
  4. emit Lean so the kernel re-checks every classification:
       implied      -> `N.Conserves y`   (via yᵀN = 0, BioCert/Conservation.lean)
       not implied  -> `¬ N.Conserves y` with an explicit flux vector that breaks it.

This script is an untrusted finder. The Lean build is the check.
Standard library only. Rate laws, units and compartment volumes are ignored by design: see the
abstraction boundary in projects/08-biomodels-conservation-audit/manifest.json.
"""
from __future__ import annotations

import glob
import json
import math
import os
import sys
import xml.etree.ElementTree as ET
from fractions import Fraction

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FIXTURES = os.path.join(ROOT, "projects", "08-biomodels-conservation-audit", "fixtures")


def _local(tag):
    return tag.rsplit("}", 1)[-1]


def read_sbml(path):
    """Return (model_id, species list, reactions list, N[j][i] integer matrix)."""
    root = ET.parse(path).getroot()
    model = next(e for e in root.iter() if _local(e.tag) == "model")
    species, boundary = [], set()
    for e in model.iter():
        if _local(e.tag) == "species":
            species.append(e.get("id"))
            if e.get("boundaryCondition") == "true":
                boundary.add(e.get("id"))
    species = [s for s in species if s not in boundary]
    idx = {s: i for i, s in enumerate(species)}
    reactions, cols = [], []
    for r in model.iter():
        if _local(r.tag) != "reaction":
            continue
        col = [Fraction(0)] * len(species)
        for lst in r:
            kind = _local(lst.tag)
            if kind not in ("listOfReactants", "listOfProducts"):
                continue
            sgn = -1 if kind == "listOfReactants" else 1
            for ref in lst:
                s = ref.get("species")
                if s in idx:
                    col[idx[s]] += sgn * Fraction(ref.get("stoichiometry", "1"))
        if any(x.denominator != 1 for x in col):
            raise SystemExit(f"{path}: non-integer stoichiometry in {r.get('id')}; scale before auditing")
        reactions.append(r.get("id"))
        cols.append([int(x) for x in col])
    return model.get("id"), species, reactions, cols


def left_null_basis(cols, m):
    """Integer basis of {y : yᵀN = 0}, exact. Rows of the system are reactions."""
    A = [[Fraction(x) for x in c] for c in cols]  # r × m
    pivots, row = [], 0
    for col in range(m):
        p = next((k for k in range(row, len(A)) if A[k][col] != 0), None)
        if p is None:
            continue
        A[row], A[p] = A[p], A[row]
        pv = A[row][col]
        A[row] = [x / pv for x in A[row]]
        for k in range(len(A)):
            if k != row and A[k][col] != 0:
                f = A[k][col]
                A[k] = [a - f * b for a, b in zip(A[k], A[row])]
        pivots.append(col)
        row += 1
        if row == len(A):
            break
    free = [c for c in range(m) if c not in pivots]
    basis = []
    for f in free:
        y = [Fraction(0)] * m
        y[f] = Fraction(1)
        for r_, pc in enumerate(pivots):
            y[pc] = -A[r_][f]
        lcm = math.lcm(*[x.denominator for x in y])
        yi = [int(x * lcm) for x in y]
        g = math.gcd(*yi) or 1
        yi = [x // g for x in yi]
        if next(x for x in yi if x != 0) < 0:
            yi = [-x for x in yi]
        basis.append(yi)
    return nonnegative(basis)


def nonnegative(basis):
    """Prefer moiety-style (nonnegative) basis vectors: replace a mixed-sign vector by a small
    integer combination with another basis vector when that removes every negative entry."""
    out = [list(v) for v in basis]
    for i, v in enumerate(out):
        if min(v) >= 0:
            continue
        for j, w in enumerate(out):
            if i == j:
                continue
            for a, b in ((1, 1), (-1, 1), (1, 2), (-1, 2), (2, 1), (-2, 1)):
                c = [a * x + b * y for x, y in zip(v, w)]
                if any(c) and min(c) >= 0:
                    g = math.gcd(*c)
                    out[i] = [x // g for x in c]
                    break
            if min(out[i]) >= 0:
                break
    return out


def is_left_null(cols, y):
    return all(sum(a * b for a, b in zip(y, c)) == 0 for c in cols)


def breaking_flux(cols, y):
    """A unit flux on the first reaction that changes y·x."""
    for j, c in enumerate(cols):
        if sum(a * b for a, b in zip(y, c)) != 0:
            return [1 if k == j else 0 for k in range(len(cols))]
    return None


def pretty(y, species):
    out = ""
    for i, c in enumerate(y):
        if not c:
            continue
        term = (f"{abs(c)}·" if abs(c) != 1 else "") + species[i]
        out += (term if not out and c > 0 else (" − " if c < 0 else " + ") + term) if out else ("−" + term if c < 0 else term)
    return out


def lean_vec(v):
    return "[" + ", ".join(f"({x} : Int)" if x < 0 else str(x) for x in v) + "]"


def emit_model(path, asserted):
    mid, species, reactions, cols = read_sbml(path)
    m, r = len(species), len(cols)
    mod = "C08" + "".join(w[:1].upper() + w[1:] for w in mid.replace("-", "_").split("_"))
    basis = left_null_basis(cols, m)
    L = [f"/-\n  GENERATED by tools/conservation.py from {os.path.relpath(path, ROOT)} — do not edit.\n",
         "  Project 08 method on a fixture: every asserted invariant is classified, and the kernel",
         "  re-checks each classification. Exact integers; no rate law is consulted.\n-/",
         "import BioCert", "", "open BioCert BioCert.Stoich", "", f"namespace Projects.{mod}", "",
         "/-- Species, by index: " + ", ".join(f"`{i}` {s}" for i, s in enumerate(species)) + " -/",
         "def species : List String := [" + ", ".join(f'"{s}"' for s in species) + "]",
         "/-- Reactions, by index: " + ", ".join(f"`{j}` {x}" for j, x in enumerate(reactions)) + " -/",
         "def table : List (List Int) := [" + ", ".join(lean_vec(c) for c in cols) + "]", "",
         f"def N : Stoich {m} {r} := ⟨fun j i => (table.getD j.val []).getD i.val 0⟩", "",
         f"def vec (l : List Int) : Fin {m} → Int := fun i => l.getD i.val 0",
         f"def flux (l : List Int) : Fin {r} → Int := fun j => l.getD j.val 0", ""]
    out = {"model": mid, "file": os.path.relpath(path, ROOT), "species": species, "reactions": reactions,
           "implied_basis": [], "asserted": []}
    for k, y in enumerate(basis):
        desc = pretty(y, species)
        out["implied_basis"].append(desc)
        L += [f"/-- Implied invariant {k}: {desc}. -/",
              f"theorem implied_{k} : N.Conserves (vec {lean_vec(y)}) := N.conserves_of_B (by decide)", ""]
    for k, a in enumerate(asserted):
        y = [int(a["coefficients"].get(s, 0)) for s in species]
        ok = is_left_null(cols, y)
        rec = {"name": a["name"], "implied": ok}
        if ok:
            L += [f"/-- Asserted and implied: {a['name']}. -/",
                  f"theorem asserted_{k} : N.Conserves (vec {lean_vec(y)}) := N.conserves_of_B (by decide)", ""]
        else:
            v = breaking_flux(cols, y)
            rec["broken_by"] = reactions[v.index(1)]
            L += [f"/-- ASSERTED BUT NOT IMPLIED: {a['name']}. Reaction `{rec['broken_by']}` changes it. -/",
                  f"theorem asserted_{k}_not_implied : ¬ N.Conserves (vec {lean_vec(y)}) :=",
                  f"  fun h => absurd (h (flux {lean_vec(v)})) (by decide)", ""]
        out["asserted"].append(rec)
    L += [f"end Projects.{mod}", ""]
    return mod, "\n".join(L), out


def emit_all(out_dir):
    spec = json.load(open(os.path.join(FIXTURES, "asserted.json")))
    mods, res = [], []
    for path in sorted(glob.glob(os.path.join(FIXTURES, "*.xml"))):
        mod, src, out = emit_model(path, spec.get(os.path.basename(path), {}).get("asserted", []))
        open(os.path.join(out_dir, mod + ".lean"), "w").write(src)
        mods.append(mod)
        res.append(out)
        bad = [a["name"] for a in out["asserted"] if not a["implied"]]
        print(f"  {mod:<34} {len(out['species'])} species  {len(out['reactions'])} reactions  "
              f"{len(out['implied_basis'])} implied  {len(bad)} asserted-not-implied")
    return mods, res


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "audit":
        asserted = json.load(open(sys.argv[3]))["asserted"] if len(sys.argv) > 3 else []
        _, src, out = emit_model(sys.argv[2], asserted)
        print(json.dumps(out, indent=2))
    else:
        print(__doc__)
        sys.exit(2)
