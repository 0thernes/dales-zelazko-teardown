"""Numerical checks of the claims of Section 5 of the paper (claims ledger IDs of CLAIMS.md in
brackets; [model] marks checks of the test models themselves).

Run:  python -I experiments/test_graded_models.py        (exit code 0 = all tests passed)
Also collectable by pytest.  Deterministic: every random draw uses an explicit seed.

These tests run on finite models and prove nothing: the claims have paper proofs, and the
qualitative ones are kernel-checked in Lean.  They are of two kinds.

* Consistency checks (C8, C9, C10 and the exact test).  The inequalities they assert
  hold for every subspace of V_n, not only for graded Hilbert data: the diagonal of an
  orthogonal projector sums to its rank and lies in [0, 1], and sum_i ||a_i|| <= sqrt(2) ||y|| is
  the Cauchy-Schwarz inequality.  On correct code they cannot fail.  They check that the identities
  used in the paper's proofs are stated correctly and that the model code computes them;
  scripts/mutation-tests.sh shows that they fail when the code or a claimed constant is changed.
* Checks that depend on the axiom H_{m+n} in H_m (x) H_n: test_axiom_inclusion,
  test_projection_compatibility, and the check a_i in H_l in test_decomposition_constant_sqrt2.
  They would fail for a family that violates the axiom, and
  test_axiom_check_detects_a_broken_family shows on such a family that the checks are not vacuous.

Every model used has H_n != 0 for every n tested, as the paper's definition of a graded Hilbert
datum requires; a test fails, rather than skips, on a zero fiber.
"""

from __future__ import annotations

import math
import os
import sys
from fractions import Fraction

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import graded_models as gm  # noqa: E402

SEEDS = [11, 23, 37, 41, 59]
N_MAX = 9          # largest degree tested in floating point (dim V_9 = 512)
TOL = 1e-9


def random_constraint(seed: int, r: int = 2, dim_u: int = 3) -> np.ndarray:
    rng = np.random.default_rng(seed)
    U = rng.normal(size=(2**r, dim_u)) + 1j * rng.normal(size=(2**r, dim_u))
    return U


def fibers(U: np.ndarray, r: int, n_max: int):
    H = [gm.window_constraint_basis(U, r, n) for n in range(n_max + 1)]
    for n, B in enumerate(H):
        assert B.shape[1] >= 1, f"H_{n} = 0: the model is not a graded Hilbert datum"
    return H


def inclusion_error(big: np.ndarray, small: np.ndarray) -> float:
    """Distance (Frobenius norm) of the columns of `big` from the span of the orthonormal columns
    of `small`; zero exactly when span(big) lies in span(small)."""
    return float(np.linalg.norm(gm.projector(small) @ big - big))


def test_axiom_inclusion():
    """[model] H_{m+n} lies in H_m (x) H_n for the window-constraint models.

    Failure would mean the test models are not graded Hilbert data (a bug in this file), so every
    other test here would be void.
    """
    for seed in SEEDS:
        U = random_constraint(seed)
        H = fibers(U, 2, 7)
        for m in range(0, 4):
            for n in range(0, 4):
                err = inclusion_error(H[m + n], np.kron(H[m], H[n]))
                assert err < 1e-8, (seed, m, n, err)


def test_zero_fiber_is_rejected():
    """[C8, regression] A model with a zero fiber is rejected, not skipped.

    Until 2026-12-09 the C-JSR test also used window constraints with dim U = 2, whose fibers
    vanish for n >= 3, and skipped those fibers without saying so.  fibers() now refuses them.
    """
    try:
        fibers(random_constraint(SEEDS[0], dim_u=2), 2, 4)
    except AssertionError as e:
        assert "not a graded Hilbert datum" in str(e), e
        return
    raise AssertionError("fibers() accepted a model with a zero fiber")


def test_axiom_check_detects_a_broken_family():
    """[model, control] The checks that depend on the axiom are not vacuous.

    A family that violates the axiom: H_1 a random line in V_1 and H_2 a random 3-dimensional
    subspace of V_2.  Then H_2 lies neither in H_1 (x) H_1 (dimension 1) nor in H_1 (x) V_1
    (dimension 2).  The inclusion check of test_axiom_inclusion must report an error of at least
    sqrt(2): ||(1 - P) H_2||^2 = 3 - ||P H_2||^2 >= 3 - 1 for the rank-1 projector P onto
    H_1 (x) H_1.  The check a_i in H_1 of test_decomposition_constant_sqrt2 must fail as well:
    summed over an orthonormal basis y of H_2,
    sum_i ||a_i - P_1 a_i||^2 = ||(1 - Q) H_2||^2 >= 3 - 2, where Q projects onto H_1 (x) V_1.
    """
    rng = np.random.default_rng(13)
    h1 = rng.normal(size=(2, 1)) + 1j * rng.normal(size=(2, 1))
    H1 = h1 / np.linalg.norm(h1)
    H2, _ = np.linalg.qr(rng.normal(size=(4, 3)) + 1j * rng.normal(size=(4, 3)))
    err = inclusion_error(H2, np.kron(H1, H1))
    assert err >= math.sqrt(2) - 1e-9, err
    P1 = gm.projector(H1)
    miss = 0.0
    for j in range(H2.shape[1]):
        Y = H2[:, j].reshape(2, 2)  # last tensor factor is the column index, as in C-SQRT2
        miss += sum(float(np.linalg.norm(Y[:, i] - P1 @ Y[:, i])) ** 2 for i in range(2))
    assert miss >= 1 - 1e-9, miss
    print(f"  broken family: inclusion error {err:.4f} (at least sqrt 2 = {math.sqrt(2):.4f}); "
          f"sum of squared distances of the a_i from H_1: {miss:.4f} (at least 1)")


