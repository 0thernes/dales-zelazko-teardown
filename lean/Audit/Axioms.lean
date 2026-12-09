/-
Axiom and statement report for our own theorems (no mathematics here).
Run with `lake env lean Audit/Axioms.lean` after `bash scripts/dev.sh build` (one Lake target at a
time; AGENTS.md, Known traps). Every declaration whose axioms are printed below also has its
statement printed, and the definitions they use are printed in full, so that
scripts/check_statements.sh pins all of them against tests/golden/statements.txt.
-/
import DZTeardown

open DZTeardown

-- Show the types of all binders, also those of `fun` and `∃` (for example the index type `Fin 2` of
-- `exists_two_generators`), so that the golden check (scripts/check_statements.sh) pins them too.
set_option pp.funBinderTypes true
set_option pp.piBinderTypes true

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
#check @finrank_iSup_le_sum
#check @wordProducts_finite
#check @wordProducts_const
#check @exists_tail_decomposition
#check @Counterexample.exists_eq_smul_hOne
#check @Counterexample.exists_sub_smul_one_mem_augIdeal
#check @wordProducts_zero
#check @mem_wordProducts_succ
#print wordProducts
#print HasLeftDecomposition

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
