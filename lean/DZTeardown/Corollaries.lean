/-
Copyright (c) 2026 Alexander Stephen Donahue.
Released under the MIT License or the Apache License 2.0, at your option, as described in the files
LICENSE-MIT and LICENSE.
-/
import DZTeardown.Dichotomy
import Mathlib.Analysis.Normed.Algebra.GelfandFormula
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.Projection
import Mathlib.RingTheory.Ideal.Operations

/-!
# Corollaries of the finiteness dichotomy

This file restates the dichotomy theorem of `DZTeardown.Dichotomy` with three named notions.

* `DZTeardown.HasFiniteCodim 𝕜 J`: the left ideal `J` has finite codimension over `𝕜`, that is,
  some finite-dimensional subspace represents every class modulo `J`. This is equivalent to
  `A ⧸ J` being finite-dimensional (`hasFiniteCodim_iff_finiteDimensional_quotient`).
* `DZTeardown.JointlyQuasinilpotent x`: for every `ε > 0` there is `k ≥ 1` such that every
  product of `k` members of the finite family `x` has norm `< ε ^ k` (joint spectral radius zero).
* `DZTeardown.FinitelyQuasinilpotent J`: every finite family of elements of `J` is jointly
  quasinilpotent.

Main results:

* `finiteDimensional_of_jointlyQuasinilpotent`: if a jointly quasinilpotent finite family
  generates a left ideal of finite codimension in a Banach algebra, the algebra is
  finite-dimensional.
* `finiteDimensional_of_fg_of_finitelyQuasinilpotent`: the same for a finitely generated,
  finitely quasinilpotent left ideal of finite codimension.
* `dalesZelazko_of_finitelyQuasinilpotent`: the conclusion of the Dales–Żelazko conjecture holds
  for every complex Banach algebra whose maximal left ideals are finitely generated and one of
  which has finite codimension and is finitely quasinilpotent.
* `finiteDimensional_of_span_singleton_of_spectralRadius_eq_zero`: the principal case with the
  hypothesis "spectral radius zero" (through Gelfand's formula).
* `jointlyQuasinilpotent_of_commute`, `finiteDimensional_of_commute`: finitely many pairwise
  commuting quasinilpotent elements are jointly quasinilpotent.

No `sorry`, no additional axioms.
-/

open scoped BigOperators

namespace DZTeardown

universe u v

/-! ### Definitions -/

section Definitions

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜]
variable {A : Type v} [NormedRing A] [NormedAlgebra 𝕜 A]
variable {ι : Type u}

variable (𝕜) in
/-- A left ideal `J` of `A` has *finite codimension* over `𝕜` if there is a finite-dimensional
subspace `S` of `A` such that every element of `A` differs from some element of `S` by an element
of `J`. -/
def HasFiniteCodim (J : Ideal A) : Prop :=
  ∃ S : Submodule 𝕜 A, FiniteDimensional 𝕜 S ∧ ∀ y : A, ∃ s ∈ S, y - s ∈ J

/-- A family `x` of elements of `A` is *jointly quasinilpotent* if for every `ε > 0` there is a
length `k ≥ 1` such that every product of `k` members of the family has norm less than `ε ^ k`.
For a finite family this says that its joint spectral radius is zero. -/
def JointlyQuasinilpotent (x : ι → A) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ k : ℕ, 1 ≤ k ∧ ∀ p ∈ wordProducts x k, ‖p‖ < ε ^ k

/-- A left ideal `J` is *finitely quasinilpotent* if every finite family of elements of `J` is
jointly quasinilpotent. -/
def FinitelyQuasinilpotent (J : Ideal A) : Prop :=
  ∀ (m : ℕ) (x : Fin m → A), (∀ i, x i ∈ J) → JointlyQuasinilpotent x

end Definitions

/-! ### Finite-dimensionality from joint quasinilpotence -/

section Banach

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜] [CompleteSpace 𝕜]
variable {A : Type v} [NormedRing A] [NormedAlgebra 𝕜 A]
variable {ι : Type u} [Fintype ι]

