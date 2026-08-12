# Colibri provers with GNATprove (SPARK 27) — floating-point benchmark

This repository integrates the two **Colibri** SMT solvers with **GNATprove**
(SPARK 27 / gnatprove 16.1) and benchmarks them against the bundled provers
(Alt-Ergo, Z3, cvc5) on a deliberately hard, floating-point-heavy SPARK
program. It contains:

- the exact setup required to make **colibri v1** and **colibri v2** run with
  gnatprove (including a system fix for a missing library and an optional
  `LD_LIBRARY_PATH` alternative),
- a self-contained floating-point SPARK benchmark (`bench/`) with rounding-
  sensitive, genuinely-hard, curve/numeric, and **real-world-bug** subprograms,
- an investigation of the **colibri / colibri2 command-line flags** and wrapper
  scripts that improve their gnatprove invocation (real step counts),
- an automated benchmark driver (`benchmark.sh`) with per-prover logs and a
  comparison summary,
- the accumulated results from the reference machine (`results/`).

## Repository layout

```
.
├── benchmark.sh              # automated prover benchmark + comparison
├── wrappers/                 # scripts that inject extra flags into colibri
│   ├── colibri               #   --get-steps
│   └── colibri2              #   --show-steps
├── bench/                    # floating-point SPARK benchmark project
│   ├── float_bench.gpr
│   └── src/
│       ├── float_bench.ads   # 7 rounding-sensitive subprograms
│       ├── float_bench.adb
│       ├── float_hard.ads    # 5 genuinely-hard but valid subprograms
│       ├── float_hard.adb
│       ├── float_algorithms.ads # complete loop-based computations
│       ├── float_algorithms.adb #   (online mean, dot product, Newton sqrt)
│       ├── float_curves.ads  # curve/norm subprograms (Bezier hull bug)
│       ├── float_curves.adb
│       ├── float_bugs.ads    # 5 planted float bugs
│       ├── float_bugs.adb
│       ├── float_real_bugs.ads # real-world float bugs (0.1+0.2, Ariane, ...)
│       ├── float_real_bugs.adb
│       └── main.adb          # caller (contextual) assertions
├── results/                  # per-prover logs, summaries, SUMMARY.md
└── README.md
```

## Requirements

- **GNATprove 16.1.0** (SPARK 27, FSF edition), plus GNAT and gprbuild 16.1.0.
- **colibri v2** binary named `colibri2` on `PATH` (default `$HOME/bin/colibri2`).
- **colibri v1** bundle directory (default `$HOME/bin/colibri-2026.06-v7/`).
- `libnsl.so.1` must be resolvable by the dynamic linker (see below).
- GNU `time` (`/usr/bin/time`) for timing; falls back to `date` if absent.

## Setup

### Colibri v2 (easy)

`colibri2` is a **built-in prover** in gnatprove 16.1 (driver and prover
definition ship with the tool). Just put the binary on `PATH`:

```sh
export PATH="$HOME/bin:$PATH"
gnatprove -P proj.gpr --prover=colibri2
```

### Colibri v1 (tricky)

Colibri v1 is built on the ECLiPSe engine; the `colibri` command launches the
bundled `ECLIPSE/lib/x86_64_linux/eclipse.exe` internally (this cannot be
skipped). Two things are needed:

**1. Missing `libnsl.so.1`.** The ECLiPSe engine links against `libnsl.so.1`,
which modern distributions no longer ship (installing `libnsl3` provides only
`libnsl.so.3`). Pick **one** fix:

*Option A — system-wide symlink (needs root):*
```sh
sudo ln -sf /usr/lib64/libnsl.so.3 /usr/lib64/libnsl.so.1
```

*Option B — user-space `LD_LIBRARY_PATH` shim (no root):*
```sh
mkdir -p "$HOME/.local/lib/nslshim"
ln -sf /usr/lib64/libnsl.so.3 "$HOME/.local/lib/nslshim/libnsl.so.1"
export LD_LIBRARY_PATH="$HOME/.local/lib/nslshim${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
```
(Adjust the source path if `libnsl.so.3` is elsewhere, e.g. `/usr/lib/...` on
Debian/Ubuntu. Append the `export` to `~/.bashrc` to persist. Both fixes are
equivalent; the `LD_LIBRARY_PATH` must be set before gnatprove runs so it
propagates to the `colibri` → `eclipse.exe` subprocesses.)

