/-
Axiom and statement report for our own theorems (no mathematics here).
Run with `lake env lean Audit/Axioms.lean` after `lake build DZTeardown`.
-/
import DZTeardown

open DZTeardown

#check @eq_top_of_forall_exists_norm_sub_le
#check @finiteDimensional_of_wordProducts_small
#check @exists_hasLeftDecomposition
#check @exists_pos_forall_finiteDimensional
#check @forall_exists_wordProduct_inv_pow_le_norm
#check @exists_pos_forall_exists_wordProduct_le_norm
#check @finiteDimensional_of_principal
#check @Counterexample.exists_pow_norm_lt_pow
#check @Counterexample.exists_pos_forall_exists_wordProduct_le_norm
#check @Counterexample.augIdeal_not_finitely_quasinilpotent

#print axioms eq_top_of_forall_exists_norm_sub_le
#print axioms finrank_iSup_le_sum
#print axioms wordProducts_finite
#print axioms wordProducts_const
#print axioms exists_tail_decomposition
#print axioms finiteDimensional_of_wordProducts_small
#print axioms exists_hasLeftDecomposition
#print axioms exists_pos_forall_finiteDimensional
#print axioms forall_exists_wordProduct_inv_pow_le_norm
#print axioms exists_pos_forall_exists_wordProduct_le_norm
#print axioms finiteDimensional_of_principal
#print axioms Counterexample.exists_eq_smul_hOne
#print axioms Counterexample.exists_sub_smul_one_mem_augIdeal
#print axioms Counterexample.exists_pow_norm_lt_pow
#print axioms Counterexample.exists_pos_forall_exists_wordProduct_le_norm
#print axioms Counterexample.augIdeal_not_finitely_quasinilpotent
