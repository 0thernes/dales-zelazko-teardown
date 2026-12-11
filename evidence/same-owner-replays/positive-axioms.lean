import DZTeardown.Dichotomy
import Lean.Util.CollectAxioms

open Lean DZTeardown

-- Double backticks resolve each name in the imported, freshly compiled module.
run_cmd do
  let targets := #[
    ``eq_top_of_forall_exists_norm_sub_le, ``finrank_iSup_le_sum,
    ``wordProducts, ``wordProducts_zero, ``mem_wordProducts_succ,
    ``wordProducts_finite, ``wordProducts_const, ``HasLeftDecomposition,
    ``exists_tail_decomposition, ``finiteDimensional_of_wordProducts_small,
    ``exists_hasLeftDecomposition, ``exists_pos_forall_finiteDimensional,
    ``exists_pos_forall_exists_wordProduct_le_norm, ``finiteDimensional_of_principal]
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for decl in targets do
    let axioms ← collectAxioms decl
    logInfo m!"{decl}: {axioms}"
    let extra := axioms.filter fun ax => !allowed.contains ax
    unless extra.isEmpty do
      throwError "{decl} depends on unapproved axioms {extra}"
  logInfo m!"Axiom check passed for {targets.size} declarations."