**2. Add the bundle directory to `PATH`:**
```sh
export PATH="$HOME/bin/colibri-2026.06-v7:$PATH"
gnatprove -P proj.gpr --prover=colibri
```

> **Note on `$HOME/bin/gnatprove`.** If a `gnatprove` symlink exists in
> `$HOME/bin` pointing to an *older* install (e.g. 15.1), do **not** prepend
> `$HOME/bin` to `PATH` for the whole run — it shadows the newer gnatprove and
> changes its behaviour and output format. `benchmark.sh` invokes gnatprove by
> absolute path to avoid this.

## Improving the colibri invocation (flags)

gnatprove's built-in definitions invoke the colibri binaries with **no extra
flags** (`colibri --memlimit %m %f`, `colibri2 %f`), so neither reports real
proof steps and gnatprove shows "1 step" for every proof. We read both
`--help` outputs in full and investigated every flag that could plausibly
matter, measuring proven-check counts on the hard float unit (where default
colibri2 proves nothing) and on the whole benchmark:

| flag | result on this benchmark |
|---|---|
| colibri v1 `--get-steps` | **kept** — emits `Steps : N`, parsed by the `colibri` driver into real step counts |
| colibri2 `--show-steps` | **kept** — emits `(steps N)`, parsed by the `colibri2` driver |
| colibri2 `--learning` / `COLIBRI2_LEARNING` | no change in proven checks |
| colibri2 `--linearize` | no change |
| colibri2 `--egraph-merging-rounds` | no change |
| colibri2 `--lra-new-intr-dom` | no change |
| colibri2 `--simplex-improve-distance` | no change |
| colibri2 `--mode full` | no change |
| colibri2 `--try-disprove-forall-using-domain` | no change |
| colibri2 `--dec-at-operators` | no change |
| colibri2 `--lra-fourier` | **worse** (more unproved) |
| colibri v1 `--external-simplex z3` | **much worse** (0.4 s → timeout) |

Conclusion: no solver flag improves colibri proving power on floating-point
problems; the only safe improvement is the step-reporting flags. The perf
flags were left out of the wrappers (two of them actively hurt). Colibri2's FP
weakness is structural — its documentation states "the reasoning power for
bitvectors and floating point is still lacking compared with COLIBRI".

## The floating-point benchmark

`bench/` uses no SPARK library. All 232 verification conditions involve
floating-point arithmetic, so the provers must reason about IEEE-754 rounding
directly.

### `Float_Bench` — rounding-sensitive but reachable

| subprogram | what must be proved |
|---|---|
| `Horner` | monotone `C*X**2 + B*X + A` stays `>= 0` through rounding |
| `Mean` | `(A+B+C)/3` stays within `[A, C]` after rounding |
| `Sum_Squares` | loop invariant `S <= I + 1` over a float accumulator |
| `Normalized` | `X/Scale` stays `<= 100` after rounding |
| `Product` | rounded product of `[0,10]` values stays `<= 100` |
| `Distance` | `abs X + abs Y` stays `<= 200` |
| `Small_Positive` | `X/1e5` does not round down to zero |

### `Float_Hard` — genuinely hard, but valid

| subprogram | what must be proved |
|---|---|
| `Logistic` | `3*X*(1-X)` on `[0,1]` stays in `[0,1]` through 3 roundings |
| `Harmonic_Mean` | `2/(1/A + 1/B)` with `A,B` in `[1,100]` stays in `[1,100]` |
| `Fraction` | `X/(X+Y)` stays in `[0,1]` (division monotonicity) |
| `Stable_Mean` | `A + (B-A)/2` and `(A+B)/2` agree to `1e-2` (error bound) |
| `Sq_Diff` | `X*X - Y*Y` stays within `1e-2` when `|X-Y| <= 1e-3` |

The error-bound subprograms require rounding-error-magnitude reasoning and are
deliberately beyond the automatic capability of all five solvers without the
SPARK float lemma library.

### `Float_Algorithms` — complete loop-based computations

| subprogram | what must be proved |
|---|---|
| `Online_Mean` | numerically-stable mean `M := M + (x_i - M)/i` stays in `[0,100]` through every rounded update |
| `Dot_Product` | running sum of `[-1,1]^2` products stays within `[-I, I]` |
| `Newton_Sqrt` | Newton iterations `G := (G + X/G)/2` stay in `[1, X+1]` (incl. the `X/G` division) |

