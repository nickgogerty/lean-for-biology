#!/usr/bin/env bash
# A knowingly false claim must fail the build. If it compiles, the decision procedure is unsound
# and every certificate in this repository is worthless. Run from the repository root.
set -uo pipefail
f=biocert/Projects/P05SyntheticCircuitsRepressilator.lean
trap 'cp /tmp/biocert_orig.lean "$f"' EXIT
cp "$f" /tmp/biocert_orig.lean

# The repressilator is a three-gene inhibition ring: (-1)^3 is negative, so it has no positive circuit.
python3 - "$f" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
s = s.replace(
    "theorem noPositiveCircuit : ¬ graph.HasPositiveCycle :=",
    "theorem falseClaim : graph.HasPositiveCycle :=\n"
    "  graph.hasCycleOfSign_of_witness (c := finList [0, 1, 2]) (by decide +kernel)\n\n"
    "theorem noPositiveCircuit : ¬ graph.HasPositiveCycle :=")
open(p, "w").write(s)
PY

if (cd biocert && lake build Projects.P05SyntheticCircuitsRepressilator) > /tmp/mutation.log 2>&1; then
  echo "FAIL: a knowingly false claim compiled. The decision procedure is not sound."
  exit 1
fi
echo "ok: the false claim was rejected by the kernel, as it must be."
