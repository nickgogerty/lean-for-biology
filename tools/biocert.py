#!/usr/bin/env python3
"""
biocert — turn a signed interaction graph (network.json) into kernel-checked Lean certificates.

The split is the one SAT solvers use with LRAT proofs: this script is an *untrusted finder*.
It decides every structural question itself, then writes a Lean file stating the answers.
The Lean kernel re-decides each one with the verified procedure in biocert/BioCert/Decide.lean.
If this script is wrong, the build fails; nothing it says is trusted.

Usage
  python3 tools/biocert.py check projects/04-lac-operon/network.json   # print a certificate report
  python3 tools/biocert.py generate                                     # write biocert/Projects/*.lean + results.json

No dependencies beyond the Python standard library.
"""
from __future__ import annotations

import glob
import json
import os
import re
import sys
from dataclasses import dataclass, field

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "biocert", "Projects")
RESULTS = os.path.join(ROOT, "biocert", "results.json")

UNCERTAIN = re.compile(r"CONTESTED|UNKNOWN", re.I)


# ----------------------------------------------------------------------------------------------
# Graph model and the untrusted finder
# ----------------------------------------------------------------------------------------------

@dataclass
class Graph:
    species: list[str]
    edges: dict[tuple[int, int], int]  # (u, v) -> +1 / -1

    def without(self, e):
        d = dict(self.edges)
        d.pop(e, None)
        return Graph(self.species, d)

    def with_sign(self, e, s):
        d = dict(self.edges)
        d[e] = s
        return Graph(self.species, d)

    def circuits(self):
        """Every simple cycle once, rooted at its smallest vertex."""
        n = len(self.species)
        succ = {u: sorted(v for (a, v) in self.edges if a == u) for u in range(n)}
        out = []

        def dfs(root, path, seen):
            for v in succ[path[-1]]:
                if v == root:
                    out.append(list(path))
                elif v > root and v not in seen:
                    seen.add(v)
                    path.append(v)
                    dfs(root, path, seen)
                    path.pop()
                    seen.discard(v)

        for r in range(n):
            dfs(r, [r], {r})
        return out

    def sign_of(self, c):
        s = 1
        for i, u in enumerate(c):
            s *= self.edges[(u, c[(i + 1) % len(c)])]
        return s

    def has(self, sign):
        return any(self.sign_of(c) == sign for c in self.circuits())

    def sccs(self):
        """Tarjan; returns comp[v] numbered so every edge goes from a lower or equal comp."""
        n = len(self.species)
        succ = {u: [v for (a, v) in self.edges if a == u] for u in range(n)}
        index, low, on, st, comps, counter = {}, {}, set(), [], [], [0]

        def strong(v):
            index[v] = low[v] = counter[0]; counter[0] += 1
            st.append(v); on.add(v)
            for w in succ[v]:
                if w not in index:
                    strong(w); low[v] = min(low[v], low[w])
                elif w in on:
                    low[v] = min(low[v], index[w])
            if low[v] == index[v]:
                comp = []
                while True:
                    w = st.pop(); on.discard(w); comp.append(w)
                    if w == v:
                        break
                comps.append(comp)

        for v in range(n):
            if v not in index:
                strong(v)
        comps.reverse()  # Tarjan emits sinks first; reverse gives a topological order
        comp = {}
        for i, c in enumerate(comps):
            for v in c:
                comp[v] = i
        return comp

    def balance(self):
        """(sigma, level) proving every circuit positive, or None if a negative circuit exists."""
        comp = self.sccs()
        n = len(self.species)
        sigma = [None] * n
        inside = [(u, v, s) for (u, v), s in self.edges.items() if comp[u] == comp[v]]
        nbr = {u: [] for u in range(n)}
        for u, v, s in inside:
            nbr[u].append((v, s)); nbr[v].append((u, s))
        for r in range(n):
            if sigma[r] is not None:
                continue
            sigma[r] = 1
            stack = [r]
            while stack:
                u = stack.pop()
                for v, s in nbr[u]:
                    want = sigma[u] * s
                    if sigma[v] is None:
                        sigma[v] = want; stack.append(v)
                    elif sigma[v] != want:
                        return None
        return sigma, [comp[v] for v in range(n)]

    def load_bearing(self, sign):
        if not self.has(sign):
            return []
        return [e for e in sorted(self.edges) if not self.without(e).has(sign)]