omit [CompleteSpace 𝕜] in
/-- Sanity check of the definition: a left ideal `J` has finite codimension over `𝕜` exactly when
the quotient vector space `A ⧸ J` is finite-dimensional over `𝕜`. -/
theorem hasFiniteCodim_iff_finiteDimensional_quotient (J : Ideal A) :
    HasFiniteCodim 𝕜 J ↔ FiniteDimensional 𝕜 (A ⧸ J.restrictScalars 𝕜) := by
  constructor
  · rintro ⟨S, hS, hSJ⟩
    refine Module.Finite.of_surjective ((J.restrictScalars 𝕜).mkQ ∘ₗ S.subtype) fun z => ?_
    obtain ⟨y, rfl⟩ := Submodule.mkQ_surjective _ z
    obtain ⟨s, hs, hys⟩ := hSJ y
    refine ⟨⟨s, hs⟩, ?_⟩
    simp only [LinearMap.coe_comp, Function.comp_apply, Submodule.coe_subtype,
      Submodule.mkQ_apply]
    rw [Submodule.Quotient.eq, Submodule.restrictScalars_mem, ← neg_sub]
    exact J.neg_mem hys
  · intro hfin
    obtain ⟨q, hq⟩ := (J.restrictScalars 𝕜).exists_isCompl
    refine ⟨q, Module.Finite.equiv (Submodule.quotientEquivOfIsCompl _ q hq), fun y => ?_⟩
    have hy : y ∈ J.restrictScalars 𝕜 ⊔ q := by
      rw [hq.sup_eq_top]
      exact Submodule.mem_top
    obtain ⟨p, hp, s, hs, rfl⟩ := Submodule.mem_sup.1 hy
    refine ⟨s, hs, ?_⟩
    rw [add_sub_cancel_right]
    exact (Submodule.restrictScalars_mem _ _ _).1 hp

/-- **Joint quasinilpotence forces finite dimension.** In a Banach algebra `A`, if a finite
family `x` is jointly quasinilpotent and the left ideal it generates has finite codimension,
then `A` is finite-dimensional. -/
theorem finiteDimensional_of_jointlyQuasinilpotent [CompleteSpace A] (x : ι → A)
    (hcodim : HasFiniteCodim 𝕜 (Ideal.span (Set.range x))) (hx : JointlyQuasinilpotent x) :
    FiniteDimensional 𝕜 A := by
  by_contra hinf
  obtain ⟨S, hS, hSJ⟩ := hcodim
  have hsurj : ∀ y : A, ∃ s ∈ S, ∃ a : ι → A, y = s + ∑ i, a i * x i := by
    intro y
    obtain ⟨s, hs, hys⟩ := hSJ y
    obtain ⟨a, ha⟩ := Ideal.mem_span_range_iff_exists_fun.1 hys
    exact ⟨s, hs, a, by rw [ha]; abel⟩
  obtain ⟨c, hc, hck⟩ := exists_pos_forall_exists_wordProduct_le_norm S x hsurj hinf
  obtain ⟨k, -, hk⟩ := hx c hc
  obtain ⟨p, hp, hpk⟩ := hck k
  exact absurd (hk p hp) (not_lt.2 hpk)

/-- **Finitely quasinilpotent ideals.** In a Banach algebra `A`, a finitely generated left ideal
of finite codimension which is finitely quasinilpotent can only exist if `A` is
finite-dimensional. -/
theorem finiteDimensional_of_fg_of_finitelyQuasinilpotent [CompleteSpace A] (J : Ideal A)
    (hfg : J.FG) (hcodim : HasFiniteCodim 𝕜 J) (hq : FinitelyQuasinilpotent J) :
    FiniteDimensional 𝕜 A := by
  obtain ⟨m, x, hx⟩ := Submodule.fg_iff_exists_fin_generating_family.1 hfg
  have hspan : Ideal.span (Set.range x) = J := hx
  refine finiteDimensional_of_jointlyQuasinilpotent x (by rw [hspan]; exact hcodim)
    (hq m x fun i => ?_)
  rw [← hspan]
  exact Ideal.subset_span (Set.mem_range_self i)

end Banach

section Complex

