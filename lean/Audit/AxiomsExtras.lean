/-
Axiom and statement report for the corollaries and the counterexample extras (no mathematics here).
Run with `lake env lean Audit/AxiomsExtras.lean` after
`lake build DZTeardown.Corollaries DZTeardown.CounterexampleExtras`.
-/
import DZTeardown.Corollaries
import DZTeardown.CounterexampleExtras

open DZTeardown

-- Corollaries: definitions
#check @HasFiniteCodim
#check @JointlyQuasinilpotent
#check @FinitelyQuasinilpotent

-- Corollaries: theorems
#check @hasFiniteCodim_iff_finiteDimensional_quotient
#check @finiteDimensional_of_jointlyQuasinilpotent
#check @finiteDimensional_of_fg_of_finitelyQuasinilpotent
#check @dalesZelazko_of_finitelyQuasinilpotent
#check @finiteDimensional_of_span_singleton_of_spectralRadius_eq_zero
#check @exists_exponents_of_mem_wordProducts
#check @jointlyQuasinilpotent_of_commute
#check @finiteDimensional_of_commute

-- Counterexample extras
#check @Counterexample.augIdeal_ne_top
#check @Counterexample.eq_augIdeal_of_isMaximal
#check @Counterexample.isMaximal_augIdeal
#check @Counterexample.hasFiniteCodim_augIdeal
#check @Counterexample.not_finitelyQuasinilpotent_augIdeal
#check @Counterexample.counterexample_satisfies_all_but_finite_quasinilpotence
#check @Counterexample.spectralRadius_eq_zero_of_mem_augIdeal
#check @Counterexample.jacobson_bot_eq_augIdeal
#check @Counterexample.ring_jacobson_eq_augIdeal
#check @Counterexample.coeff_ext
#check @Counterexample.finset_sum_coeff
#check @Counterexample.sum_tprod_contractRight_eq
#check @Counterexample.exists_eq_sum_mul_single
#check @Counterexample.exists_two_generators

#print axioms HasFiniteCodim
#print axioms JointlyQuasinilpotent
#print axioms FinitelyQuasinilpotent
#print axioms hasFiniteCodim_iff_finiteDimensional_quotient
#print axioms finiteDimensional_of_jointlyQuasinilpotent
#print axioms finiteDimensional_of_fg_of_finitelyQuasinilpotent
#print axioms dalesZelazko_of_finitelyQuasinilpotent
#print axioms finiteDimensional_of_span_singleton_of_spectralRadius_eq_zero
#print axioms exists_exponents_of_mem_wordProducts
#print axioms jointlyQuasinilpotent_of_commute
#print axioms finiteDimensional_of_commute
#print axioms Counterexample.augIdeal_ne_top
#print axioms Counterexample.eq_augIdeal_of_isMaximal
#print axioms Counterexample.isMaximal_augIdeal
#print axioms Counterexample.hasFiniteCodim_augIdeal
#print axioms Counterexample.not_finitelyQuasinilpotent_augIdeal
#print axioms Counterexample.counterexample_satisfies_all_but_finite_quasinilpotence
#print axioms Counterexample.spectralRadius_eq_zero_of_mem_augIdeal
#print axioms Counterexample.jacobson_bot_eq_augIdeal
#print axioms Counterexample.ring_jacobson_eq_augIdeal
#print axioms Counterexample.coeff_ext
#print axioms Counterexample.finset_sum_coeff
#print axioms Counterexample.sum_tprod_contractRight_eq
#print axioms Counterexample.exists_eq_sum_mul_single
#print axioms Counterexample.exists_two_generators
