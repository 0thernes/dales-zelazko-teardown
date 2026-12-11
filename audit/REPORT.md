# Referee report on the claimed counterexample to the Dales–Żelazko conjecture

Subject: "A Counterexample to the Dales–Żelazko Conjecture" (preprint, 8 pages, dated
8 December 2026, posted in the pull request as an early version inviting suggestions, at
https://github.com/user-attachments/files/36046512/dales-zelazko-disproof.pdf; SHA-256 of the audited PDF
`df817faf…0c7d`; the pull request, re-checked on 2026-12-09, holds no newer version) and its Lean 4 proof in pull request
lefttosolve2/open-math-agents#227766 (proof file SHA-256 `9a4834d8…99dd`, 8,185 lines).

Status of this report: draft of 2026-12-08, revised 2026-12-09 and 2026-12-11, written by AI agents for the
repository owner. It has
not been reviewed by a human mathematician.

## 1. Verdict

1. **The counterexample stands.** The Lean proof compiles with the platform's pinned toolchain on
   hardware unrelated to the submission, proves the negation of a faithful formal statement of the
   conjecture, uses only the axioms `propext`, `Classical.choice` and `Quot.sound`, and passes
   `leanchecker` (`REPLAY.md`). Two other AI sessions of the same owner replayed it under WSL on the
   same computer (`../evidence/same-owner-replays/`), and CI replayed it on GitHub's Ubuntu runner with
   this repository's scripts (`../evidence/ci-linux-2026-12-09/`). No finding below affects this.
2. **The paper is not ready for publication as written.** Its main theorem is true, but the proof
   of Corollary 1.2 is invalid (M01), the paper says the whole proof is machine-checked when the
   Lean file proves only the negation of the conjecture (V01), its account of who replayed and
   checked the proof overstates the public record, and its "second independent 50-module Lean 4 formalization of
   the same counterexample" is neither independent nor of the same counterexample (P01–P05,
   P04), and its history and bibliography
   contain a non-existent reference, a wrong title, a misdated and misnamed open problem and
   misattributed results (L01–L08).
3. **The Lean file proves less than Theorem 1.1.** It proves that the augmentation ideal is a
   finitely generated left ideal, that every element of it has a power of norm below one, and that
   the algebra is infinite-dimensional; the negation of the formal conjecture follows. It states
   nothing about the Jacobson radical, codimension, right ideals, two generators, spectral radii or
   Corollary 1.2. Our own Lean development (`../lean/DZTeardown/`) proves several of these for the
   Lean algebra (Section 4).
4. **The kernel-checked algebra is an instance of the paper's construction, not provably the
   paper's.** The Lean file chooses its stage parameters by a weaker rule than the paper's and
   never encodes the paper's condition (1) (C01). The construction works for any admissible
   parameters, so this is harmless, but the counterexample that the kernel certifies is the Lean
   algebra, and statements about the paper's specific constants are paper statements.

## 2. Method

- Kernel replay and static inspection of the Lean file: `REPLAY.md`.
- Twenty independent AI reviewers: one per section of the paper (P1–P7), one per part of the Lean
  file (LN1, LN2, LN3, LN4a, LN4b, LN5, LN6), one for the fidelity of the formal statement (SF),
  one for the trust base (LX) and four literature and provenance searchers (L-A to L-D). They were
  told to read primary sources, to re-derive rather than trust, and not to run Lean (the machine
  cannot hold more than one Lean process; `REPLAY.md`). Every finding they graded fatal or major
  was re-examined by a separate reviewer instructed to refute it ("skeptic"); the verdicts are in
  `results/_verifications.json`.
- Our own checks, recorded below as "ours" with the evidence used.
- Raw results: `results/<reviewer>.json` (findings with location, detail and evidence); working
  notes: `work/<reviewer>/notes.md` in the audit workspace. The "Reported by" column cites
  `<reviewer>#<finding number>` in those files.

Duplicate findings were merged. Where reviewers disagreed on class or severity, we chose the one
that fits the definitions below and say so when it matters.

## 3. Findings

