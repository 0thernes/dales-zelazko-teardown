"""Falsification tests for the claims of Section 5 of the paper (claims ledger IDs in brackets).

Run:  python -I experiments/test_graded_models.py        (exit code 0 = all tests passed)
Also collectable by pytest.  Deterministic: every random draw uses an explicit seed.

What a failure would mean is stated in each test.  These are numerical tests on finite models;
they cannot prove the claims, only fail to refute them.  The claims themselves have paper proofs,
and the qualitative ones are kernel-checked in Lean.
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
    return [gm.window_constraint_basis(U, r, n) for n in range(n_max + 1)]


def test_axiom_inclusion():
    """[C-GRADED] H_{m+n} lies in H_m (x) H_n for the window-constraint models.

    Failure would mean the test models are not graded Hilbert data (a bug in this file), so every
    other test here would be void.
    """
    for seed in SEEDS:
        U = random_constraint(seed)
        H = fibers(U, 2, 7)
        for m in range(0, 4):
            for n in range(0, 4):
                if H[m + n].shape[1] == 0:
                    continue
                Pmn = gm.projector(np.kron(H[m], H[n]))
                err = np.linalg.norm(Pmn @ H[m + n] - H[m + n])
                assert err < 1e-8, (seed, m, n, err)


def test_projection_compatibility():
    """[C-ASSOC] P_{m+n}(P_m u (x) v) = P_{m+n}(u (x) v): the identity behind associativity.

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
    """[C-JSR] sum_w ||P_n e_w||^2 = dim H_n, hence max_w ||P_n e_w|| >= 2^{-n/2} if H_n != 0.

    This is the second proof of Theorem 5.2 (rho(x1, x2) >= 2^{-1/2}).  A model with H_n != 0 and
    max_w ||P_n e_w|| < 2^{-n/2} would refute it.
    """
    worst = math.inf
    for seed in SEEDS:
        for dim_u in (2, 3):
            H = fibers(random_constraint(seed, dim_u=dim_u), 2, N_MAX)
            for n in range(1, N_MAX + 1):
                d = H[n].shape[1]
                if d == 0:
                    continue
                P = gm.projector(H[n])
                norms2 = np.real(np.diag(P))  # ||P e_w||^2 = <P e_w, e_w> = P_ww
                assert abs(norms2.sum() - d) < 1e-7, (seed, n, norms2.sum(), d)
                ratio = math.sqrt(norms2.max()) / 2 ** (-n / 2)
                worst = min(worst, ratio)
                assert ratio >= 1 - 1e-9, (seed, dim_u, n, ratio)
    print(f"  smallest max_w ||P_n e_w|| / 2^(-n/2) observed: {worst:.4f}")


def test_decomposition_constant_sqrt2():
    """[C-SQRT2] Proposition 5.1: y in H_{l+1} equals sum_i a_i (x) e_i with sum ||a_i|| <= sqrt(2) ||y||.

    Failure (a ratio above sqrt 2, or a_i outside H_l) would refute Proposition 5.1.
    """
    rng = np.random.default_rng(7)
    worst = 0.0
    for seed in SEEDS:
        H = fibers(random_constraint(seed), 2, 8)
        for l in range(0, 8):
            B = H[l + 1]
            if B.shape[1] == 0:
                continue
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
    """[C-COR12-INVALID] Negative test: the hypothesis used by the printed proof of Corollary 1.2
    (word norms below theta^k with theta < 1) holds for the generators (x1/2, x2/2) of the same
    left ideal while every fiber is nonzero.  With weight g = 0 the word norms are
    ||(x/2)_w|| = 2^{-k} ||P_k e_w|| <= 2^{-k}.  So a valid version of that argument would prove a
    nonzero graded algebra finite-dimensional; the printed argument cannot be valid.
    The test fails if the models used have a zero fiber (then the witness is void).
    """
    for seed in SEEDS:
        H = fibers(random_constraint(seed, dim_u=3), 2, N_MAX)
        for k in range(1, N_MAX + 1):
            assert H[k].shape[1] >= 1, "need nonzero fibers for the witness"
            P = gm.projector(H[k])
            mu_half = 2.0**-k * math.sqrt(np.real(np.diag(P)).max())
            assert mu_half <= 0.5**k + 1e-12
            assert mu_half >= 2.0**-k * 2 ** (-k / 2) - 1e-12  # and Theorem 5.2's bound, scaled


def test_exact_rational_trace_identity():
    """[C-JSR, exact] The trace identity and the bound in exact rational arithmetic.

    A different arithmetic (fractions.Fraction, no floating point, no numpy) on a rational window
    constraint, as an independent check of the floating-point tests above.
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
