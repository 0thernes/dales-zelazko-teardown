/-
Copyright (c) 2026 Alexander Stephen Donahue.
Released under the MIT License or the Apache License 2.0, at your option, as described in the files
LICENSE-MIT and LICENSE.
-/
import DZTeardown.Counterexample
import DZTeardown.Corollaries

/-!
# The counterexample meets every hypothesis of the corollary except finite quasinilpotence

This file applies `DZTeardown.Corollaries` to the algebra `WeightedAlg dzData` of the verbatim
upstream file `Upstream.DalesZelazkoDisproof`. With machine-checked proofs:

* `eq_augIdeal_of_isMaximal`, `isMaximal_augIdeal`: the augmentation ideal is the unique maximal
  left ideal;
* `hasFiniteCodim_augIdeal`: it has finite codimension, since every element is a scalar multiple
  of the unit plus an element of the ideal (so the codimension is at most one; that it is exactly
  one, as the ideal is proper, is not stated here);
* `not_finitelyQuasinilpotent_augIdeal`: it is not finitely quasinilpotent;
* `counterexample_satisfies_all_but_finite_quasinilpotence`: so the hypothesis "finitely
  quasinilpotent" of `DZTeardown.dalesZelazko_of_finitelyQuasinilpotent` cannot be dropped;
* `spectralRadius_eq_zero_of_mem_augIdeal`: every element of the augmentation ideal has spectral
  radius zero;
* `jacobson_bot_eq_augIdeal`, `ring_jacobson_eq_augIdeal`: the augmentation ideal is the Jacobson
  radical;
* `exists_eq_sum_mul_single`: every element of the augmentation ideal is a left combination of the
  degree-one elements `single D 1 (e i)`, for any orthonormal basis `e` of `D.H 1`;
* `exists_two_generators`: the augmentation ideal of the counterexample is generated, as a left
  ideal, by two elements.

The upstream proof of finite generation (`WeightedAlg.augIdeal_fg`) uses two private lemmas; the
section `TwoGenerators` reproves them (`coeff_ext`, `sum_tprod_contractRight_eq`) from the public
upstream API.
-/

open DalesZelazko.Counterexample

namespace DZTeardown.Counterexample

/-- The augmentation ideal of the counterexample is a proper left ideal: it does not contain the
unit. -/
theorem augIdeal_ne_top : WeightedAlg.augIdeal dzData ≠ ⊤ := by
  intro htop
  have h1 : (1 : WeightedAlg dzData) ∈ WeightedAlg.augIdeal dzData := htop ▸ Submodule.mem_top
  rw [WeightedAlg.mem_augIdeal_iff, WeightedAlg.one_coeff_zero] at h1
  have hn := norm_hOne dzData
  rw [h1, Submodule.coe_zero, norm_zero] at hn
  exact zero_ne_one hn

/-- **Uniqueness of the maximal left ideal.** Every maximal left ideal of the counterexample
algebra is the augmentation ideal. -/
theorem eq_augIdeal_of_isMaximal (M : Ideal (WeightedAlg dzData)) (hM : M.IsMaximal) :
    M = WeightedAlg.augIdeal dzData := by
  have hsub : M ≤ WeightedAlg.augIdeal dzData := by
    intro x hx
    obtain ⟨c, hc⟩ := exists_sub_smul_one_mem_augIdeal dzData x
    by_cases hc0 : c = 0
    · rwa [hc0, zero_smul, sub_zero] at hc
    · exfalso
      have hy : c⁻¹ • x - 1 ∈ WeightedAlg.augIdeal dzData := by
        have heq : c⁻¹ • x - 1 = c⁻¹ • (x - c • 1) := by
          rw [smul_sub, smul_smul, inv_mul_cancel₀ hc0, one_smul]
        rw [heq, Algebra.smul_def]
        exact Ideal.mul_mem_left _ _ hc
      obtain ⟨n, hn, hlt⟩ := dzData_exists_pow_norm_lt_one _ hy
      have hu : IsUnit (1 + (c⁻¹ • x - 1)) :=
        WeightedAlg.isUnit_one_add_of_pow_norm_lt_one _ hn hlt
      rw [add_sub_cancel] at hu
      have hmem : c⁻¹ • x ∈ M := by
        rw [Algebra.smul_def]
        exact M.mul_mem_left _ hx
      exact hM.ne_top (M.eq_top_of_isUnit_mem hmem hu)
  exact hM.eq_of_le augIdeal_ne_top hsub