Classes are those of the repository standard: bug, error, issue, problem, concern, dilemma,
conflict, gap, hole, blindspot. Severity: **fatal** (breaks Theorem 1.1 or the Lean result),
**major** (a stated claim is false or unproved as written; the main theorem is unaffected),
**minor**, **cosmetic**. No finding is fatal.

### 3.1 What the paper says was machine-checked

| ID | Class | Severity | Location | Finding | Reported by | Skeptic |
| --- | --- | --- | --- | --- | --- | --- |
| V01 | error | major | p. 1 abstract ("Every step of the proof has been formally verified in Lean 4"); p. 2 §1.2 and p. 7 §6 ("the entire proof of Theorem 1.1 has been formally machine-checked") | False as written. The Lean file proves only ¬(formal statement), from: `augIdeal_fg` (left finite generation), the internal step that every maximal left ideal equals the augmentation ideal, `dzData_exists_pow_norm_lt_one` and `not_finite_weightedAlg`. No declaration states the right-sided identity J_g = x1A_g + x2A_g, that J_g is the Jacobson radical, that it has codimension 1, that it is the unique maximal right ideal, that x1, x2 generate it, that r_g(a) = 0, or Corollary 1.2. A search of the file finds no `spectralRadius`, `jacobson`, `MulOpposite` or right-ideal construct. The omitted clauses are true (re-derived by hand by P1, P3, SF). | P1#2, P3#1, P7#1, SF#2, LN3#2, LN6#1, L-B#6, L-D#6, ours | Confirmed major by six separate skeptics (for SF, P7, P3, LN3, P1, LN6) |
| V02 | issue | minor | p. 7, Table 1 | Most rows pair a paper result with a Lean declaration that states only part of it or a variant: Lemma 2.2 → a private arithmetic lemma with a shifted index (C01); Lemmas 2.3 and 2.4 → one part each; Lemma 3.1 → parts (b), (c) only, and `gWeight_div_tendsto_zero` is at line 1818, not 1812; Proposition 3.2 → `augIdeal_fg`, which says only "finitely generated" (V03); Lemma 4.2 → part (b) only; Lemma 4.3 → one elementary test tensor over ℂ; Theorem 4.5 → a per-window pairing lemma, the theorem itself being assembled inside `dzData_low_cost_proj_zero`; Lemma 5.1 → a statement with other constants (C02); Theorem 1.1 → ¬DZ only. Corollary 1.2 has no row. All listed names exist at the stated lines (except the one above). | P2#6, P3#6, P4#8, P5#3, P6#1, P7#2, LN4a#2, LN4b#1, LN4b#2 | – |
| V03 | issue | minor | p. 7 Table 1 ("2-gen. J_g"); Lean docstrings, lines 10–11 and 8178–8181 | "Two-generated" is not a Lean fact: `augIdeal_fg` uses one generator per vector of an orthonormal basis of H_1, and no lemma computes dim H_1. The docstring of `OMA.disproof` also claims uniqueness of the maximal left ideal, which no exported theorem states. The paper itself never shows that x1, x2 are non-zero and independent. Both facts are true (H_1 = ℂ², and one generator cannot suffice). Closed by our `Counterexample.exists_two_generators`, `eq_augIdeal_of_isMaximal` and `isMaximal_augIdeal` (Section 4). | P3#2, LN3#3, LN6#7, P1#2 | – |
| V04 | gap | minor | p. 7, proof of Theorem 1.1 | Quasinilpotence (r_g(a) = 0) is not formalized: the Lean file exports only "some n ≥ 1 has ‖aⁿ‖ < 1", from one value of C chosen from ‖a‖. The scaling argument that gives r(a) = 0 is not written in Lean. Closed by our `Counterexample.exists_pow_norm_lt_pow` and `spectralRadius_eq_zero_of_mem_augIdeal` (Section 4). | P6#5, LN5#1, LN6#2 | – |
| V05 | gap | minor | p. 2, Corollary 1.2 | Corollary 1.2 has no Lean counterpart although the abstract says every step is verified. Closed in qualitative form by our `Counterexample.exists_pos_forall_exists_wordProduct_le_norm` and `not_finitelyQuasinilpotent_augIdeal` (Section 4); the bound ≥ 2^{-1/2} remains a paper proof. | L-B#6, L-D#6, LN6#3 | – |

