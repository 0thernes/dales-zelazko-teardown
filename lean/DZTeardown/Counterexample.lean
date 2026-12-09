/-
Copyright (c) 2026 Alexander Stephen Donahue.
Released under the MIT License or the Apache License 2.0, at your option, as described in the files
LICENSE-MIT and LICENSE.
-/
import DZTeardown.Dichotomy
import Upstream.DalesZelazkoDisproof

/-!
# The radical of the counterexample is not finitely quasinilpotent

This file applies the dichotomy theorem of `DZTeardown.Dichotomy` to the algebra
`WeightedAlg dzData` constructed in the verbatim upstream file `Upstream.DalesZelazkoDisproof`
(the claimed counterexample to the Dales–Żelazko conjecture).

The upstream file proves that every element `a` of the augmentation ideal has a power of norm
`< 1`, that the augmentation ideal is a finitely generated left ideal, and that the algebra is not
finite-dimensional. It states nothing about spectral radii of elements or about joint spectral
radii. Here we add, with machine-checked proofs:

* `DZTeardown.Counterexample.exists_pow_norm_lt_pow`: every element of the augmentation ideal is
  quasinilpotent (for every `ε > 0` some power satisfies `‖a ^ n‖ < ε ^ n`);
* `DZTeardown.Counterexample.exists_pos_forall_exists_wordProduct_le_norm`: for *every* finite
  family `g` generating the augmentation ideal as a left ideal there is `c > 0` such that for all
  `k` some product of `k` generators has norm at least `c ^ k`. So the joint spectral radius of
  every finite generating family is positive, although each single element is quasinilpotent.

This is a corrected and strengthened form of Corollary 1.2 of the audited preprint, whose printed
proof is not valid as written (see the audit report).
-/

open DalesZelazko.Counterexample

namespace DZTeardown.Counterexample

/-- Every vector of the degree-zero fiber is a scalar multiple of the graded unit. -/
theorem exists_eq_smul_hOne (D : GradedHilbertData) (v : D.H 0) : ∃ c : ℂ, v = c • hOne D := by
  refine ⟨((v : D.H 0) : Vec 0).ofLp Fin.elim0, ?_⟩
  ext w
  have hw : w = Fin.elim0 := funext fun i => i.elim0
  rw [hw]
  simp [hOne]

/-- Every element differs from a scalar multiple of the unit by an element of the augmentation
ideal, so the ideal has codimension at most one (exactly one when it is proper, which
`augIdeal_ne_top` in `CounterexampleExtras` shows for `dzData`). -/
theorem exists_sub_smul_one_mem_augIdeal (D : GradedHilbertData) (y : WeightedAlg D) :
    ∃ c : ℂ, y - c • (1 : WeightedAlg D) ∈ WeightedAlg.augIdeal D := by
  obtain ⟨c, hc⟩ := exists_eq_smul_hOne D (y.coeff 0)
  refine ⟨c, ?_⟩
  rw [WeightedAlg.mem_augIdeal_iff, WeightedAlg.sub_coeff, WeightedAlg.smul_coeff,
    WeightedAlg.one_coeff_zero, hc, sub_self]

/-- **Every element of the augmentation ideal of the counterexample is quasinilpotent.** -/
theorem exists_pow_norm_lt_pow (a : WeightedAlg dzData)
    (ha : a ∈ WeightedAlg.augIdeal dzData) {ε : ℝ} (hε : 0 < ε) :
    ∃ n : ℕ, 1 ≤ n ∧ ‖a ^ n‖ < ε ^ n := by
  have hmem : ((ε⁻¹ : ℝ) : ℂ) • a ∈ WeightedAlg.augIdeal dzData := by
    rw [Algebra.smul_def]
    exact Ideal.mul_mem_left _ _ ha
  obtain ⟨n, hn, hlt⟩ := dzData_exists_pow_norm_lt_one _ hmem
  refine ⟨n, hn, ?_⟩
  rw [smul_pow, norm_smul, norm_pow, Complex.norm_real, Real.norm_of_nonneg (inv_nonneg.2 hε.le),
    inv_pow] at hlt
  have hpos : 0 < ε ^ n := pow_pos hε n
  calc ‖a ^ n‖ = ε ^ n * ((ε ^ n)⁻¹ * ‖a ^ n‖) := by
        rw [← mul_assoc, mul_inv_cancel₀ hpos.ne', one_mul]
    _ < ε ^ n * 1 := mul_lt_mul_of_pos_left hlt hpos
    _ = ε ^ n := mul_one _

/-- **Corrected Corollary 1.2, for every generating family.** If a finite family `g` generates the
augmentation ideal of the counterexample as a left ideal, then there is `c > 0` such that for every
`k` some product of `k` members of `g` has norm at least `c ^ k`. -/
theorem exists_pos_forall_exists_wordProduct_le_norm {ι : Type} [Fintype ι]
    (g : ι → WeightedAlg dzData)
    (hg : Ideal.span (Set.range g) = WeightedAlg.augIdeal dzData) :
    ∃ c : ℝ, 0 < c ∧ ∀ k : ℕ, ∃ p ∈ wordProducts g k, c ^ k ≤ ‖p‖ := by
  refine DZTeardown.exists_pos_forall_exists_wordProduct_le_norm (𝕜 := ℂ)
    (Submodule.span ℂ {(1 : WeightedAlg dzData)}) g (fun y => ?_)
    (WeightedAlg.not_finite_weightedAlg dzData)
  obtain ⟨c, hc⟩ := exists_sub_smul_one_mem_augIdeal dzData y
  rw [← hg] at hc
  obtain ⟨a, ha⟩ := Ideal.mem_span_range_iff_exists_fun.1 hc
  refine ⟨c • 1, Submodule.smul_mem _ _ (Submodule.mem_span_singleton_self _), a, ?_⟩
  rw [ha]
  abel

/-- **Summary.** In the counterexample algebra, the augmentation ideal is a finitely generated left
ideal all of whose elements are quasinilpotent, and yet no finite generating family of it has
joint spectral radius zero: the word products of any such family are bounded below by `c ^ k`. -/
theorem augIdeal_not_finitely_quasinilpotent :
    (∀ a ∈ WeightedAlg.augIdeal dzData, ∀ ε : ℝ, 0 < ε → ∃ n : ℕ, 1 ≤ n ∧ ‖a ^ n‖ < ε ^ n) ∧
    (∃ (m : ℕ) (g : Fin m → WeightedAlg dzData),
      Ideal.span (Set.range g) = WeightedAlg.augIdeal dzData) ∧
    ∀ (ι : Type) [Fintype ι] (g : ι → WeightedAlg dzData),
      Ideal.span (Set.range g) = WeightedAlg.augIdeal dzData →
      ∃ c : ℝ, 0 < c ∧ ∀ k : ℕ, ∃ p ∈ wordProducts g k, c ^ k ≤ ‖p‖ := by
  refine ⟨fun a ha ε hε => exists_pow_norm_lt_pow a ha hε, ?_,
    fun ι _ g hg => exists_pos_forall_exists_wordProduct_le_norm g hg⟩
  obtain ⟨S, hS⟩ := WeightedAlg.augIdeal_fg dzData
  classical
  refine ⟨S.card, fun i => (S.equivFin.symm i : WeightedAlg dzData), ?_⟩
  rw [← hS]
  congr 1
  ext z
  constructor
  · rintro ⟨i, rfl⟩
    exact (S.equivFin.symm i).2
  · intro hz
    exact ⟨S.equivFin ⟨z, hz⟩, by simp⟩

end DZTeardown.Counterexample