/-- **The augmentation ideal is maximal.** It is proper (`augIdeal_ne_top`), and every element is
a scalar multiple of the unit plus an element of it (`exists_sub_smul_one_mem_augIdeal`), so
every strictly larger left ideal contains the unit. -/
theorem isMaximal_augIdeal : (WeightedAlg.augIdeal dzData).IsMaximal := by
  rw [Ideal.isMaximal_iff]
  refine ⟨fun h1 => augIdeal_ne_top ((Ideal.eq_top_iff_one _).2 h1),
    fun J x hle hx hxJ => ?_⟩
  obtain ⟨c, hc⟩ := exists_sub_smul_one_mem_augIdeal dzData x
  have hc0 : c ≠ 0 := by
    rintro rfl
    rw [zero_smul, sub_zero] at hc
    exact hx hc
  have hcJ : c • (1 : WeightedAlg dzData) ∈ J := by
    have h := J.sub_mem hxJ (hle hc)
    rwa [sub_sub_cancel] at h
  have h : c⁻¹ • c • (1 : WeightedAlg dzData) ∈ J := by
    rw [Algebra.smul_def]
    exact J.mul_mem_left _ hcJ
  rwa [smul_smul, inv_mul_cancel₀ hc0, one_smul] at h

/-- **Finite codimension.** The augmentation ideal has finite codimension over `ℂ`: every element
differs from a scalar multiple of the unit by an element of the augmentation ideal, so the
codimension is at most one. (It is exactly one because the ideal is proper; this theorem does not
state that.) -/
theorem hasFiniteCodim_augIdeal : HasFiniteCodim ℂ (WeightedAlg.augIdeal dzData) := by
  refine ⟨Submodule.span ℂ {(1 : WeightedAlg dzData)}, inferInstance, fun y => ?_⟩
  obtain ⟨c, hc⟩ := exists_sub_smul_one_mem_augIdeal dzData y
  exact ⟨c • 1, Submodule.smul_mem _ _ (Submodule.mem_span_singleton_self _), hc⟩

/-- **The augmentation ideal is not finitely quasinilpotent.** Some finite family of elements of
the augmentation ideal is not jointly quasinilpotent; otherwise the algebra would be
finite-dimensional by `finiteDimensional_of_fg_of_finitelyQuasinilpotent`. -/
theorem not_finitelyQuasinilpotent_augIdeal :
    ¬ FinitelyQuasinilpotent (WeightedAlg.augIdeal dzData) := by
  intro hq
  exact WeightedAlg.not_finite_weightedAlg dzData
    (finiteDimensional_of_fg_of_finitelyQuasinilpotent (WeightedAlg.augIdeal dzData)
      (WeightedAlg.augIdeal_fg dzData) hasFiniteCodim_augIdeal hq)

/-- **Sharpness of `dalesZelazko_of_finitelyQuasinilpotent`.** The counterexample algebra has all
maximal left ideals finitely generated, has a maximal left ideal of finite codimension that is not
finitely quasinilpotent, and is not finite-dimensional. So the hypothesis of finite
quasinilpotence in `DZTeardown.dalesZelazko_of_finitelyQuasinilpotent` cannot be removed. -/
theorem counterexample_satisfies_all_but_finite_quasinilpotence :
    (∀ M : Ideal (WeightedAlg dzData), M.IsMaximal → M.FG) ∧
    (∃ M : Ideal (WeightedAlg dzData), M.IsMaximal ∧ HasFiniteCodim ℂ M ∧
      ¬ FinitelyQuasinilpotent M) ∧
    ¬ Module.Finite ℂ (WeightedAlg dzData) := by
  refine ⟨fun M hM => ?_, ⟨WeightedAlg.augIdeal dzData, isMaximal_augIdeal,
    hasFiniteCodim_augIdeal, not_finitelyQuasinilpotent_augIdeal⟩,
    WeightedAlg.not_finite_weightedAlg dzData⟩
  rw [eq_augIdeal_of_isMaximal M hM]
  exact WeightedAlg.augIdeal_fg dzData