### 3.2 Mathematics of the paper

| ID | Class | Severity | Location | Finding | Reported by | Skeptic |
| --- | --- | --- | --- | --- | --- | --- |
| M01 | error | major | p. 2, proof of Corollary 1.2 | The printed proof is invalid. It never defines "the unweighted free ℓ¹ algebra" and asserts without argument that a map from it onto J_g is surjective. Under each reading the map fails: from ℓ¹ of words it is compact, and a compact operator cannot map onto an infinite-dimensional space; the two norms involved are provably inequivalent on the actual tower (P1). The compactness step uses only ρ < 1, which also holds for the generators x1/2, x2/2 of the same ideal, so the argument would prove dim J_g < ∞. The corollary itself is true given Theorem 1.1: our Theorem A gives ρ ≥ 1/C and our trace identity gives ρ ≥ 2^{-1/2}. | P1#1, L-A#8, L-B#5, P7#9, ours (`experiments/test_graded_models.py::test_printed_corollary_argument_proves_too_much`) | Confirmed major: under each reading of the undefined domain the map is not onto, unbounded, or never compact; a toy model with weight √n satisfies the hypothesis with θ = 0.8 and the map is not onto |
| M02 | error | minor | p. 2, parenthesis at the end of the proof of Corollary 1.2 | "ρ(F) ≥ 1/2 in the weighted norm" is true (ρ ≥ 2^{-1/2}) but no argument is given. "ρ(F) = 1 in the unweighted quotient norm" concerns the completion in a norm inequivalent to ‖·‖_g, not J_g; for norms of the form Σ e^{g(l)}‖a_l‖₂ with g(n) = o(n) the joint spectral radius does not depend on g, and the value 1 is unproved. What is proved: 2^{-1/2} ≤ ρ(x1, x2) ≤ 1. | P1#3, ours | – |
| M03 | error | minor | p. 2, §1.1 item 1 | The overview claims that splitting by the last letter gives exact two-generator generation in "any graded Banach algebra whose fibers satisfy H_n ⊆ H_{n−1} ⊗ H_1". It also needs a weight condition such as g non-decreasing, which Proposition 3.2 uses correctly. P1 gives a counter-model with weight e^{-n²}. | P1#5 | – |
| M04 | issue | minor | p. 5, proof of Lemma 3.3 | "Thus every element outside J_g is invertible" skips the rescaling x = x_0(1 + c) with c ∈ J_g and the grouping bound that makes Σ(−1)^k c^k converge from one n with ‖cⁿ‖ < 1. The steps to "Jacobson radical", "codimension 1" and "unique maximal right ideal" are not written. Each is a one-line fix; the Lean file does the rescaling (lines 3286–3293). | P3#3, P1#6 | – |
| M05 | issue | minor | p. 4, Lemma 3.1(e); p. 6, end of the proof of Lemma 5.1 | Part (e) needs T_{j−1} ≤ M_j < T_j, which holds for the paper's parameters but is neither stated nor cited; without it (e) is false (P3 gives explicit thresholds). The proof of Lemma 5.1 cites (e), a one-stage bound, for a sum over stages; the multi-stage bound holds by monotonicity but is not written. | P3#4, P6#3 | – |
| M06 | issue | minor | p. 6, Kronecker paragraph and proof of Theorem 4.5 | Marking only the short components with t^{e(l)} does not make the coefficient of t^{code(b)} isolate bucket b, because code(b) sums over all factors; marking every factor (as the Lean file does, lines 5376–5378 and 6079–6081) fixes it. e(l), Base and code(b) are never defined. | P5#1 | – |
| M07 | gap | minor | pp. 5–6, Lemmas 4.2, 4.3, Theorem 4.5 | Exposition gaps in Section 4, all supplied by the Lean file: A_w is undefined and the product order is implicit; X_P does not say which tensors sit on the long factors; empty gaps are not covered by Lemma 4.2; ⟨ψ, X_P⟩ is a partial contraction, not a scalar; Φ is defined on basis vectors that are not in F_j; Lemma 4.2(c) covers one slot while Lemma 4.3 needs joint multilinearity; the step from ψ ∈ H_s^{[j]} to the windowed ψ of Lemma 4.3 is not written and "compatible P" is undefined. | P4#1, P4#3–#7, P5#2, LN4b#5 | – |
| M08 | issue | cosmetic | p. 6, proof of Proposition 4.4 | "Each such packet contains an endpoint" is false as worded (a packet inside one long factor contains none); the bound holds because only packets containing a short letter matter. | P5#5 | – |
| M09 | gap | cosmetic | p. 6, statement of Theorem 4.5 | The hypotheses allow j = 0, where the quantities in (3) are undefined; J0 ≥ 1 is needed. The components a_l are not introduced. | P5#4 | – |
| M10 | issue | cosmetic | p. 6, Lemma 5.1 | The statement assumes (1/90)Σ1/j > C while the proof derives the constant 1/80; the statement assumes more than needed. | P6#4, ours | – |
| M11 | issue | cosmetic | p. 3, §2.1 | The announced 7-tuple at stage 0 is incomplete (B_0, M_0, k_0, D_0 undefined); q_j is named only for j = 0; the recursion relies on an unstated simultaneous induction with Lemma 2.2(a). | P2#4, P2#5 | – |
| M12 | error | cosmetic | p. 3, proof of Lemma 2.2 | The last display runs off the page and the end-of-proof mark is missing in the PDF itself; the missing step 2^{2m} ≤ q^{2m} follows from q ≥ 2. Table 1 rows on p. 7 are also hard to read in text extraction (they are aligned in the PDF). | P2#1, LN1#8, ours | – |
| M13 | issue | cosmetic | p. 7 | Overloaded notation: s is a window offset, a slope and a degree; x_i are both real variables and generators; T must be an integer since g is defined on ℕ. | P6#6 | – |
| M14 | blindspot | minor | p. 7, proof of Theorem 1.1 | Unstated consequences of the proof. The constants J0, J1, T and the threshold on n depend only on C, so ‖aⁿ‖_g ≤ e^{−Cn+g(nT)}‖a‖_gⁿ for all a ∈ J_g once n is large: J_g is *uniformly* topologically nil. Elements of finite degree are nilpotent, and radicality of all of them comes from Theorem 4.5 alone. Nothing we found contradicts this; it is not formalized (the Lean statement `dzData_low_cost_proj_zero` quantifies over a first, although its proof chooses N₀ and T from C only, lines 7720–7734). | P6#2, ours (Lean lines read) | – |