Only `Newton_Sqrt'Result >= 1.0` is left unproved by cvc5/z3/altergo/colibri2;
colibri v1 is the only prover that closes it.

### `Float_Curves` — curve / numeric geometry

| subprogram | what must be proved |
|---|---|
| `Norm2` | `X*X + Y*Y` of a `[-1,1]^2` vector stays in `[0,4]` |
| `Cubic_Bezier` | a Bezier point with control points in `[0,1]` stays in `[0,1]` — **the rounded Bernstein coefficients can push it to 1.0000001** (a real, subtle graphics bug) |

### `Float_Bugs` / `Float_Real_Bugs` — planted and real-world float bugs

Every subprogram has a *false* postcondition (or an unprovable overflow check);
a prover with accurate IEEE-754 reasoning should report a concrete
counterexample.

| subprogram | real-world basis | planted bug |
|---|---|---|
| `Bug_Associativity` | — | claims `(X+Y)+Z = X+(Y+Z)` |
| `Bug_Roundtrip` | — | claims `(X/Y)*Y = X` |
| `Bug_Cancellation` | — | claims `(X+Y)-Y = X` |
| `Bug_Overflow_Sum` / `_Square` | — | addition / squaring overflows |
| `Bug_Classic_Double` | 0.1+0.2 | claims `0.1 + 0.2 = 0.3` (double) |
| `Bug_Price_Total` | money/decimal | claims `0.1 + 0.2 + 0.3 = 0.6` (double) |
| `Bug_Mult_Assoc` | — | claims `(X*Y)*Z = X*(Y*Z)` |
| `Bug_Conversion` | Ariane 5 | converting `Float` to 16-bit `Integer` overflows |
| `Cubic_Bezier` | graphics | Bezier point leaves `[0,1]` due to rounding |

## Running the benchmark

```sh
./benchmark.sh                          # all five provers
./benchmark.sh --provers "cvc5 z3"      # a subset
./benchmark.sh --jobs 14 --level 4      # cores / proof level
./benchmark.sh --proof-timeout 30       # per-VC timeout in seconds (default)
./benchmark.sh --use-wrappers           # use wrappers/ (--get-steps/--show-steps)
./benchmark.sh --summarize-only         # rebuild results/SUMMARY.md from logs
```

Options (flags or environment variables):

| flag | env var | default |
|---|---|---|
| `--provers "p1 p2"` | `PROVERS` | `colibri colibri2 altergo z3 cvc5` |
| `--jobs N` | `JOBS` | `14` |
| `--level N` | `LEVEL` | `4` |
| `--proof-timeout S` | `PROOF_TIMEOUT` | `30` (per-VC) |
| `--timeout S` | `PER_PROVER_TIMEOUT` | `7200` (wall budget, 0 = none) |
| `--use-wrappers` | `USE_WRAPPERS=1` | off |
| `--results-dir DIR` | `RESULTS_DIR` | `results` |
| `--project FILE` | `PROJECT_FILE` | `bench/float_bench.gpr` |
| `--summarize-only` | `SUMMARIZE_ONLY=1` | off |

Solver dirs / gnatprove are overridable via `COLIBRI1_BIN`, `COLIBRI2_BIN`,
`GNATPROVE`, `BASE_PATH`.

## Results (reference run)

Flags: `--level=4 -j14 --counterexamples=on --report=statistics
--timeout=30`, wrappers enabled, 232 verification conditions. (The reference
machine ran other jobs concurrently, so wall times are indicative.)

| prover | checks proved | unproved | counterexamples | VC by prover | max steps | wall time |
|---|---|---|---|---|---|---|
| colibri v1 (2026.06) | 188 / 232 | 44 | 10 | 271 | 4695 | 0:49.7 |
| colibri2 (0.6) | 109 / 232 | 123 | 9 | 240 | 696348 | 5:37.0 |
| Alt-Ergo 2.6.1 | 183 / 232 | 49 | 9 | 259 | 288513 | 2:35.8 |
| Z3 4.15.4 | 204 / 232 | 28 | 11 | 789 | 91210 | 1:22.5 |
| CVC5 1.3.2 | 218 / 232 | 14 | 11 | 1214 | 17485 | 0:45.1 |

