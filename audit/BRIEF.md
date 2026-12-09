# Audit brief: the claimed disproof of the Dales–Żelazko conjecture

You are one of several independent auditors. Work alone, trust nothing you have not checked yourself,
and report only what you can support with an exact location (page, line number, URL).

## The claim under audit

A preprint dated 8 December 2026, "A Counterexample to the Dales–Żelazko Conjecture" (8 pages), and a
Lean 4 file submitted as GitHub pull request lefttosolve2/open-math-agents#227766, claim:

- **Dales–Żelazko conjecture (2012).** If `A` is a unital complex Banach algebra in which every maximal
  left ideal is algebraically finitely generated, then `A` is finite-dimensional.
- **Claimed Theorem 1.1.** There is an infinite-dimensional unital complex Banach algebra `A_g` whose
  Jacobson radical `J_g` has codimension 1 and satisfies `J_g = A_g x1 + A_g x2 = x1 A_g + x2 A_g`.
- **Claimed Corollary 1.2.** In the radical Banach algebra `J_g`, the joint spectral radius of `{x1, x2}`
  is positive, which the paper says refutes a "1998 Shulman–Turovskii finite quasinilpotence conjecture".
- **Claimed verification.** The paper says the whole proof of Theorem 1.1 is checked in Lean 4 with no
  `sorry` and only the axioms `propext`, `Classical.choice`, `Quot.sound`.

## Files (all read-only)

| What | Path |
| --- | --- |
| Paper, page images (exact formulas) | `I:\Dales-Zelazko-Teardown\upstream\paper\pages\page-01.png` … `page-08.png` |
| Paper, extracted text (symbols partly lost; use for search only) | `I:\Dales-Zelazko-Teardown\upstream\paper\dales-zelazko-disproof.layout.txt` |
| Lean proof file, 8,185 lines, sha256 `9a4834d8…` | `I:\Dales-Zelazko-Teardown\upstream\pr\dales-zelazko-conjecture.proof.lean` |
| Official Lean statement it targets | `I:\Dales-Zelazko-Teardown\upstream\pr\dales-zelazko-conjecture.statement.lean` |
| Pull request body and comments | `I:\Dales-Zelazko-Teardown\upstream\pr\pr227766_body_comments.md` |
| Platform verification rules and checker script | `I:\Dales-Zelazko-Teardown\upstream\pr\VERIFY.md`, `tools_check.sh` |
| Submission receipt records | `I:\Dales-Zelazko-Teardown\upstream\pr\receipt-65731.json`, `submission-04f1cdb91aa7dff0e284cf96.json` |

Pinned toolchain of the platform checker: Lean `v4.33.1`, Mathlib commit
`0df444a360eaa60ab8c11dca51a86af692955474`.

## Structure of the paper's argument (for orientation only; every step is to be attacked)

1. §2: a tower of subspaces `E_j = Λ^{k_j}(E_{j-1}^{⊗ r_j})` of tensor powers of `C^2`; "window fibers"
   `H_n` = stabilised spans of length-`n` slices; Lemmas 2.2–2.4.
2. §3: weight exponent `g` with slope `1/j` on `[T_{j-1}, T_j)`; algebra `A_g` = weighted `ℓ¹` sum of the
   `H_l` with norm `Σ e^{g(l)} ‖a_l‖₂`; Proposition 3.2 (two generators); Lemma 3.3 (reduction to radicality).
3. §4: a finite "transfer" realisation of sums over short factorisations (Lemma 4.2), vanishing by
   alternation over more than `D_j²` packets (Lemma 4.3), a counting inequality (Proposition 4.4), and
   vanishing of "violating buckets" via a Kronecker variable (Theorem 4.5).
4. §5: Lemma 5.1 (harmonic sum), Lemma 5.2 (concavity loss), then the proof that every element of `J_g`
   is quasinilpotent.
5. §6: Table 1 maps paper results to Lean declarations and line numbers.

## How to report

Classify each finding as exactly one of:
`bug` (logic defect), `error` (wrong artifact: number, claim, citation, config), `issue` (works but
unclear, inconsistent or fragile), `problem` (external obstacle), `concern` (risk, no harm yet),
`dilemma` (trade-off), `conflict` (two sources contradict), `gap` (something required is missing),
`hole` (a path nothing checks), `blindspot` (something nobody examined).

Severity: `fatal` (breaks Theorem 1.1 or the Lean result), `major` (a stated claim is false or unproved
as written, but the main theorem may survive), `minor`, `cosmetic`.

Rules: do not edit or create files outside your own work folder; do not touch any other folder on `I:`;
do not run upstream shell scripts; when quoting a copyrighted source keep each quote under 15 words.
Say plainly when you checked something and found it correct; a clean result is a result.

**Hard resource rule.** Never run `lean`, `lake`, `leanchecker`, `elan`, or any build or compile
command, and never start a process that loads Mathlib. An earlier run of this audit was killed because
several auditors started Lean at the same time and the machine ran out of memory. The kernel replay is
done once, centrally, by the coordinator; its log appears at
`I:\Dales-Zelazko-Teardown\evidence\replay.log` when finished. Your job is reading and reasoning.
Small Python scripts are fine (`python -I`, under about 1 GB of memory and 2 minutes each).

**Write as you go.** Create `notes.md` in your work folder first and append each confirmed finding
or checked claim as soon as you have it, so that nothing is lost if you are interrupted. Your work
folder may already hold scripts, crops and outputs from the interrupted run: reuse what is useful
after checking it. Prefer depth on the points that matter over covering everything thinly, and
return your structured answer as soon as your assignment is covered.