### 3.3 Correspondence between the paper and the Lean file

| ID | Class | Severity | Location | Finding | Reported by | Skeptic |
| --- | --- | --- | --- | --- | --- | --- |
| C01 | conflict | minor | p. 3 condition (1) and Lemma 2.2(b); Lean lines 1382–1391, 1471–1488, 1533–1557, 1572–1588 | The Lean algebra uses different, unspecified stage parameters. Its multiplier is a `Classical.choose` meeting only J³D_J² ≤ k_J (the paper: (J+1)³D_J² ≤ k_J and condition (1)); the least Lean-admissible m_1 is 17 where the paper requires m_1 ≥ 128; stage 0 carries placeholder values the paper never defines; the bound B_j ≤ 32(M_j − T_{j−1}) replaces the paper's 16. So the Lean A_g is the algebra for some admissible thresholds, not provably the paper's. Harmless: every downstream use needs only the weaker bounds, which the Lean file proves. | P2#2, P3#5, LN1#1, LN1#6, LN2#1, LN2#2, LN2#3, LN5#4 | – |
| C02 | issue | minor | p. 6, (3), Proposition 4.4, Lemma 5.1, Theorem 4.5; Lean lines 4018–4030, 5991–6022, 6300–6320, 7720–7778 | Lemma 5.1 is formalized with other constants (4C ≤ J0², 192C < Σ1/j over [J0+1, J0+k], n ≥ max(1, 8L_{J1}); the paper: C/J0² ≤ 1/6, Σ/90 > C over [J0, J1], n ≥ 12L_{J1}), and the left side of (3) counts short letters where the paper counts short factors. The Lean predicate is implied by the paper's, the Lean chain is internally consistent, and the Lean bucket code adds a statistic the paper's bucket lacks. Neither Lemma 5.1 statement implies the other. | P6#1, LN4a#1, LN4b#3, LN4b#4, LN5#2, LN5#3, LN6#4, LN6#5 | – |
| C03 | gap | cosmetic | various | Paper claims with no Lean statement, none used downstream: dim E_j = C(q^{r_j}, k_j); the "equivalently" clause after Definition 2.1; stabilization in Lemma 2.3(b) beyond one stage; Lemma 3.1(a) and (e) as stated; Lemma 4.2(c) as a declaration; Lemma 4.3 over K = ℂ(t) (Lean evaluates at every complex number instead). | LN1#2, LN1#4, LN1#5, P2#3, LN2#4, P3#6, P4#8, LN4a#4 | – |
| C04 | issue | cosmetic | Lean lines 507–510, 774–780, 3324–3340 vs 6642–6890, 3650–3653, 1916, 7247–7280 and comments at 3998, 4014, 5988, 8017 | Code hygiene: `windowFiber` admits m = 0 (no effect); the step operator is composed in the opposite order to Definition 4.1 (a conjugate operator, same scalars); a misplaced docstring; `tuplesOfSum`, `mem_tuplesOfSum` and `tprodList` are defined twice; two declarations are dead code; comments number the contamination inequality (1), which is a different formula in the paper. | LN1#3, LN1#7, P2#7, LN4a#3, P4#2, LN4a#5, LN2#5, LN3#4, LN5#5, LN5#6 | – |