### Bug detection

`CE` = concrete counterexample reported; `PROVED` = the prover claimed to prove
the false postcondition; `–` = neither (could not prove, no counterexample).

| planted bug | colibri | colibri2 | altergo | z3 | cvc5 |
|---|---|---|---|---|---|
| overflow (sum / square) | CE | CE | CE | CE | CE |
| associativity (`+`) | CE | CE | CE | CE | CE |
| division round-trip | CE | CE | CE | CE | CE |
| cancellation `(X+Y)-Y=X` | **PROVED** | CE | CE | CE | CE |
| `0.1 + 0.2 = 0.3` | CE | CE | CE | CE | CE |
| `0.1+0.2+0.3 = 0.6` | CE | CE | CE | CE | CE |
| multiplication assoc. | CE | CE | CE | CE | CE |
| Ariane conversion | CE | – | – | CE | CE |
| Bezier convex hull | CE | – | – | CE | – |

**Z3 finds all 10 planted bugs.** CVC5 finds 9-10 (run dependent). Colibri v1
finds 9 but **unsoundly proves** the cancellation bug. Colibri2 and Alt-Ergo
find 7.

## Known issues found

### 1. colibri v1 returns a false proof (genuine unsoundness)

Colibri v1 claims to prove `(X+Y) - Y = X` for `X in [1,100]`, `Y in [1e7,1e8]`
(`Bug_Cancellation`). This is false in IEEE-754, and it is **not** a gnat2why
constant-folding artifact:

- the postcondition is verified on a *symbolic* VC (X, Y are function
  parameters; the generated `.smt2` contains polymorphic variables, no folded
  constants),
- a compiled C program confirms the real single-precision value:
  `(4.0f + 1.0e8f) - 1.0e8f = 0` (not 4.0),
- colibri v1 answers `unsat` (proof) on that VC, while the other four provers
  report the concrete counterexample `0.0`.

Colibri v1 therefore treats normal-range float `+`/`-` as exact real
arithmetic. The same model is what lets it be the only prover to close
`Newton_Sqrt'Result >= 1.0` — it helps and hurts in different places.

### 2. gnat2why constant-folds float literals as exact rationals

A nullary function returning `0.1 + 0.2` with postcondition `= 0.3` is
"proved" by *all* provers in one step. The reason is upstream of the solvers:
gnat2why constant-folds the expression in exact rational arithmetic, where
`1/10 + 2/10 = 3/10`, ignoring IEEE rounding. With **symbolic** operands
(`A + B` with `A = 0.1`, `B = 0.2`), the correct IEEE semantics apply and the
bug is found. So constant float expressions in specs are evaluated exactly,
not as IEEE-754 values.

## Reproducing

```sh
# 1. make libnsl.so.1 resolvable, and export the colibri directories
#    (system symlink -- needs root, or the LD_LIBRARY_PATH shim from Setup)
sudo ln -sf /usr/lib64/libnsl.so.3 /usr/lib64/libnsl.so.1

# 2. run the benchmark with the colibri wrappers (~10 min, -j14, 30 s/VC)
./benchmark.sh --use-wrappers

# 3. inspect the output
cat results/SUMMARY.md
```

The raw gnatprove logs, GNU-time files, and per-prover summaries are kept in
`results/`, so results can be re-analyzed without re-running the proofs
(`./benchmark.sh --summarize-only`).

## Troubleshooting

- **All checks unproved when using colibri v1**: check that `libnsl.so.1`
  resolves (`ldd .../ECLIPSE/lib/x86_64_linux/eclipse.exe | grep nsl`) and the
  bundle dir is on `PATH`.
- **`prover colibri was selected, but it is not installed`**: the `colibri`
  binary is not on `PATH`.
- **Unusually formatted gnatprove output**: a different gnatprove version was
  picked up from `PATH`; the script always uses `$GNATPROVE`.
- **`--prover=colibri` vs `--prover=colibri2`**: different provers, different
  drivers. `--prover=all` selects only `cvc5, z3, altergo`.
- **Proofs taking too long**: lower `--proof-timeout`, or raise `--jobs` up to
  the core count.

## License

The SPARK benchmark, wrappers, and scripts are provided under the Apache-2.0
WITH LLVM-exception license (same terms as the SPARK library). Colibri v1 and
v2 are third-party solvers subject to their own licenses.