@dataclass
class Variant:
    key: str          # Lean identifier suffix
    label: str        # human description
    graph: Graph
    changed: tuple | None = None


@dataclass
class Network:
    path: str
    data: dict
    slug: str
    module: str
    graph: Graph
    uncertain: list = field(default_factory=list)  # (edge, sign, confidence, basis)

    @property
    def species(self):
        return self.graph.species


def load(path: str) -> Network:
    data = json.load(open(path))
    species = data["species"]
    idx = {s: i for i, s in enumerate(species)}
    edges, uncertain = {}, []
    for e in data["edges"]:
        u, v, s = idx[e["from"]], idx[e["to"]], int(e["sign"])
        conf = e.get("confidence", "")
        if (u, v) in edges:
            raise SystemExit(f"{path}: duplicate edge {e['from']} -> {e['to']}; split it first")
        if s != 0:
            edges[(u, v)] = s
        if UNCERTAIN.search(conf) or s == 0:
            uncertain.append(((u, v), s, conf, e.get("basis", "")))
    folder = os.path.basename(os.path.dirname(path))
    stem = os.path.splitext(os.path.basename(path))[0].replace("network", "").strip("-")
    slug = folder + (("/" + stem) if stem else "")
    num = folder.split("-")[0]
    words = re.split(r"[^A-Za-z0-9]+", "-".join(folder.split("-")[1:] + ([stem] if stem else [])))
    module = "P" + num + "".join(w[:1].upper() + w[1:] for w in words if w)
    return Network(path, data, slug, module, Graph(species, edges), uncertain)


def variants(net: Network) -> list[Variant]:
    out = [Variant("base", "as listed in network.json", net.graph)]
    g = net.graph
    for k, (e, s, conf, basis) in enumerate(net.uncertain, start=1):
        a, b = net.species[e[0]], net.species[e[1]]
        if s == 0:
            out.append(Variant(f"v{k}_present", f"{a} → {b} present and activating ({conf})", g.with_sign(e, 1), e))
        else:
            out.append(Variant(f"v{k}_absent", f"{a} → {b} absent ({conf})", g.without(e), e))
            out.append(Variant(f"v{k}_flipped", f"{a} → {b} with the opposite sign ({conf})", g.with_sign(e, -s), e))
    return out


# ----------------------------------------------------------------------------------------------
# Lean emission
# ----------------------------------------------------------------------------------------------

def lean_sign(s):
    return ".pos" if s > 0 else ".neg"


def fin(i):
    return f"⟨{i}, by decide⟩"


def lean_list(xs):
    return "[" + ", ".join(xs) + "]"


def proof_has(gname, g, c, sign):
    return f"{gname}.hasCycleOfSign_of_witness (c := finList {lean_list(str(i) for i in c)}) (by decide +kernel)"


def proof_not(gname, g, sign):
    """Cheapest sound proof that `g` has no circuit of `sign`."""
    if sign < 0:
        b = g.balance()
        if b is not None:
            sig, lvl = b
            sl = lean_list(".pos" if x > 0 else ".neg" for x in sig)
            ll = lean_list(str(x) for x in lvl)
            return (f"no_negative_of_balanced (σ := fun i => ({sl} : List Sign).getD i.val .pos)\n"
                    f"    (lvl := fun i => ({ll} : List Nat).getD i.val 0) (by decide +kernel)")
    return f"{gname}.not_hasCycleOfSign_of_scan (by decide +kernel)"


def lean_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def edge_name(net, e):
    return f"{net.species[e[0]]} → {net.species[e[1]]}"


def cyc_str(net, g, c):
    names = [net.species[i] for i in c] + [net.species[c[0]]]
    return " → ".join(names) + f"  ({'+' if g.sign_of(c) > 0 else '−'})"