def test_projection_compatibility():
    """[model] P_{m+n}(P_m u (x) v) = P_{m+n}(u (x) v): the identity behind associativity.

    Failure would refute the paper's claim that the product of W(D) is well defined/associative.
    """
    rng = np.random.default_rng(5)
    for seed in SEEDS:
        H = fibers(random_constraint(seed), 2, 7)
        for m, n in [(1, 2), (2, 3), (3, 3), (2, 5)]:
            P = gm.projector(H[m + n])
            Pm = gm.projector(H[m])
            Pn = gm.projector(H[n])
            u = rng.normal(size=2**m) + 1j * rng.normal(size=2**m)
            v = rng.normal(size=2**n) + 1j * rng.normal(size=2**n)
            lhs = P @ np.kron(Pm @ u, v)
            mid = P @ np.kron(u, v)
            rhs = P @ np.kron(u, Pn @ v)
            assert np.linalg.norm(lhs - mid) < 1e-8 and np.linalg.norm(rhs - mid) < 1e-8


def test_trace_identity_and_jsr_lower_bound():
    """[C8] sum_w ||P_n e_w||^2 = dim H_n, hence max_w ||P_n e_w|| >= 2^{-n/2} if H_n != 0.

    Consistency check of the identity behind the second proof of Theorem 5.2
    (rho(x1, x2) >= 2^{-1/2}).  The identity holds for every nonzero subspace of V_n, so this test
    can only catch a defect in the code or in the stated bound (see the module docstring).
    The models have dim U = 3; with dim U = 2 the window constraint gives H_n = 0 for n >= 3, which
    is not a graded Hilbert datum, so such models are not used.  Their ratios stay at or above 1.41,
    so the test also uses a datum that attains the bound: r = 1 and U = span{h}, h = (1, 1)/sqrt 2,
    give H_n = C h^{(x) n} and ||P_n e_w|| = 2^{-n/2} for every word w (ratio exactly 1).  Without
    it, a bound overstated by a factor up to sqrt 2 would still pass.
    """
    worst = math.inf
    for seed in SEEDS:
        H = fibers(random_constraint(seed, dim_u=3), 2, N_MAX)
        for n in range(1, N_MAX + 1):
            d = H[n].shape[1]
            P = gm.projector(H[n])
            norms2 = np.real(np.diag(P))  # ||P e_w||^2 = <P e_w, e_w> = P_ww
            assert abs(norms2.sum() - d) < 1e-7, (seed, n, norms2.sum(), d)
            ratio = math.sqrt(norms2.max()) / 2 ** (-n / 2)
            worst = min(worst, ratio)
            assert ratio >= 1 - 1e-9, (seed, n, ratio)
    h = np.array([[1.0], [1.0]], dtype=complex) / math.sqrt(2)
    H = fibers(h, 1, N_MAX)
    for n in range(1, N_MAX + 1):
        assert H[n].shape[1] == 1, (n, H[n].shape)
        norms2 = np.real(np.diag(gm.projector(H[n])))
        ratio = math.sqrt(norms2.max()) / 2 ** (-n / 2)
        worst = min(worst, ratio)
        assert ratio >= 1 - 1e-9, ("h = (1, 1)/sqrt 2", n, ratio)
        assert abs(ratio - 1) < 1e-9, ("h = (1, 1)/sqrt 2: the bound should be attained", n, ratio)
    print(f"  smallest max_w ||P_n e_w|| / 2^(-n/2) observed: {worst:.4f}")