/-- **Spectral radius zero.** Every element `a` of the augmentation ideal has spectral radius
zero: for `k ≠ 0` the element `k - a = k (1 - k⁻¹ a)` is invertible, because `-k⁻¹ a` lies in the
augmentation ideal and so has a power of norm less than one. -/
theorem spectralRadius_eq_zero_of_mem_augIdeal (a : WeightedAlg dzData)
    (ha : a ∈ WeightedAlg.augIdeal dzData) : spectralRadius ℂ a = 0 := by
  refine le_antisymm (iSup₂_le fun k hk => ?_) zero_le
  by_cases hk0 : k = 0
  · simp [hk0]
  · exfalso
    apply spectrum.mem_iff.1 hk
    have hsmul : k⁻¹ • a ∈ WeightedAlg.augIdeal dzData := by
      rw [Algebra.smul_def]
      exact Ideal.mul_mem_left _ _ ha
    obtain ⟨n, hn, hlt⟩ := dzData_exists_pow_norm_lt_one _ (neg_mem hsmul)
    have hu : IsUnit (1 + -(k⁻¹ • a)) := WeightedAlg.isUnit_one_add_of_pow_norm_lt_one _ hn hlt
    have heq : algebraMap ℂ (WeightedAlg dzData) k * (1 + -(k⁻¹ • a)) =
        algebraMap ℂ (WeightedAlg dzData) k - a := by
      rw [mul_add, mul_one, mul_neg, ← Algebra.smul_def, smul_smul, mul_inv_cancel₀ hk0, one_smul,
        ← sub_eq_add_neg]
    rw [← heq]
    exact ((isUnit_iff_ne_zero.2 hk0).map (algebraMap ℂ (WeightedAlg dzData))).mul hu

/-- **The Jacobson radical.** The intersection of all maximal left ideals of the counterexample
algebra is the augmentation ideal, since that is its only maximal left ideal. -/
theorem jacobson_bot_eq_augIdeal :
    (⊥ : Ideal (WeightedAlg dzData)).jacobson = WeightedAlg.augIdeal dzData := by
  have hset : {J : Ideal (WeightedAlg dzData) | ⊥ ≤ J ∧ J.IsMaximal} =
      {WeightedAlg.augIdeal dzData} := by
    ext J
    simp only [Set.mem_ofPred_eq, bot_le, true_and, Set.mem_singleton_iff]
    refine ⟨eq_augIdeal_of_isMaximal J, ?_⟩
    rintro rfl
    exact isMaximal_augIdeal
  rw [Ideal.jacobson, hset, sInf_singleton]

/-- **The Jacobson radical, ring version.** Mathlib's `Ring.jacobson` of the counterexample algebra
is the augmentation ideal. -/
theorem ring_jacobson_eq_augIdeal :
    Ring.jacobson (WeightedAlg dzData) = WeightedAlg.augIdeal dzData := by
  rw [← Ideal.jacobson_bot, jacobson_bot_eq_augIdeal]

/-! ### Two generators -/

section TwoGenerators

open scoped InnerProductSpace

/-- Two elements of a weighted algebra with the same coefficients are equal. (A public copy of
the private upstream lemma `WeightedAlg.ext_coeff`.) -/
theorem coeff_ext {D : GradedHilbertData} {a b : WeightedAlg D}
    (h : ∀ n : ℕ, a.coeff n = b.coeff n) : a = b := by
  cases a; cases b; simp only [WeightedAlg.mk.injEq]; exact funext h

/-- The coefficients of a finite sum are the sums of the coefficients. -/
theorem finset_sum_coeff {D : GradedHilbertData} {ι : Type*} (T : Finset ι)
    (f : ι → WeightedAlg D) (s : ℕ) : (∑ i ∈ T, f i).coeff s = ∑ i ∈ T, (f i).coeff s := by
  classical
  induction T using Finset.induction_on with
  | empty => simp
  | @insert i T hi ih =>
    rw [Finset.sum_insert hi, Finset.sum_insert hi, WeightedAlg.add_coeff, ih]