/-- **The Dales–Żelazko conclusion under finite quasinilpotence.** Let `A` be a complex Banach
algebra in which every maximal left ideal is finitely generated. If some maximal left ideal has
finite codimension and is finitely quasinilpotent, then `A` is finite-dimensional. -/
theorem dalesZelazko_of_finitelyQuasinilpotent
    (A : Type) [NormedRing A] [NormedAlgebra ℂ A] [CompleteSpace A]
    (hDZ : ∀ M : Ideal A, M.IsMaximal → M.FG)
    (hq : ∃ M : Ideal A, M.IsMaximal ∧ HasFiniteCodim ℂ M ∧ FinitelyQuasinilpotent M) :
    Module.Finite ℂ A := by
  obtain ⟨M, hM, hcodim, hqM⟩ := hq
  exact finiteDimensional_of_fg_of_finitelyQuasinilpotent M (hDZ M hM) hcodim hqM

/-- **Principal case with spectral radius zero.** In a complex Banach algebra `A`, if `x` has
spectral radius zero and the left ideal `A x` has finite codimension, then `A` is
finite-dimensional. The proof turns spectral radius zero into quasinilpotence of the norms of the
powers by Gelfand's formula. -/
theorem finiteDimensional_of_span_singleton_of_spectralRadius_eq_zero {A : Type*} [NormedRing A]
    [NormedAlgebra ℂ A] [CompleteSpace A] (x : A) (hcodim : HasFiniteCodim ℂ (Ideal.span {x}))
    (hx : spectralRadius ℂ x = 0) : FiniteDimensional ℂ A := by
  obtain ⟨S, hS, hSJ⟩ := hcodim
  refine finiteDimensional_of_principal S x (fun y => ?_) (fun ε hε => ?_)
  · obtain ⟨s, hs, hys⟩ := hSJ y
    obtain ⟨a, ha⟩ := Ideal.mem_span_singleton'.1 hys
    exact ⟨s, hs, a, by rw [ha]; abel⟩
  · have h := spectrum.pow_norm_pow_one_div_tendsto_nhds_spectralRadius x
    rw [hx] at h
    obtain ⟨N, hN⟩ :=
      Filter.eventually_atTop.1 (h.eventually_lt_const (ENNReal.ofReal_pos.2 hε))
    have hn : N + 1 ≠ 0 := Nat.succ_ne_zero N
    have h1 : ‖x ^ (N + 1)‖ ^ (1 / ((N + 1 : ℕ) : ℝ)) < ε :=
      (ENNReal.ofReal_lt_ofReal_iff hε).1 (hN (N + 1) (Nat.le_succ N))
    refine ⟨N + 1, ?_⟩
    calc ‖x ^ (N + 1)‖ = (‖x ^ (N + 1)‖ ^ (1 / ((N + 1 : ℕ) : ℝ))) ^ (N + 1) := by
          rw [one_div, Real.rpow_inv_natCast_pow (norm_nonneg _) hn]
      _ < ε ^ (N + 1) := pow_lt_pow_left₀ h1 (by positivity) hn

end Complex

/-! ### Commuting generators -/

section Commuting

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜] [CompleteSpace 𝕜]
variable {A : Type v} [NormedRing A] [NormedAlgebra 𝕜 A]
variable {ι : Type u} [Fintype ι]

