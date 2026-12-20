#!/usr/bin/env python3
"""Benchmark the kernel on synthetic signed graphs: python3 tools/bench.py N EXTRA_EDGES SEED."""
import json, os, random, subprocess, sys, tempfile, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import biocert

def synth(n, extra, seed, balanced):
    rnd = random.Random(seed)
    sigma = [rnd.choice([1, -1]) for _ in range(n)]
    E = {}
    def add(u, v):
        E[(u, v)] = sigma[u] * sigma[v] if balanced else rnd.choice([1, -1])
    for i in range(n): add(i, (i + 1) % n)
    while len(E) < n + extra:
        u, v = rnd.randrange(n), rnd.randrange(n)
        if u != v and (u, v) not in E and abs(u - v) < 5: add(u, v)
    sp = [f"x{i}" for i in range(n)]
    return {"id": f"bench-{n}-{extra}-{seed}", "title": f"synthetic n={n}", "species": sp,
            "edges": [{"from": sp[u], "to": sp[v], "sign": s, "basis": "synthetic", "confidence": "synthetic"}
                      for (u, v), s in sorted(E.items())],
            "abstraction_boundary": ["synthetic benchmark"]}

if __name__ == "__main__":
    n, extra, seed = map(int, sys.argv[1:4]); balanced = len(sys.argv) > 4
    d = tempfile.mkdtemp(); folder = os.path.join(d, f"99-bench{n}"); os.makedirs(folder)
    path = os.path.join(folder, "network.json"); json.dump(synth(n, extra, seed, balanced), open(path, "w"))
    net = biocert.load(path); src, res = biocert.emit(net)
    lean = os.path.join(biocert.ROOT, "biocert", f".bench_{n}.lean"); open(lean, "w").write(src)
    t = time.time()
    r = subprocess.run(["lake", "env", "lean", lean], cwd=os.path.join(biocert.ROOT, "biocert"), capture_output=True, text=True)
    os.remove(lean)
    v = res["variants"][0]
    print(f"n={n} edges={len(net.graph.edges)} circuits={len(v['circuits'])} +:{v['positive']} -:{v['negative']} "
          f"loadbearing+={len(v['loadBearingPositive'])} kernel={time.time()-t:.1f}s ok={r.returncode==0}")
    if r.returncode: print((r.stdout + r.stderr)[:1500])
