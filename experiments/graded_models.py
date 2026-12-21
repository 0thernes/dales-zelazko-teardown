"""Finite models of graded Hilbert data, for numerical consistency checks of the paper's claims.

A graded Hilbert datum (paper, Section 5) is a family of subspaces H_n of V_n = (C^2)^{(x) n}
with H_0 = C and H_{m+n} contained in H_m (x) H_n.  This module builds such families from a
"window constraint": fix a subspace U of V_r (r >= 1) and let

    H_n = V_n                                   for n < r,
    H_n = { v in V_n : every length-r window of v lies in U }   for n >= r,

that is, H_n is the intersection over i of V_i (x) U (x) V_{n-i-r}.  Tensoring with a fixed
space commutes with intersections of subspaces, so H_{m+n} lies in (H_m (x) V_n) and in
(V_m (x) H_n), whose intersection is H_m (x) H_n.  The family therefore satisfies the inclusion
axiom; it is a graded Hilbert datum (paper, Section 5) when, in addition, every H_n is nonzero,
which the tests check.

Two arithmetics are provided: floating point (numpy, any size) and exact rational arithmetic
(fractions.Fraction, small sizes) for an independent check of the same identities.
Nothing here depends on the audited preprint's specific construction, which is far too large to
compute.
"""

from __future__ import annotations

import itertools
from fractions import Fraction

import numpy as np

# Tensor convention: a vector of V_n is an array of length 2**n indexed by words w in {0,1}^n,
# with the FIRST letter most significant.  Then (u (x) v)[w1 w2] = u[w1] * v[w2] is np.kron(u, v).


def window_constraint_basis(U: np.ndarray, r: int, n: int, tol: float = 1e-10) -> np.ndarray:
    """Return orthonormal columns spanning H_n for the column span of U.

    Repeated and zero generators are allowed. Numerical rank is relative to the
    largest singular value after column scaling. A nearly dependent family can
    have a tolerance-dependent rank. Use rational_window_basis for exact data.
    """
    if r < 1 or n < 0 or not 0 < tol < 1:
        raise ValueError("Expected r >= 1, n >= 0 and 0 < tol < 1")
    U = np.asarray(U, dtype=complex)
    if U.ndim != 2 or U.shape[0] != 2**r or not np.isfinite(U).all():
        raise ValueError("Expected a finite matrix with 2**r rows")
    if n < r:
        return np.eye(2**n, dtype=complex)
    # A reduced QR can complete dependent columns with arbitrary directions.
    # Scale each nonzero generator separately so that its units do not set the rank.
    scales = np.maximum(np.abs(U.real), np.abs(U.imag)).max(axis=0)
    active = scales > 0
    # Real division avoids taking a complex reciprocal of a subnormal scale.
    scaled = U.real[:, active] / scales[active] + 1j * (U.imag[:, active] / scales[active])
    Q, sigma, _ = np.linalg.svd(scaled, full_matrices=False)
    if sigma.size:
        Q = Q[:, sigma > tol * sigma[0]]
    P_perp = np.eye(2**r, dtype=complex) - Q @ Q.conj().T
    # v is in H_n iff (I_{2^i} (x) P_perp (x) I_{2^{n-i-r}}) v = 0 for every window position i.
    blocks = []
    for i in range(n - r + 1):
        blocks.append(np.kron(np.kron(np.eye(2**i), P_perp), np.eye(2 ** (n - i - r))))
    M = np.vstack(blocks)
    # Null space of M via SVD.
    # M is square or tall, so reduced SVD still returns every right singular vector.
    _, s, vh = np.linalg.svd(M, full_matrices=False)
    rank = int(np.sum(s > tol * max(1.0, s[0] if s.size else 1.0)))
    return vh[rank:].conj().T


def projector(B: np.ndarray) -> np.ndarray:
    """Orthogonal projector onto the column span of an orthonormal basis B."""
    return B @ B.conj().T


def basis_vector(word: tuple[int, ...]) -> np.ndarray:
    e = np.zeros(2 ** len(word), dtype=complex)
    e[int("".join(map(str, word)), 2) if word else 0] = 1.0
    return e


def words(n: int):
    return itertools.product((0, 1), repeat=n)


# ---------------------------------------------------------------------------------------------
# Exact rational versions (small n only)


def rational_null_space(rows: list[list[Fraction]], ncols: int) -> list[list[Fraction]]:
    """Basis of the null space of a rational matrix given by its rows (exact Gauss-Jordan)."""
    # Integer coefficients must also undergo exact division at the first pivot.
    A = [[Fraction(value) for value in row] for row in rows]
    pivots = []
    r = 0
    for c in range(ncols):
        piv = next((i for i in range(r, len(A)) if A[i][c] != 0), None)
        if piv is None:
            continue
        A[r], A[piv] = A[piv], A[r]
        inv = 1 / A[r][c]
        A[r] = [x * inv for x in A[r]]
        for i in range(len(A)):
            if i != r and A[i][c] != 0:
                f = A[i][c]
                A[i] = [a - f * b for a, b in zip(A[i], A[r])]
        pivots.append(c)
        r += 1
        if r == len(A):
            break
    free = [c for c in range(ncols) if c not in pivots]
    basis = []
    for fcol in free:
        v = [Fraction(0)] * ncols
        v[fcol] = Fraction(1)
        for i, pc in enumerate(pivots):
            v[pc] = -A[i][fcol]
        basis.append(v)
    return basis


def rational_window_basis(U_perp_rows: list[list[Fraction]], r: int, n: int) -> list[list[Fraction]]:
    """Exact basis (not orthonormal) of H_n: kernel of all window copies of the given functionals.

    U_perp_rows are linear functionals on V_r (rows of length 2**r) whose common kernel is U.
    """
    if n < r:
        return [[Fraction(int(i == j)) for j in range(2**n)] for i in range(2**n)]
    rows = []
    for i in range(n - r + 1):
        pre, post = 2**i, 2 ** (n - i - r)
        for f in U_perp_rows:
            for a in range(pre):
                for b in range(post):
                    row = [Fraction(0)] * (2**n)
                    for k in range(2**r):
                        if f[k] != 0:
                            row[(a * 2**r + k) * post + b] = f[k]
                    rows.append(row)
    return rational_null_space(rows, 2**n)


def rational_projector_diagonal(basis: list[list[Fraction]]) -> list[Fraction]:
    """Exact diagonal of the orthogonal projector onto span(basis), for real rational vectors.

    P = B (B^T B)^{-1} B^T, so P_ww = b_w^T G^{-1} b_w with G the Gram matrix and b_w row w of B.
    """
    k = len(basis)
    if k == 0:
        return []
    n = len(basis[0])
    G = [[sum(basis[i][t] * basis[j][t] for t in range(n)) for j in range(k)] for i in range(k)]
    # Invert G exactly.
    aug = [G[i][:] + [Fraction(int(i == j)) for j in range(k)] for i in range(k)]
    for c in range(k):
        piv = next(i for i in range(c, k) if aug[i][c] != 0)
        aug[c], aug[piv] = aug[piv], aug[c]
        inv = 1 / aug[c][c]
        aug[c] = [x * inv for x in aug[c]]
        for i in range(k):
            if i != c and aug[i][c] != 0:
                f = aug[i][c]
                aug[i] = [a - f * b for a, b in zip(aug[i], aug[c])]
    Ginv = [row[k:] for row in aug]
    diag = []
    for w in range(n):
        bw = [basis[i][w] for i in range(k)]
        diag.append(sum(bw[i] * Ginv[i][j] * bw[j] for i in range(k) for j in range(k)))
    return diag