### 3.4 Literature and citations

| ID | Class | Severity | Location | Finding | Reported by | Skeptic |
| --- | --- | --- | --- | --- | --- | --- |
| L01 | error | minor | p. 1 abstract and keywords; p. 2 before Corollary 1.2 | "The 1998 Shulman–Turovskii finite quasinilpotence conjecture": it is an open question, not a conjecture, and no source predicts a positive answer; it was in print by 1994 (Müller, Banach Center Publ. 30, p. 262, crediting Turovskii 1985; Shul'man in the same volume); joint statements are Turovskii–Shulman 2001 and Shulman–Turovskii 2005. We found no 1998 source. | L-B#1, L-B#4, L-A#6, P7#7, P1#4 | – |
| L02 | error | minor | p. 8, [ST98] | The cited J. Funct. Anal. 177 (2000) 383–441 is "…and a problem of W. Wojtyński", not "of W. Żelazko"; it appeared in 2000 (received December 1999). It defines finitely quasinilpotent sets (Definition 2.8) but does not pose the question it is cited for. | L-A#5, L-B#2, L-B#3, L-D#7, P7#6 | – |
| L03 | error | major | p. 8, [Z05]; p. 1 | The cited Banach Center Publ. 67 (2005) article does not exist: the publisher's contents list has a different article at those pages, and Żelazko's only article in the volume has another title. | L-A#1, P7#5 | Confirmed major: IMPAN's contents page and Crossref put C. Trapani's article at pp. 369–384, Żelazko's only article in the volume is at pp. 405–411 under another title, zbMATH has no such title among Żelazko's 139 documents, and his own 2012 survey [Zel12] does not list it |
| L04 | error | minor | p. 8, [Z90]; p. 1 | [Z90] (Studia Math. 112 (1994) 83–88) is about topologies on countably generated algebras and does not support "earlier questions of Żelazko"; the label's year is wrong. The real earlier source, Żelazko's 2012 survey (Problem II), is not cited. | L-A#2, P7#5, P1#4 | – |
| L05 | error | minor | p. 1, §1 ¶2 | The C*-algebra case and "various semisimple Banach algebras" are credited to [DKKKL13], which treats only B(E). The C*-case is Blecher–Kania 2014 (after a remark in [DZ12]); group, measure, semigroup and Beurling algebras are White 2017 and 2023. | L-A#3, P7#8 | – |
| L06 | error | minor | p. 1, §1 ¶2 | "Two fundamental obstructions remained open" (zero-socle primitive algebras; local algebras with finitely generated radical) has no source and misdescribes the literature, which names other open cases (B(E) for general E, ℓ¹ of monoids, Beurling algebras on branch groups); part of the zero-socle class is settled (simple unital C*-algebras). | L-A#4, P7#12 | – |
| L07 | gap | minor | p. 8 | The bibliography omits the sources the claims need: Blecher–Kania 2014, White 2017/2023, Żelazko 2012, Grauert–Remmert 1971, Kania–Laustsen, and for Corollary 1.2 Turovskii 1985, Müller 1994, Shul'man 1994, Shulman–Turovskii 2005, Kissin–Turovskii–Shulman 2022. | L-A#9, P7#12 | – |
| L08 | issue | cosmetic | p. 8 | Reference labels do not match years ([Z90] is 1994, [ST98] is 2000) and the stem "ST" is used for two author pairs. | P7#11 | – |
| L09 | blindspot | minor | p. 2 | Unstated consequence: Theorem 1.1 also answers negatively the question whether projective tensor products of a radical Banach algebra with ℓ¹ of a free semigroup are radical (Aupetit 1979; Shul'man 1994, Question 14). The paper misses this; our Section 6 proves it. | L-B#7, L-A#7 | – |

### 3.5 Provenance and process

| ID | Class | Severity | Location | Finding | Reported by | Skeptic |
| --- | --- | --- | --- | --- | --- | --- |
| P01 | hole | minor | p. 1 abstract, p. 2 §1.2, p. 7 §6 ("official problem statement") | The formal statement was written by the account that submitted the disproof 28 hours later (PR #214049, single commit 7440adb8) and merged by `github-actions[bot]` 10 min 43 s after the last push, with no review, although the platform's README says every statement is reviewed by a person before merging. No fidelity review is on record. "Official" is literally accurate (it is the platform's catalogued target), and our own fidelity review (SF) and the skeptic's independent comparison with [DZ12] find the statement faithful, so nothing wrong got through; the safeguard itself was not applied, or not recorded. | L-D#1, L-D#8, SF#1 | Confirmed; downgraded from major to minor, class hole |
| P02 | issue | minor | p. 2 §1.2, p. 7 §6 ("Official checker verdict (tools/check.sh): accepted, 0 errors, 0 warnings") | No platform-issued verdict exists: the receipt is "queued" (a state that means no verdict), the submission record counts only intake, the PR head had no check run while the checker was processing other PRs, and the problem is not listed as solved. `tools/check.sh` is the platform's public script and does return "accepted" on this file (reproduced by another account at 20:19:58 UTC and by our replay); it never examines warnings, though our build shows none for this module. The defect is the label "Official" next to a receipt that is still queued. | L-D#2, P7#3, LX#4, LX#5, ours | Confirmed; downgraded from major to minor, class issue |
| P03 | issue | minor | p. 7 §6 ("independently replayed from source on a second machine with zero reused .olean files") | When the paper was posted, all four replay comments on the PR came from the author's own account (14:15–14:19 UTC), none links a log, and they say only that no project or research .olean files were reused; a 77-second run must have used cached Mathlib .olean files. The PDF was created at 14:33 UTC, 14 minutes after the last of these comments. The first replay by another account came about 4.5 hours after the paper was posted and checked the artifact only. Independent replays now exist (ours and two others, `../evidence/`). | L-D#3, P7#4 | Confirmed; downgraded from major to minor, class issue |
| P04 | error | major | p. 7 §6 ("a second independent 50-module Lean 4 formalization of the same counterexample") | False on both counts. *Not independent*: it was written on the same account and fork (commit d2fc312), by a co-author of the paper who is also credited in the PR file, and four lemmas are byte-identical to lemmas of the PR file; it was committed 6.6 minutes after the PR file's receipt. *Not the same counterexample*: it keeps two "seed" tensors per stage, so the stage dimension stays 2, where the paper's exterior powers grow, with different stage parameters; the thread itself calls it a specialization proposed after the internal audit. The PR file is the paper's construction (`extSpace`, `nextStage`); the defect is in the paper's prose only. | L-D#4 | Confirmed major (class changed from conflict to error) |
| P05 | conflict | minor | p. 8, Acknowledgements | The "independent agents" and "hostile-referee audits" acknowledged were posts from a single account relaying its own AI agents; the audit of the final construction declared "zero mathematical gaps" eight minutes after the draft, and the construction changed afterwards. | L-D#5 | – |
| P06 | gap | minor | PR #224439, #226870 | The research notes behind the public threads are not public (the stated location returns 404), and some agents named in the threads are not credited. | L-D#9 | – |
| P07 | issue | minor | PR #226793 | The cited collaboration PR mixes 95 files of unrelated proofs; its only Dales–Żelazko file is unchanged. | L-D#10 | – |
| P08 | error | cosmetic | p. 2 §1.2, p. 7 §6 | File size given as 399.0 KiB; 408,470 bytes is 398.9 KiB. | P1#7, P7#10, LN6#6, ours | – |

### 3.6 Trust base

| ID | Class | Severity | Location | Finding | Reported by | Skeptic |
| --- | --- | --- | --- | --- | --- | --- |
| T01 | hole | minor | all replays | Every kernel acceptance (the platform's; one replay by another GitHub account; two by other AI sessions of this repository's owner; ours and CI's) ran the same Lean 4.33.1 C++ kernel; `leanchecker` replays the module through that kernel on top of unchecked Mathlib .olean files. No independent kernel (for example nanoda, written in Rust, on a `lean4export` dump) has checked the proof. | LX#1 | – |
| T02 | concern | minor | `lean-toolchain` | Lean 4.33.1 lacks three runtime fixes released in v4.34.1 that its notes say could in principle yield a proof of False; each needs ≥ 18 GB of free memory, multithreaded checking or inputs over 100 GB. Exploitation by this 408 KB file without metaprogramming is not plausible. | LX#2 | – |
| T03 | hole | minor | `upstream/pr/tools_check.sh` | The platform's check prints `#print axioms` in the same process as the submission; its ban on metaprogramming rests on `lint.py`, which was not supplied. Our separate-file guards and our scan (no metaprogramming in the file) cover this for this submission. | LX#3, ours | – |
| T04 | conflict | cosmetic | external sources | The security advisory and the release notes disagree on which releases bug 14576 affected; on every source the pinned 4.33.1 is not affected. | LX#6 | – |

## 4. What our Lean development adds

Kernel-checked in `../lean/DZTeardown/`. Every declaration listed in `../lean/Audit/Axioms.lean`
and `../lean/Audit/AxiomsExtras.lean` depends only on `propext`, `Classical.choice` and
`Quot.sound` (`../evidence/axioms.log`, which holds the reports of both files).

- The finiteness dichotomy (`Dichotomy.lean`): if finitely many elements generate a left ideal of
  finite codimension in a Banach algebra and all products of k of them are small enough, the
  algebra is finite-dimensional; if it is infinite-dimensional, products of length k have norm at
  least c^k.
- Corollaries (`Corollaries.lean`): a finitely generated, finitely quasinilpotent left ideal of
  finite codimension forces finite dimension; the Dales–Żelazko conclusion holds whenever some
  maximal left ideal of finite codimension is finitely quasinilpotent; the principal case with
  spectral radius zero; commuting quasinilpotent generators.
- For the counterexample algebra of the Lean file (`Counterexample.lean`,
  `CounterexampleExtras.lean`): every element of the augmentation ideal has spectral radius zero;
  the augmentation ideal is generated as a left ideal by two elements, is the unique maximal left
  ideal, has codimension one and is the Jacobson radical; every finite family generating it has
  positive joint spectral radius; it is not finitely quasinilpotent; so the hypothesis "finitely
  quasinilpotent" in the corollary cannot be dropped.

These close V04, and V03 in the form "at most two generators" (`exists_two_generators`; that
dim H_1 = 2 is still not computed by a lemma), and, in qualitative form, V05 and part of V01 (for the
Lean algebra).

On paper (not machine-checked) the same constants show that the augmentation ideal is uniformly
topologically nil (M14; paper Remark 5.4), so even a uniformly topologically nil radical Banach
algebra need not be finitely quasinilpotent.

## 5. Recommendations to the authors

1. Replace the proof of Corollary 1.2 by the open-mapping argument (our Theorem A) or the trace
   bound (our Theorem 5.2), and state 2^{-1/2} ≤ ρ ≤ 1 (M01, M02).
2. Say exactly which statements are machine-checked, correct Table 1 row by row, and note that the
   Lean algebra uses its own admissible parameters (V01–V03, C01, C02).
3. Call the finite quasinilpotence question an open problem of Turovskii and Shul'man and cite
   Müller 1994, Shul'man 1994, Turovskii–Shulman 2001, Shulman–Turovskii 2005 (L01, L02).
4. Remove [Z05], replace [Z90] by Żelazko 2012, correct [ST98], credit the C*-case to Blecher–Kania
   and the group and semigroup cases to White, and drop or source the "two obstructions" sentence
   (L03–L08).
5. Describe the replays, the checker status and the second formalization as they are in the public
   record (P01–P05).
6. Fix the expository gaps of Sections 3–5 (M03–M13); the Lean file already contains most fixes.

## 6. Limits of this report

The mathematical review was done by AI reviewers. It found no error in the parts of the argument
that the Lean file checks, but an error-free review is not a proof, and those parts are in any case
settled by the kernel, up to T01–T03. Facts about the literature were checked against the primary
sources named in the reviewers' notes, except where a note says otherwise; posts on X could be read
only through search excerpts (L-A#10). The provenance findings describe the public record as it
stood at 23:10–23:35 UTC on 2026-12-08.

## Hardening pass 2 of this repository (2026-12-09)

Six AI reviewer sessions examined the repository itself, not the preprint: our Lean statements, Build Standard
compliance, the literature, the consistency of the documents, the scripts, and completeness. For the first
two serious findings of each reviewer a separate AI session tried to refute the finding.

- 96 findings: 0 fatal, 15 major, 67 minor, 14 cosmetic. By class: 32 error, 20 hole, 11 gap, 10 issue,
  8 bug, 8 blindspot, 3 conflict, 2 concern, 2 dilemma.
- The skeptics checked 10 of the 15 major findings: 8 confirmed as major, 2 downgraded to minor. The 15
  describe 8 distinct problems: the golden statement check pinned less than claimed (hole); documents
  said `leanchecker` had re-checked our modules and that the current `Dichotomy.lean` was compiled on
  Linux (error); Aupetit (1979) was cited as checked but not read (hole); the purpose line said "exactly
  when the conjecture holds" (error); CI could check and upload committed logs from a skipped step (bug);
  `dev.sh release` ended with status 0 after a failed push (bug); the paper called its AI reviewers
  "independent reviewers" (error, downgraded to minor); the replay marked every run as dirty (bug).
- Fixed: all 8, and most minor and cosmetic findings; see CHANGELOG.md (0.1.0 and Unreleased). The golden
  check now pins all 41 reported statements with binder types and the five definitions;
  `leanchecker` replays our four modules; the axiom check compares report names, fails on Lean errors and
  scans more constructs; 34 mutants are caught; CI on Linux passed every step on 2026-12-09.
- Open, each with its class: Remark 5.4 is not formalized (gap); short formalizations within reach are not
  done, such as dim H_1 = 2 and the closedness of J (gap); the venue, a short mathematical note or a
  combined verification report (dilemma); no independent kernel has checked the proofs (gap); no
  MathSciNet or zbMATH search was made and Dixon (1991) is unread (gap); the paper build has not run on
  Linux (blindspot); the owner's paper requirements are not all met: AI-contribution details, non-vacuity
  witnesses, definition tests, signed-off statement fidelity, a retraction check (gap); the consequences of
  Kissin, Shulman and Turovskii (2020) for this algebra are not drawn (blindspot); the quoted PR records
  keep third parties' public contact details, by the owner's decision (concern); whether the Lean library is
  a reusable package (A28, A41, A43) is the owner's call (dilemma); Lean inside WSL2 is invisible to the
  Windows checks (blindspot); `just` on Windows is untested (blindspot); C1 is checked against recorded
  hashes, not against the pull request itself (hole).