def emit(net: Network) -> tuple[str, dict]:
    n = len(net.species)
    L = []
    w = L.append
    w("/-")
    w(f"  GENERATED by tools/biocert.py from {os.path.relpath(net.path, ROOT)} — do not edit by hand.")
    w("")
    w(f"  {net.data.get('title', net.slug)}")
    w("")
    w("  Every theorem below is decided by the Lean kernel with the verified procedure in")
    w("  BioCert/Decide.lean. The generator only proposes; a wrong proposal fails the build.")
    w("  Results are about this signed graph, which is itself unreviewed (CONTRIBUTING.md,")
    w("  review question 1). They are never claims about the organism.")
    w("-/")
    w("import BioCert")
    w("")
    w("open BioCert BioCert.SignGraph")
    w("")
    w(f"namespace Projects.{net.module}")
    w("")
    w("/-- Species, by index:")
    for i, s in enumerate(net.species):
        w(f"    `{i}` {s}")
    w("-/")
    w(f"def species : List String := [{', '.join(lean_str(s) for s in net.species)}]")
    w("")
    w(f"def graph : SignGraph {n} := ⟨[")
    items = sorted(net.graph.edges.items())
    for k, ((u, v), s) in enumerate(items):
        meta = next(e for e in net.data["edges"] if e["from"] == net.species[u] and e["to"] == net.species[v])
        sep = "  " if k == 0 else ", "
        w(f"  {sep}(⟨{u}, by decide⟩, ⟨{v}, by decide⟩, {lean_sign(s)})  -- {net.species[u]} → {net.species[v]} · {meta.get('confidence', '')}")
    w("  ]⟩")
    w("")
    w("theorem wellFormed : graph.WellFormed := by decide +kernel")
    w("")

    result = {"id": net.slug, "title": net.data.get("title", ""), "species": net.species,
              "file": f"biocert/Projects/{net.module}.lean", "variants": []}
    certs = []

    for var in variants(net):
        g = var.graph
        p = "" if var.key == "base" else var.key + "_"
        gname = "graph" if var.key == "base" else f"graph_{var.key}"
        w(f"/-! ## Variant `{var.key}`: {var.label} -/")
        w("")
        if var.key != "base":
            u, v = var.changed
            if var.changed in g.edges:
                expr = f"graph.setEdge {fin(u)} {fin(v)} {lean_sign(g.edges[var.changed])}"
            else:
                expr = f"graph.eraseEdge {fin(u)} {fin(v)}"
            w(f"def {gname} : SignGraph {n} := {expr}")
            w("")
        circ = g.circuits()
        pos, neg = g.has(1), g.has(-1)
        vres = {"key": var.key, "label": var.label,
                "circuits": [cyc_str(net, g, c) for c in circ],
                "positive": pos, "negative": neg, "loadBearingPositive": [], "loadBearingNegative": []}
        for sign, has, word, nm in ((1, pos, "positive", "Positive"), (-1, neg, "negative", "Negative")):
            s_lean = lean_sign(sign)
            if has:
                wit = next(c for c in circ if g.sign_of(c) == sign)
                w(f"/-- A {word} circuit exists, e.g. {cyc_str(net, g, wit)}. -/")
                w(f"theorem {p}has{nm}Circuit : {gname}.Has{nm}Cycle :=")
                w(f"  {proof_has(gname, g, wit, sign)}")
            else:
                w(f"/-- No {word} circuit, for every parameter value: the graph alone decides it. -/")
                w(f"theorem {p}no{nm}Circuit : ¬ {gname}.Has{nm}Cycle :=")
                w(f"  {proof_not(gname, g, sign)}")
            w("")
            if has:
                lb = g.load_bearing(sign)
                vres["loadBearing" + nm] = [edge_name(net, e) for e in lb]
                for (u, v) in lb:
                    w(f"/-- Every {word} circuit uses {net.species[u]} → {net.species[v]}. -/")
                    w(f"theorem {p}loadBearing{nm}_{u}_{v} : {gname}.LoadBearing {s_lean} {fin(u)} {fin(v)} :=")
                    w(f"  ⟨{p}has{nm}Circuit, {proof_not(f'({gname}.eraseEdge {fin(u)} {fin(v)})', g.without((u, v)), sign)}⟩")
                    w("")
        result["variants"].append(vres)

        if var.key == "base":
            # certificate documents for the base model
            certs.append(("switch",
                          "notExcluded" if pos else "excluded",
                          ("A positive circuit exists, so multistationarity is not excluded."
                           if pos else
                           "No positive circuit: multistationarity is excluded for every parameter value."),
                          f"graph.HasPositiveCycle" if pos else "¬ graph.HasPositiveCycle",
                          "hasPositiveCircuit" if pos else "noPositiveCircuit", "thomasPositive"))
            certs.append(("oscillation",
                          "notExcluded" if neg else "excluded",
                          ("A negative circuit exists, so sustained oscillation is not excluded."
                           if neg else
                           "No negative circuit: sustained oscillation is excluded for every parameter value."),
                          "graph.HasNegativeCycle" if neg else "¬ graph.HasNegativeCycle",
                          "hasNegativeCircuit" if neg else "noNegativeCircuit", "thomasNegative"))
            for (u, v) in (g.load_bearing(1) if pos else []):
                certs.append((f"requires_{u}_{v}", "required",
                              f"Every positive circuit uses {net.species[u]} → {net.species[v]}: "
                              f"the switch capacity of this model depends on that edge.",
                              f"graph.LoadBearing .pos {fin(u)} {fin(v)}", f"loadBearingPositive_{u}_{v}", "thomasPositive"))

    boundary = net.data.get("abstraction_boundary") or ["claims concern this model only"]
    w("/-! ## Certificate documents (base model) -/")
    w("")
    w(f"def boundary : List String := [")
    for k, b in enumerate(boundary):
        w(f"  {'  ' if k == 0 else ', '}{lean_str(b)}")
    w("  ]")
    w("")
    w("def certificates : List Certificate := [")
    for k, (cid, mod, prose, claim, proof, bridge) in enumerate(certs):
        w(f"  {' ' if k == 0 else ','} {{ id := {lean_str(net.slug + '#' + cid)}")
        w(f"    , subject := {lean_str(os.path.relpath(net.path, ROOT))}")
        w(f"    , modality := .{mod}")
        w(f"    , prose := {lean_str(prose)}")
        w(f"    , claim := {claim}, proof := {proof}")
        w(f"    , boundary := boundary, boundary_nonempty := by decide")
        w(f"    , bridges := [{bridge}] }}")
    w("  ]")
    w("")
    w(f"end Projects.{net.module}")
    w("")
    result["certificates"] = [{"id": c[0], "modality": c[1], "prose": c[2]} for c in certs]
    result["boundary"] = boundary
    return "\n".join(L), result