def test_decomposition_constant_sqrt2():
    """[C9] Proposition 5.1: y in H_{l+1} equals sum_i a_i (x) e_i with sum ||a_i|| <= sqrt(2) ||y||.

    The bound sqrt(2) is the Cauchy-Schwarz inequality and holds for every vector y, so that part
    is a consistency check.  The check a_i in H_l depends on the axiom (H_{l+1} lies in
    H_l (x) V_1); test_axiom_check_detects_a_broken_family shows that it fails without it.
    """
    rng = np.random.default_rng(7)
    worst = 0.0
    for seed in SEEDS:
        H = fibers(random_constraint(seed), 2, 8)
        for l in range(0, 8):
            B = H[l + 1]
            for _ in range(20):
                y = B @ (rng.normal(size=B.shape[1]) + 1j * rng.normal(size=B.shape[1]))
                Y = y.reshape(2**l, 2)  # last tensor factor is the column index
                a = [Y[:, i] for i in range(2)]
                recon = sum(np.kron(a[i], np.eye(2)[i]) for i in range(2))
                assert np.linalg.norm(recon - y) < 1e-9
                Pl = gm.projector(H[l])
                for ai in a:
                    assert np.linalg.norm(Pl @ ai - ai) < 1e-7, "a_i must lie in H_l"
                ratio = sum(np.linalg.norm(ai) for ai in a) / np.linalg.norm(y)
                worst = max(worst, ratio)
                assert ratio <= math.sqrt(2) + 1e-9, ratio
    print(f"  largest sum||a_i|| / ||y|| observed: {worst:.4f} (bound sqrt 2 = {math.sqrt(2):.4f})")


def test_printed_corollary_argument_proves_too_much():
    """[C10] Negative test: the hypothesis used by the printed proof of Corollary 1.2
    (word norms below theta^k with theta < 1) holds for the generators (x1/2, x2/2) of the same
    left ideal while every fiber is nonzero.  With weight g = 0 the word norms are
    ||(x/2)_w|| = 2^{-k} ||P_k e_w|| <= 2^{-k}.  So a valid version of that argument would prove a
    nonzero graded algebra finite-dimensional; the printed argument cannot be valid.
    The inequality holds for every model with nonzero fibers (the diagonal of a projector is at
    most 1), which is the point: the paper proof of this claim does not depend on the model, and
    the test only instantiates it.  It fails if a model has a zero fiber (the witness is void).
    """
    for seed in SEEDS:
        H = fibers(random_constraint(seed, dim_u=3), 2, N_MAX)
        for k in range(1, N_MAX + 1):
            P = gm.projector(H[k])
            mu_half = 2.0**-k * math.sqrt(np.real(np.diag(P)).max())
            assert mu_half <= 0.5**k + 1e-12
            assert mu_half >= 2.0**-k * 2 ** (-k / 2) - 1e-12  # and Theorem 5.2's bound, scaled


def test_exact_rational_trace_identity():
    """[C8, exact] The trace identity and the bound in exact rational arithmetic.

    A different arithmetic (fractions.Fraction, no floating point, no numpy) on a rational window
    constraint, as an independent consistency check of the floating-point code above.
    """
    # U-perp functional on V_2 (words 00,01,10,11): f = (1, -2, 3, 1); U = ker f has dimension 3.
    f = [Fraction(1), Fraction(-2), Fraction(3), Fraction(1)]
    for n in range(1, 7):
        basis = gm.rational_window_basis([f], 2, n)
        d = len(basis)
        assert d >= 1
        diag = gm.rational_projector_diagonal(basis)
        assert sum(diag) == d, (n, sum(diag), d)
        assert max(diag) >= Fraction(1, 2**n), (n, max(diag))


def test_redundant_window_generators():
    """The basis of a constraint can change without changing the admissible words."""
    e0 = np.array([[1.0], [0.0]], dtype=complex)
    repeated = np.hstack([e0, e0])
    for n in range(1, 5):
        B = gm.window_constraint_basis(repeated, 1, n)
        exact = gm.rational_window_basis([[Fraction(0), Fraction(1)]], 1, n)
        assert B.shape == (2**n, 1) and len(exact) == 1, (n, B.shape)
        np.testing.assert_allclose(gm.projector(B), np.diag([1] + [0] * (2**n - 1)), atol=1e-12)
    for count in (0, 2, 5):
        assert gm.window_constraint_basis(np.zeros((4, count)), 2, 2).shape == (4, 0)
    # Include a complex line, an unused zero column and a change of units.
    v = np.array([[1.0], [1.0j]])
    generators = np.hstack([v * 1e-100, v * 1e100, 0 * v])
    line = np.kron(v, v) / 2
    result = gm.projector(gm.window_constraint_basis(generators, 1, 2))
    np.testing.assert_allclose(result, line @ line.conj().T, atol=1e-12)
    independent = np.diag([np.nextafter(0.0, 1.0), 1e100])
    assert gm.window_constraint_basis(independent, 1, 2).shape == (4, 4)


def test_exact_integer_pivot():
    # 1/3 cannot be represented as a finite binary float.
    basis = gm.rational_null_space([[3, -1]], 2)
    assert basis == [[Fraction(1, 3), Fraction(1)]]


def main() -> int:
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_") and callable(v)]
    failed = 0
    for t in tests:
        try:
            t()
            print(f"PASS {t.__name__}")
        except AssertionError as e:  # report and continue
            failed += 1
            print(f"FAIL {t.__name__}: {e!r}")
    print(f"{len(tests) - failed}/{len(tests)} passed")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
