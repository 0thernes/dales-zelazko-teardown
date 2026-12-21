"""Generated checks of the finite window model. See docs/reviews/window-model.md."""
from __future__ import annotations

from collections import Counter
from fractions import Fraction
from pathlib import Path
import sys

from hypothesis import Phase, given, settings, strategies as st
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "experiments"))
import graded_models as gm  # noqa: E402


COUNTS: Counter[str] = Counter()
RUN = settings(
    max_examples=1200,
    deadline=None,
    database=None,
    derandomize=True,
    phases=(Phase.generate, Phase.shrink),
)


@RUN
@given(
    r=st.integers(1, 3),
    n=st.integers(0, 4),
    pattern=st.lists(st.integers(-1, 7), min_size=0, max_size=10),
    exponent=st.integers(-100, 100),
)
def coordinate_windows(r, n, pattern, exponent):
    """A word is admissible exactly when each contiguous window is allowed."""
    width = 2**r
    U = np.zeros((width, len(pattern)), dtype=complex)
    allowed = set()
    for j, entry in enumerate(pattern):
        if entry >= 0:
            value = entry % width
            allowed.add(value)
            U[value, j] = (1j ** j) * 10.0 ** (exponent if j % 2 else -exponent)
    diagonal = [
        int(all(((w >> i) & (width - 1)) in allowed for i in range(n - r + 1)))
        for w in range(2**n)
    ]
    B = gm.window_constraint_basis(U, r, n)
    np.testing.assert_equal(B.shape, (2**n, sum(diagonal)))
    np.testing.assert_allclose(gm.projector(B), np.diag(diagonal), atol=1e-9, rtol=0)
    COUNTS["coordinate windows"] += 1


@RUN
@given(
    r=st.integers(1, 2),
    n=st.integers(0, 3),
    coefficients=st.lists(st.integers(-4, 4), min_size=8, max_size=8),
)
def rational_windows(r, n, coefficients):
    """Compare floating generators with exact linear equations over the rationals."""
    width = 2**r
    rows = [coefficients[:width], coefficients[width:2 * width]]
    equations = [[Fraction(x) for x in row] for row in rows]
    exact = gm.rational_window_basis(equations, r, n)
    diagonal = gm.rational_projector_diagonal(exact) if exact else [Fraction()] * 2**n
    if sum(diagonal) != len(exact) or not all(0 <= x <= 1 for x in diagonal):
        raise AssertionError("Invalid exact projector diagonal")
    # Obtain generators directly from the two equations by floating SVD.
    _, singular, vh = np.linalg.svd(np.array(rows, dtype=float), full_matrices=True)
    U = vh[int(np.count_nonzero(singular > 1e-10)):].T
    generators = np.hstack((U, -2j * U, U[:, :1]))
    B = gm.window_constraint_basis(generators, r, n)
    np.testing.assert_equal(B.shape, (2**n, len(exact)))
    P = gm.projector(B)
    np.testing.assert_allclose(P.diagonal(), np.array(diagonal, dtype=float), atol=1e-9, rtol=0)
    # Check the entire subspace, including off-diagonal information.
    for vector in exact:
        v = np.array(vector, dtype=float)
        v /= np.linalg.norm(v)
        np.testing.assert_allclose(P @ v, v, atol=1e-9, rtol=0)
    COUNTS["rational windows"] += 1


if __name__ == "__main__":
    coordinate_windows()
    rational_windows()
    for name in ("coordinate windows", "rational windows"):
        if COUNTS[name] < 1000:
            raise SystemExit(f"Too few successful examples for {name}")
        print(f"{name}: {COUNTS[name]} passed")