/-- **Exponent bookkeeping for commuting words.** Suppose the members of a finite family `x`
commute pairwise and all have norm at most `K`. Then every product `p` of `k` members of the
family has an exponent vector `α` with `∑ i, α i = k` such that, for every index `i`,
`p = x i ^ α i * q` for some `q` of norm at most `‖1‖ * K ^ (k - α i)`. -/
theorem exists_exponents_of_mem_wordProducts (x : ι → A) (hcomm : ∀ i j, Commute (x i) (x j))
    {K : ℝ} (hK : ∀ i, ‖x i‖ ≤ K) (k : ℕ) (p : A) (hp : p ∈ wordProducts x k) :
    ∃ α : ι → ℕ, ∑ i, α i = k ∧
      ∀ i, ∃ q : A, p = x i ^ α i * q ∧ ‖q‖ ≤ ‖(1 : A)‖ * K ^ (k - α i) := by
  classical
  induction k generalizing p with
  | zero =>
    rw [wordProducts_zero, Set.mem_singleton_iff] at hp
    subst hp
    exact ⟨0, by simp, fun i => ⟨1, by simp, by simp⟩⟩
  | succ k ih =>
    obtain ⟨j, p₀, hp₀, rfl⟩ := mem_wordProducts_succ.1 hp
    obtain ⟨α, hα, hdec⟩ := ih p₀ hp₀
    have hK0 : 0 ≤ K := (norm_nonneg _).trans (hK j)
    refine ⟨fun i => α i + if i = j then 1 else 0, ?_, fun i => ?_⟩
    · rw [Finset.sum_add_distrib, hα]
      simp
    · obtain ⟨q, hq, hqn⟩ := hdec i
      beta_reduce
      by_cases hij : i = j
      · subst hij
        refine ⟨q, ?_, ?_⟩
        · rw [if_pos rfl, hq, pow_succ', mul_assoc]
        · rwa [if_pos rfl, Nat.add_sub_add_right]
      · have hαi : α i ≤ k :=
          le_of_le_of_eq (Finset.single_le_sum (fun l _ => Nat.zero_le (α l))
            (Finset.mem_univ i)) hα
        refine ⟨x j * q, ?_, ?_⟩
        · rw [if_neg hij, add_zero, hq, ← mul_assoc, ((hcomm j i).pow_right (α i)).eq,
            mul_assoc]
        · rw [if_neg hij, add_zero]
          calc ‖x j * q‖ ≤ ‖x j‖ * ‖q‖ := norm_mul_le _ _
            _ ≤ K * (‖(1 : A)‖ * K ^ (k - α i)) := mul_le_mul (hK j) hqn (norm_nonneg _) hK0
            _ = ‖(1 : A)‖ * K ^ (k + 1 - α i) := by
                rw [Nat.sub_add_comm hαi, pow_succ]
                ring

/-- **Commuting quasinilpotent generators are jointly quasinilpotent.** Let `x` be a finite
family of pairwise commuting elements such that, for each `i` and each `ε > 0`, eventually
`‖x i ^ n‖ ≤ ε ^ n`. Then the family is jointly quasinilpotent. -/
theorem jointlyQuasinilpotent_of_commute (x : ι → A) (hcomm : ∀ i j, Commute (x i) (x j))
    (hx : ∀ i, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n : ℕ, N ≤ n → ‖x i ^ n‖ ≤ ε ^ n) :
    JointlyQuasinilpotent x := by
  intro ε hε
  rcases isEmpty_or_nonempty ι with hι | hι
  · -- With no generators there are no products of positive length.
    refine ⟨1, le_rfl, fun p hp => ?_⟩
    obtain ⟨i, -, -, -⟩ := mem_wordProducts_succ.1 hp
    exact isEmptyElim i
  have hm : 0 < Fintype.card ι := Fintype.card_pos
  -- A common bound `K ≥ 1` for the norms of the generators.
  obtain ⟨K, hK1, hK⟩ : ∃ K : ℝ, 1 ≤ K ∧ ∀ i, ‖x i‖ ≤ K :=
    ⟨1 + ∑ i, ‖x i‖, le_add_of_nonneg_right (Finset.sum_nonneg fun i _ => norm_nonneg _),
      fun i => (Finset.single_le_sum (fun j _ => norm_nonneg (x j)) (Finset.mem_univ i)).trans
        (le_add_of_nonneg_left zero_le_one)⟩
  have hK0 : 0 < K := zero_lt_one.trans_le hK1
  -- The decay rate `δ` demanded of the single powers.
  obtain ⟨δ, hδ0, hδ1, hδε⟩ :
      ∃ δ : ℝ, 0 < δ ∧ δ ≤ 1 ∧ δ ≤ (ε / (2 * K)) ^ Fintype.card ι :=
    ⟨min 1 ((ε / (2 * K)) ^ Fintype.card ι), lt_min one_pos (by positivity), min_le_left _ _,
      min_le_right _ _⟩
  choose N hN using fun i => hx i δ hδ0
  obtain ⟨n₀, hn₀⟩ := pow_unbounded_of_one_lt ‖(1 : A)‖ (one_lt_two : (1 : ℝ) < 2)
  -- The block length `n`; the words considered have length `card ι * n`.
  obtain ⟨n, hn1, hnN, hnn₀⟩ : ∃ n : ℕ, 1 ≤ n ∧ (∀ i, N i ≤ n) ∧ n₀ ≤ n :=
    ⟨max (max (∑ i, N i) 1) n₀, (le_max_right _ _).trans (le_max_left _ _),
      fun i => ((Finset.single_le_sum (fun j _ => Nat.zero_le (N j)) (Finset.mem_univ i)).trans
        (le_max_left _ _)).trans (le_max_left _ _), le_max_right _ _⟩
  have hnk : n ≤ Fintype.card ι * n := le_mul_of_one_le_left (Nat.zero_le n) hm
  refine ⟨Fintype.card ι * n, hn1.trans hnk, fun p hp => ?_⟩
  obtain ⟨α, hα, hdec⟩ := exists_exponents_of_mem_wordProducts x hcomm hK _ p hp
  -- Pigeonhole: some exponent is at least `n`.
  obtain ⟨i, hi⟩ : ∃ i, n ≤ α i := by
    by_contra hcon
    simp only [not_exists, not_le] at hcon
    have hlt : ∑ i, α i < ∑ _i : ι, n :=
      Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty fun i _ => hcon i
    rw [hα, Finset.sum_const, Finset.card_univ, smul_eq_mul] at hlt
    exact lt_irrefl _ hlt
  obtain ⟨q, hpq, hq⟩ := hdec i
  have hxi : ‖x i ^ α i‖ ≤ δ ^ α i := hN i (α i) ((hnN i).trans hi)
  have hδk : δ ^ α i ≤ (ε / (2 * K)) ^ (Fintype.card ι * n) :=
    calc δ ^ α i ≤ δ ^ n := pow_le_pow_of_le_one hδ0.le hδ1 hi
      _ ≤ ((ε / (2 * K)) ^ Fintype.card ι) ^ n := pow_le_pow_left₀ hδ0.le hδε n
      _ = (ε / (2 * K)) ^ (Fintype.card ι * n) := (pow_mul _ _ _).symm
  have hKk : K ^ (Fintype.card ι * n - α i) ≤ K ^ (Fintype.card ι * n) :=
    pow_le_pow_right₀ hK1 (Nat.sub_le _ _)
  have h2 : ‖(1 : A)‖ < 2 ^ (Fintype.card ι * n) :=
    hn₀.trans_le (pow_le_pow_right₀ one_le_two (hnn₀.trans hnk))
  have hεK : ε / (2 * K) * K = ε / 2 := by
    rw [div_mul_eq_mul_div, mul_div_mul_right _ _ hK0.ne']
  calc ‖p‖ = ‖x i ^ α i * q‖ := by rw [← hpq]
    _ ≤ ‖x i ^ α i‖ * ‖q‖ := norm_mul_le _ _
    _ ≤ (ε / (2 * K)) ^ (Fintype.card ι * n) * (‖(1 : A)‖ * K ^ (Fintype.card ι * n)) :=
        mul_le_mul (hxi.trans hδk) (hq.trans (mul_le_mul_of_nonneg_left hKk (norm_nonneg _)))
          (norm_nonneg _) (by positivity)
    _ = ‖(1 : A)‖ * (ε / 2) ^ (Fintype.card ι * n) := by
        rw [← hεK, mul_pow]
        ring
    _ < ε ^ (Fintype.card ι * n) := by
        rw [div_pow, ← mul_div_assoc, div_lt_iff₀ (by positivity), mul_comm (ε ^ _)]
        exact mul_lt_mul_of_pos_right h2 (pow_pos hε _)

/-- **Commuting generators.** In a Banach algebra `A`, if finitely many pairwise commuting
elements, each quasinilpotent in the sense that for every `ε > 0` eventually
`‖x i ^ n‖ ≤ ε ^ n`, generate a left ideal of finite codimension, then `A` is
finite-dimensional. -/
theorem finiteDimensional_of_commute [CompleteSpace A] (x : ι → A)
    (hcomm : ∀ i j, Commute (x i) (x j))
    (hx : ∀ i, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n : ℕ, N ≤ n → ‖x i ^ n‖ ≤ ε ^ n)
    (hcodim : HasFiniteCodim 𝕜 (Ideal.span (Set.range x))) : FiniteDimensional 𝕜 A :=
  finiteDimensional_of_jointlyQuasinilpotent x hcodim (jointlyQuasinilpotent_of_commute x hcomm hx)

end Commuting

end DZTeardown