/-- A vector `x` of `tprodSpan (D.H l) (D.H 1)` is recovered from its right contractions against
an orthonormal basis `e` of `D.H 1`: `x` is the sum over `i` of the tensor product of the
contraction of `x` against `e i` with `e i`. (A public copy, for an arbitrary finite index type,
of the private upstream lemma `WeightedAlg.reconstruct_tprodSpan_right`.) -/
theorem sum_tprod_contractRight_eq (D : GradedHilbertData) {ι : Type*} [Fintype ι]
    (e : OrthonormalBasis ι ℂ (D.H 1)) {l : ℕ} {x : Vec (l + 1)}
    (hx : x ∈ tprodSpan (D.H l) (D.H 1)) :
    (∑ i, tprod (WeightedAlg.contractRight ((e i : D.H 1) : Vec 1) x) ((e i : D.H 1) : Vec 1)) =
      x := by
  induction hx using Submodule.span_induction with
  | mem y hy =>
    rcases hy with ⟨u, _, w₀, hw₀, rfl⟩
    simp only [WeightedAlg.contractRight_tprod, tprod_smul_left]
    have hlin : (∑ i, ⟪((e i : D.H 1) : Vec 1), w₀⟫_ℂ • tprod u ((e i : D.H 1) : Vec 1)) =
        tprod u (∑ i, ⟪((e i : D.H 1) : Vec 1), w₀⟫_ℂ • ((e i : D.H 1) : Vec 1)) := by
      have hsum_smul : ∀ (S : Finset ι) (f : ι → ℂ),
          (∑ i ∈ S, f i • tprod u ((e i : D.H 1) : Vec 1)) =
            tprod u (∑ i ∈ S, f i • ((e i : D.H 1) : Vec 1)) := by
        intro S f
        classical
        induction S using Finset.induction_on with
        | empty => simp
        | @insert a S ha ih =>
          rw [Finset.sum_insert ha, Finset.sum_insert ha, ih, tprod_add_right, tprod_smul_right]
      exact hsum_smul Finset.univ _
    rw [hlin]
    congr 1
    let w₀' : D.H 1 := ⟨w₀, hw₀⟩
    have hrepr : (∑ i, ⟪e i, w₀'⟫_ℂ • e i) = w₀' := e.sum_repr' w₀'
    have hval := congrArg Subtype.val hrepr
    rw [Submodule.coe_sum] at hval
    exact hval
  | zero =>
    have hz : ∀ v : Vec 1, WeightedAlg.contractRight v (0 : Vec (l + 1)) = 0 := fun v => by
      ext w; simp [WeightedAlg.contractRight]
    simp [hz]
  | add x₁ x₂ _ _ hx₁ hx₂ =>
    simp only [WeightedAlg.contractRight_add, tprod_add_left, Finset.sum_add_distrib, hx₁, hx₂]
  | smul c x _ hx =>
    simp only [WeightedAlg.contractRight_smul, tprod_smul_left, ← Finset.smul_sum, hx]

/-- **Left decomposition of the augmentation ideal.** For every orthonormal basis `e` of `D.H 1`,
every element `a` of the augmentation ideal of `WeightedAlg D` is a left combination
`a = ∑ i, b i * single D 1 (e i)` of the degree-one elements `single D 1 (e i)`. -/
theorem exists_eq_sum_mul_single (D : GradedHilbertData) {ι : Type*} [Fintype ι]
    (e : OrthonormalBasis ι ℂ (D.H 1)) {a : WeightedAlg D} (ha : a ∈ WeightedAlg.augIdeal D) :
    ∃ b : ι → WeightedAlg D, a = ∑ i, b i * WeightedAlg.single D 1 (e i) := by
  classical
  rw [WeightedAlg.mem_augIdeal_iff] at ha
  have he_norm : ∀ i, ‖((e i : D.H 1) : Vec 1)‖ = 1 := fun i => e.orthonormal.1 i
  let bcoeff : ι → ∀ l : ℕ, D.H l := fun i l =>
    ⟨WeightedAlg.contractRight ((e i : D.H 1) : Vec 1) (a.coeff (l + 1) : Vec (l + 1)),
      WeightedAlg.contractRight_mem_of_mem_tprodSpan _ (D.H_mul l 1 (a.coeff (l + 1)).2)⟩
  have hb_summable : ∀ i,
      Summable (fun l : ℕ => Real.exp (D.g l) * ‖(bcoeff i l : Vec l)‖) := by
    intro i
    have hasucc : Summable (fun l : ℕ =>
        Real.exp (D.g (l + 1)) * ‖(a.coeff (l + 1) : Vec (l + 1))‖) :=
      a.summable_norm.comp_injective Nat.succ_injective
    refine Summable.of_nonneg_of_le (fun _ => by positivity) (fun l => ?_) hasucc
    have hnorm : ‖(bcoeff i l : Vec l)‖ ≤ ‖(a.coeff (l + 1) : Vec (l + 1))‖ := by
      calc
        ‖(bcoeff i l : Vec l)‖ ≤ ‖((e i : D.H 1) : Vec 1)‖ * ‖(a.coeff (l + 1) : Vec (l + 1))‖ :=
          WeightedAlg.norm_contractRight_le _ _
        _ = ‖(a.coeff (l + 1) : Vec (l + 1))‖ := by rw [he_norm i, one_mul]
    have hexp : Real.exp (D.g l) ≤ Real.exp (D.g (l + 1)) :=
      Real.exp_le_exp.mpr (D.g_mono (Nat.le_succ l))
    exact mul_le_mul hexp hnorm (norm_nonneg _) (Real.exp_pos _).le
  let b : ι → WeightedAlg D := fun i => ⟨bcoeff i, hb_summable i⟩
  have hdecomp : a = ∑ i, b i * WeightedAlg.single D 1 (e i) := by
    refine coeff_ext fun s => ?_
    rw [finset_sum_coeff]
    rcases s with _ | l
    · simp only [WeightedAlg.mul_single_one_coeff_zero, Finset.sum_const_zero, ha]
    · simp only [WeightedAlg.mul_single_one_coeff]
      have hrec := sum_tprod_contractRight_eq D e (D.H_mul l 1 (a.coeff (l + 1)).2)
      have hproj := congrArg (D.H (l + 1)).orthogonalProjectionOnto hrec
      rw [(D.H (l + 1)).orthogonalProjectionOnto_mem_subspace_eq_self (a.coeff (l + 1)),
        map_sum] at hproj
      exact hproj.symm
  exact ⟨b, hdecomp⟩

/-- **Two generators.** The augmentation ideal of the counterexample algebra is generated, as a
left ideal, by two elements. Since `dzData.H 1` is a subspace of the two-dimensional space
`Vec 1`, an orthonormal basis of it has at most two vectors `e i`; the elements
`single dzData 1 (e i)`, padded with zeros to a family of exactly two, generate the augmentation
ideal by `exists_eq_sum_mul_single`. -/
theorem exists_two_generators :
    ∃ g : Fin 2 → WeightedAlg dzData, Ideal.span (Set.range g) = WeightedAlg.augIdeal dzData := by
  classical
  have hd : Module.finrank ℂ (dzData.H 1) ≤ 2 := by
    have h := (Submodule.finrank_le (dzData.H 1)).trans_eq (finrank_vec 1)
    simpa using h
  let g : Fin 2 → WeightedAlg dzData := fun j =>
    if h : (j : ℕ) < Module.finrank ℂ (dzData.H 1) then
      WeightedAlg.single dzData 1 (stdOrthonormalBasis ℂ (dzData.H 1) ⟨j, h⟩)
    else 0
  have hg_mem : ∀ j, g j ∈ WeightedAlg.augIdeal dzData := by
    intro j
    rw [WeightedAlg.mem_augIdeal_iff]
    by_cases h : (j : ℕ) < Module.finrank ℂ (dzData.H 1)
    · have hgj : g j = WeightedAlg.single dzData 1 (stdOrthonormalBasis ℂ (dzData.H 1) ⟨j, h⟩) :=
        dif_pos h
      rw [hgj]
      exact WeightedAlg.single_coeff_ne dzData Nat.zero_ne_one _
    · have hgj : g j = 0 := dif_neg h
      rw [hgj]
      rfl
  have hg_single : ∀ i : Fin (Module.finrank ℂ (dzData.H 1)),
      g ⟨i, i.2.trans_le hd⟩ = WeightedAlg.single dzData 1 (stdOrthonormalBasis ℂ (dzData.H 1) i) :=
    fun i => dif_pos i.2
  refine ⟨g, le_antisymm (Ideal.span_le.2 ?_) fun a ha => ?_⟩
  · rintro _ ⟨j, rfl⟩
    exact hg_mem j
  · obtain ⟨b, hb⟩ := exists_eq_sum_mul_single dzData (stdOrthonormalBasis ℂ (dzData.H 1)) ha
    rw [hb]
    exact Ideal.sum_mem _ fun i _ => Ideal.mul_mem_left _ _
      (Ideal.subset_span ⟨⟨i, i.2.trans_le hd⟩, hg_single i⟩)

end TwoGenerators

end DZTeardown.Counterexample
