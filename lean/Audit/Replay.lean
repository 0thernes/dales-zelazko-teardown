/-
Independent replay of the claimed disproof of the Dales–Żelazko conjecture.

This file adds no mathematics. It imports the verbatim upstream proof
(`Upstream/DalesZelazkoDisproof.lean`, sha256 9a4834d8...99dd) and re-checks its
final theorem against three differently phrased statements, then prints the
axioms the proof depends on.
-/
import Upstream.DalesZelazkoDisproof

namespace DZTeardown.Replay

/-- Guard 1: the platform checker's own guard, same shape as in `tools/check.sh`. -/
example : ¬ (type_of% @_root_.OMA.S_dales_zelazko_conjecture.main) := _root_.OMA.disproof

/-- Guard 2: the conjecture written out in full by us (no `type_of%`), so that the
statement being negated is visible in this file. `Ideal A` is Mathlib's left ideals,
`IsMaximal` is "coatom in the lattice of left ideals", `FG` is algebraic finite generation. -/
theorem not_dalesZelazko :
    ¬ (∀ (A : Type) [NormedRing A] [NormedAlgebra ℂ A] [CompleteSpace A],
        (∀ M : Ideal A, M.IsMaximal → M.FG) → Module.Finite ℂ A) :=
  _root_.OMA.disproof

/-- Guard 3: the same fact in witness form: there is a unital complex Banach algebra
all of whose maximal left ideals are finitely generated and which is not
finite-dimensional. -/
theorem exists_counterexample :
    ∃ (A : Type) (_ : NormedRing A) (_ : NormedAlgebra ℂ A) (_ : CompleteSpace A),
      (∀ M : Ideal A, M.IsMaximal → M.FG) ∧ ¬ Module.Finite ℂ A := by
  by_contra h
  apply not_dalesZelazko
  intro A _ _ _ hfg
  by_contra hfin
  exact h ⟨A, inferInstance, inferInstance, inferInstance, hfg, hfin⟩

end DZTeardown.Replay

#print axioms _root_.OMA.disproof
#print axioms DZTeardown.Replay.not_dalesZelazko
#print axioms DZTeardown.Replay.exists_counterexample