# ----------------------------------------------------------------------------------------------
# Commands
# ----------------------------------------------------------------------------------------------

def all_networks():
    return sorted(glob.glob(os.path.join(ROOT, "projects", "*", "network*.json")))


def cmd_generate():
    os.makedirs(OUT_DIR, exist_ok=True)
    for f in glob.glob(os.path.join(OUT_DIR, "P*.lean")):
        os.remove(f)
    results, modules = [], []
    for path in all_networks():
        net = load(path)
        src, res = emit(net)
        open(os.path.join(OUT_DIR, net.module + ".lean"), "w").write(src)
        results.append(res)
        modules.append(net.module)
        print(f"  {net.module:<34} {len(net.species):>2} species  {len(net.graph.edges):>2} edges  "
              f"{len(res['variants'])} variant(s)")
    from conservation import emit_all as emit_conservation  # noqa: E402
    cmods, cres = emit_conservation(OUT_DIR)
    modules += cmods
    open(os.path.join(ROOT, "biocert", "Projects.lean"), "w").write(
        "-- GENERATED by tools/biocert.py\n" + "".join(f"import Projects.{m}\n" for m in modules))
    json.dump({"networks": results, "conservation": cres}, open(RESULTS, "w"), indent=2, ensure_ascii=False)
    print(f"wrote {len(modules)} modules and {os.path.relpath(RESULTS, ROOT)}")


def cmd_check(path):
    net = load(path)
    _, res = emit(net)
    print(f"\n{res['title']}\n{'=' * len(res['title'])}")
    for v in res["variants"]:
        print(f"\n[{v['key']}] {v['label']}")
        for c in v["circuits"]:
            print(f"   circuit  {c}")
        print(f"   positive circuit: {'yes' if v['positive'] else 'NONE — switch excluded'}")
        print(f"   negative circuit: {'yes' if v['negative'] else 'NONE — oscillation excluded'}")
        if v["loadBearingPositive"]:
            print(f"   switch requires:  {', '.join(v['loadBearingPositive'])}")
        if v["loadBearingNegative"]:
            print(f"   oscillation requires: {', '.join(v['loadBearingNegative'])}")
    print("\nAbstraction boundary (printed beside every conclusion):")
    for b in res["boundary"]:
        print(f"   - {b}")
    print("\nThese answers are proposals. `lake build` in biocert/ has the kernel re-decide each one.\n")


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    if len(sys.argv) >= 2 and sys.argv[1] == "generate":
        cmd_generate()
    elif len(sys.argv) >= 3 and sys.argv[1] == "check":
        cmd_check(sys.argv[2])
    else:
        print(__doc__)
        sys.exit(2)
