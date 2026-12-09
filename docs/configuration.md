# Configuration

The project has no configuration file, no secrets and no service. What it depends on is pinned in
the files below; the scripts read two optional environment variables.

## Pins

| What | Where | Value |
|---|---|---|
| Lean toolchain | `lean/lean-toolchain` | `leanprover/lean4:v4.33.1` |
| Mathlib and the other Lean packages | `lean/lake-manifest.json` | Mathlib `0df444a360eaa60ab8c11dca51a86af692955474`; all nine revisions equal those of the platform's checker (see `audit/REPLAY.md`) |
| Python packages | `requirements.txt` | `numpy==2.0.2` |
| Upstream inputs | `evidence/upstream.sha256` | SHA-256 of every verbatim upstream file |
| GitHub Actions | `.github/workflows/*.yml` | see the `uses:` lines |
| LaTeX engine | none | tectonic, any recent version; needed only for `just paper` |

The Python version is not pinned. The logged runs used Python 3.9.13 on Windows; CI uses the
version set in `.github/workflows/ci.yml`.

## Lean options

`lean/lakefile.toml` sets `autoImplicit = false` and `relaxedAutoImplicit = false` for our library
`DZTeardown`. The upstream libraries and the guard file `lean/Audit/Replay.lean` are compiled with
Lean's default options, in which `autoImplicit` is on; the platform's `formal-conjectures` project
turns it off in its own lakefile (`upstream/pr/formal-conjectures.lakefile.toml`). Every identifier
in the formal statement and in the guards is either bound by a quantifier or a Mathlib constant,
so the option does not change their meaning.

## Environment variables

| Variable | Read by | Effect | Default |
|---|---|---|---|
| `PYTHON` | `scripts/dev.sh`, `scripts/mutation-tests.sh` | the Python interpreter to use for setup and tests | the first of `python3`, `python` that already has the pinned numpy, else the first that runs Python 3 |
| `AXIOMS_LOG` | `scripts/dev.sh axioms` | where to write the axiom report of our library (the script tests point it at a temporary file) | `evidence/axioms.log` |

`bash scripts/dev.sh python-info` prints the interpreter that will be used and its numpy version.

## Network

Only setup needs the network: elan downloads the pinned toolchain, `lake exe cache get` downloads
the prebuilt Mathlib cache for the pinned commit (several GB), and pip installs `requirements.txt`
if the chosen interpreter lacks the pinned numpy. The replay, the checks and the tests run offline.

## Resources

One Lean process that imports Mathlib committed 7.6 to 9.0 GB of memory on Windows on 2026-12-09
(`evidence/interrupted-run-2026-12-09/memory-samples.log`). The scripts ask Lake for one target
at a time, so they start one Lean process at a time; before 2026-12-09 step 2 of the replay and
`just build` could start two (CHANGELOG, Fixed). Do not run a second build or an editor's Lean
server meanwhile. On Windows, `scripts/memory-sampler.ps1` records the memory of each Lean process
during a run (see its header); two sample lines with the same time mean two Lean processes at
once. Disk: about 7 GB for `lean/.lake/packages`.
