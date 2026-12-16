/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so
  that the proposal in ../../projects.html can be argued with concretely:
  this is the shape the first project's output is intended to take.

  Wiring: Raghunandanan et al., mBio, January 2025 (doi 10.1128/mbio.02766-24).
  Every edge carries its source in network.json. The RpoS -> BosR edge is the
  one whose mechanism the authors could not identify.
-/
import BioCert.SignGraph
import BioCert.Certificates.Switch

namespace Lyme

def borreliaSwitch : SignGraph := .ofEdges
  [ (.rrp2_rpoN,  .rpoS_mRNA,    .pos)   -- sigma-N dependent transcription
  , (.bosR,       .rpoS_mRNA,    .pos)   -- binds 5' UTR, stabilises mRNA
  , (.rpoS_mRNA,  .rpoS_protein, .pos)   -- translation
  , (.rpoS_protein, .bosR,       .pos)   -- stabilises protein; MECHANISM UNKNOWN
  , (.rpoS_protein, .ospC,       .pos)
  , (.rpoS_protein, .ospA,       .neg) ] -- contested: BosR or RpoS?

/-- A positive cycle exists, so bistability is not excluded for any positive
    parameter assignment. -/
theorem switch_not_excluded : borreliaSwitch.HasPositiveCycle := by decide

/-- The sharper claim: the unexplained edge is load-bearing. If this holds,
    the mechanism the paper could not identify is what the switch depends on. -/
theorem needs_rpoS_to_bosR :
    ¬ (borreliaSwitch.erase .rpoS_protein .bosR).HasPositiveCycle := by decide

/-- What the certificate does NOT say. Printed beside every conclusion. -/
def boundary : AbstractionBoundary :=
  { ignores :=
      [ "spatial structure"
      , "ppGpp, Rrp1, PlzA, BadR, BmtA inputs"
      , "transcriptional regulation of bosR itself"
      , "host immune pressure"
      , "population heterogeneity" ]
  , claimsAbout := .modelOnly }

end Lyme
