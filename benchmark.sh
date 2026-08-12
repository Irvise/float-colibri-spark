#!/usr/bin/env bash
#
# benchmark.sh
#
# Automatically run GNATprove's provers on the floating-point benchmark and
# compare the results. For each prover it:
#   * cleans the object directory (fresh session per prover)
#   * runs  gnatprove -P bench/float_bench.gpr -U -j<JOBS> --level=<LEVEL>
#          --prover=<p> --report=statistics --counterexamples=on
#   * records wall-clock time and peak memory
#   * parses the log into proved / unproved check counts and max proof steps
#   * accumulates everything in results/ and produces a comparison summary.
#
# Usage:
#   ./benchmark.sh                         # run all five provers
#   ./benchmark.sh --provers "cvc5 z3"     # subset
#   ./benchmark.sh --jobs 8 --level 4
#   ./benchmark.sh --proof-timeout 30      # per-VC timeout (seconds)
#   ./benchmark.sh --use-wrappers          # use wrappers/ to add solver flags
#   ./benchmark.sh --summarize-only        # only rebuild results/SUMMARY.md
#                                           # from existing logs
#
# The same settings can be given through environment variables:
#   PROVERS, JOBS, LEVEL, PER_PROVER_TIMEOUT, PROOF_TIMEOUT,
#   RESULTS_DIR, PROJECT_FILE

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------------------------------------------------------------------------
# Configuration (override with flags or environment variables)
# ---------------------------------------------------------------------------
PROJECT_FILE="${PROJECT_FILE:-$SCRIPT_DIR/bench/float_bench.gpr}"
RESULTS_DIR="${RESULTS_DIR:-$SCRIPT_DIR/results}"
JOBS="${JOBS:-14}"
LEVEL="${LEVEL:-4}"
PER_PROVER_TIMEOUT="${PER_PROVER_TIMEOUT:-7200}"   # wall-clock budget per prover (seconds), 0 = no limit
PROOF_TIMEOUT="${PROOF_TIMEOUT:-30}"               # per-VC timeout in seconds, passed to gnatprove --timeout
COUNTEREXAMPLES="${COUNTEREXAMPLES:-on}"
PROVERS="${PROVERS:-colibri colibri2 altergo z3 cvc5}"
# When 1, do not run the provers; just re-derive the summaries and the
# comparison table from logs already present in RESULTS_DIR.
SUMMARIZE_ONLY="${SUMMARIZE_ONLY:-0}"
# When 1, prepend $SCRIPT_DIR/wrappers to PATH for the colibri/colibri2 runs so
# the wrappers (which add --get-steps / --show-steps) are used.
USE_WRAPPERS="${USE_WRAPPERS:-0}"

# Extra PATH prefix needed to locate each solver binary.
# colibri2 lives in $HOME/bin; colibri v1 lives in its bundle directory.
declare -A PROVER_PATH=(
  [colibri]="${COLIBRI1_BIN:-$HOME/bin/colibri-2026.06-v7}"
  [colibri2]="${COLIBRI2_BIN:-$HOME/bin}"
)

# GNATprove is invoked by absolute path so that prepending the solver
# directories to PATH cannot shadow it with a different version.
# ($HOME/bin contains a `gnatprove` symlink pointing at an old 15.1 install.)
GNATPROVE="${GNATPROVE:-$HOME/bin/gnatprove-x86_64-linux-16.1.0-1/bin/gnatprove}"

# Base PATH for every run (GNAT, gprbuild and OS tools).
BASE_PATH="${BASE_PATH:-$HOME/bin/gnat-x86_64-linux-16.1.0-1/bin:$HOME/bin/gprbuild-x86_64-linux-25.0.0-1/bin:/usr/local/bin:/usr/bin:/bin}"

# ---------------------------------------------------------------------------
# Helper functions
# ---------------------------------------------------------------------------
msg()   { printf '%s\n' "$*"; }
die()   { msg "error: $*"; exit 1; }

count_lines() { # count_lines <pattern> <file>  -> number of matching lines
  grep -cE "$1" "$2" 2>/dev/null || true
}

# gnatprove prints the prover display name in reports ("CVC5", "Z3", ...),
# which differs from the --prover value used on the command line.
display_name() {
  case "$1" in
    cvc5)     echo "CVC5" ;;
    z3)       echo "Z3" ;;
    altergo)  echo "altergo" ;;
    colibri)  echo "colibri" ;;
    colibri2) echo "colibri2" ;;
    *)        echo "$1" ;;
  esac
}

sum_vc() { # sum_vc <prover-name> <file> -> total VCs proved by that prover
  local p file
  p="$(display_name "$1")"
  file="$2"
  grep -oE "proved \(${p}: [0-9]+ VC" "$file" 2>/dev/null \
    | grep -oE '[0-9]+' \
    | awk '{s += $1} END {print s+0}'
}

max_steps() { # max_steps <prover-name> <file> -> max steps in that prover's successful proofs
  local p file
  p="$(display_name "$1")"
  file="$2"
  grep -E "proved \(${p}:" "$file" 2>/dev/null \
    | grep -oE "and [0-9]+ steps?" \
    | grep -oE '[0-9]+' \
    | sort -n | tail -1
}

# gnatprove can emit messages in two layouts: the "pretty" format
#   " info: ..."   /   " medium: ..."  followed by "--> file:line:col"
# and the "oneline" format
#   "file:line:col: info: ..."  /  "file:line:col: medium: ..."
# (the latter is used by some gnatprove builds for non-interactive output).
# extract_unproved handles both; the caller relies on it via:
#   - proved   : any line containing "info:"
#   - unproved : any line containing "medium:" or "high:"
extract_unproved() { # extract_unproved <file> -> sorted unique file:line:col
  local file="$1"
  {
    # oneline layout: the location precedes ': medium:' / ': high:'
    grep -E ':[0-9]+: (medium|high):' "$file" \
      | grep -oE '[a-zA-Z_][a-zA-Z0-9_]*\.(ads|adb):[0-9]+:[0-9]+'
    # pretty layout: the '--> file:line:col' line right after the message
    grep -A1 '^ *medium:\|^ *high:' "$file" \
      | grep -oE '[a-zA-Z_][a-zA-Z0-9_]*\.(ads|adb):[0-9]+:[0-9]+'
  } | sort -u
}

wall_time() { # wall_time <gnu-time-file> -> the elapsed string ("n/a" if unknown)
  awk '/Elapsed \(wall clock\) time/ { sub(/^.*: /, ""); print; exit }' "$1" 2>/dev/null || true
  [[ -s "$1" ]] || echo "n/a"
}

# ---------------------------------------------------------------------------
# Command-line flags
# ---------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
  case "$1" in
    --provers)      PROVERS="$2"; shift 2 ;;
    --jobs)         JOBS="$2"; shift 2 ;;
    --level)        LEVEL="$2"; shift 2 ;;
    --timeout)      PER_PROVER_TIMEOUT="$2"; shift 2 ;;
    --proof-timeout) PROOF_TIMEOUT="$2"; shift 2 ;;
    --results-dir)  RESULTS_DIR="$2"; shift 2 ;;
    --project)      PROJECT_FILE="$2"; shift 2 ;;
    --use-wrappers) USE_WRAPPERS=1; shift ;;
    --summarize-only) SUMMARIZE_ONLY=1; shift ;;
    -h|--help)
      sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) die "unknown option: $1 (see --help)" ;;
  esac
done

[[ -f "$PROJECT_FILE" ]] || die "project file not found: $PROJECT_FILE"

mkdir -p "$RESULTS_DIR"
PROJ_DIR="$(cd "$(dirname "$PROJECT_FILE")" && pwd)"
OBJ_DIR="$PROJ_DIR/obj"

msg "======================================================================"
msg " Floating-point prover benchmark"
msg "   project : $PROJECT_FILE"
msg "   provers : $PROVERS"
msg "   jobs    : $JOBS   level : $LEVEL"
msg "   results : $RESULTS_DIR"
msg "======================================================================"

PROVERS_ARRAY=($PROVERS)

# Parse one prover log + timing file and write results/<p>.summary.
accumulate_summary() { # accumulate_summary <prover> <log> <timefile>
  local p="$1" log="$2" gtime="$3"
  local proved unproved counterex vc_by_prover steps wall
  proved=$(count_lines 'info:' "$log")
  unproved=$(count_lines 'medium:|high:' "$log")
  counterex=$(count_lines '^ *high:' "$log")
  vc_by_prover=$(sum_vc "$p" "$log")
  steps=$(max_steps "$p" "$log")
  wall=$(wall_time "$gtime")

  {
    printf 'prover=%s\n' "$p"
    printf 'exit=%s\n' "$(cat "$RESULTS_DIR/$p.exit" 2>/dev/null || echo "n/a")"
    printf 'proved=%s\n' "$proved"
    printf 'unproved=%s\n' "$unproved"
    printf 'counterexamples=%s\n' "$counterex"
    printf 'vc_proved_by_prover=%s\n' "$vc_by_prover"
    printf 'max_steps=%s\n' "${steps:-n/a}"
    printf 'wall_time=%s\n' "${wall:-n/a}"
    printf 'memory_kb=%s\n' "$(awk '/Maximum resident set size/ {print $NF}' "$gtime" 2>/dev/null || true)"
  } > "$RESULTS_DIR/$p.summary"

  msg "        proved=$proved  unproved=$unproved  counterexamples=$counterex" \
      " vc_by_$p=$vc_by_prover  max_steps=${steps:-n/a}  wall=${wall:-n/a}"
}

# ---------------------------------------------------------------------------
# Run every prover
# ---------------------------------------------------------------------------
declare -A LOGS=( )
declare -A TIMES=( )
for p in "${PROVERS_ARRAY[@]}"; do
  log="$RESULTS_DIR/$p.log"
  gtime="$RESULTS_DIR/$p.time"
  LOGS[$p]="$log"
  TIMES[$p]="$gtime"

  if [[ "$SUMMARIZE_ONLY" -eq 1 ]]; then
    if [[ -f "$log" ]]; then
      msg ""
      msg ">>> [${p}] summarizing existing log $log"
      accumulate_summary "$p" "$log" "$gtime"
    else
      msg ""
      msg ">>> [${p}] no log found, skipping"
    fi
    continue
  fi

  rm -rf "$OBJ_DIR"
  msg ""
  msg ">>> [${p}] cleaning $OBJ_DIR"

  path_extra="${PROVER_PATH[$p]:-}"
  if [[ -n "$path_extra" ]]; then
    run_path="$path_extra:$BASE_PATH"
  else
    run_path="$BASE_PATH"
  fi
  # If wrappers are enabled and one exists for this prover, use it instead of
  # the plain binary (it injects --get-steps / --show-steps).
  if [[ "$USE_WRAPPERS" -eq 1 ]] && [[ -x "$SCRIPT_DIR/wrappers/$p" ]]; then
    run_path="$SCRIPT_DIR/wrappers:$run_path"
    msg ">>> [${p}] using wrapper: $SCRIPT_DIR/wrappers/$p"
  fi

  if ! command -v gnatprove >/dev/null 2>&1 && [[ ! -x "$GNATPROVE" ]]; then
    msg "    warning: gnatprove not found, skipping $p"
    continue
  fi
  if [[ -n "$path_extra" ]] && ! PATH="$run_path" command -v "$p" >/dev/null 2>&1; then
    msg "    warning: '$p' binary not found in $path_extra, skipping $p"
    continue
  fi

  msg ">>> [${p}] using $(PATH="$run_path" "$GNATPROVE" --version 2>&1 | head -1)"

  timeout_args=()
  [[ "$PER_PROVER_TIMEOUT" -gt 0 ]] 2>/dev/null && timeout_args=(timeout "$PER_PROVER_TIMEOUT")

  msg ">>> [${p}] launching gnatprove (prover=$p, level=$LEVEL, jobs=$JOBS) ..."
  if command -v /usr/bin/time >/dev/null 2>&1; then
    PATH="$run_path" /usr/bin/time -v -o "$gtime" \
      "${timeout_args[@]}" \
      "$GNATPROVE" -P "$PROJECT_FILE" -U -j"$JOBS" --level="$LEVEL" --prover="$p" \
        --report=statistics --counterexamples="$COUNTEREXAMPLES" --timeout="$PROOF_TIMEOUT" --output=pretty > "$log" 2>&1
  else
    start=$(date +%s)
    PATH="$run_path" "${timeout_args[@]}" \
      "$GNATPROVE" -P "$PROJECT_FILE" -U -j"$JOBS" --level="$LEVEL" --prover="$p" \
        --report=statistics --counterexamples="$COUNTEREXAMPLES" --timeout="$PROOF_TIMEOUT" --output=pretty > "$log" 2>&1
    end=$(date +%s)
    printf 'Elapsed (wall clock) time (h:mm:ss or m:ss): %02d:%02d:%02d\n' \
      $(((end-start)/3600)) $((((end-start)%3600)/60)) $(((end-start)%60)) > "$gtime"
  fi
  rc=$?
  msg ">>> [${p}] done (exit $rc)"
  printf '%s\n' "$rc" > "$RESULTS_DIR/$p.exit"

  accumulate_summary "$p" "$log" "$gtime"
done

# ---------------------------------------------------------------------------
# Build the comparison summary
# ---------------------------------------------------------------------------
SUMMARY="$RESULTS_DIR/SUMMARY.md"

msg ""
msg "======================================================================"
msg " Results"
msg "======================================================================"

{
  printf '# Prover benchmark results\n\n'
  printf 'Project: `%s`  \n' "$PROJECT_FILE"
  printf 'Flags: `-U -j%s --level=%s --counterexamples=%s --report=statistics --timeout=%s`  \n' \
    "$JOBS" "$LEVEL" "$COUNTEREXAMPLES" "$PROOF_TIMEOUT"
  printf 'Per-VC proof timeout: %s s.  Per-prover wall-clock budget: %s s.\n\n' \
    "$PROOF_TIMEOUT" "$PER_PROVER_TIMEOUT"

  printf '| prover | checks proved | unproved | counterexamples | VC by prover | max steps | wall time |\n'
  printf '|---|---|---|---|---|---|---|\n'
  for p in "${PROVERS_ARRAY[@]}"; do
    [[ -f "$RESULTS_DIR/$p.summary" ]] || continue
    s="$RESULTS_DIR/$p.summary"
    printf '| %s | %s | %s | %s | %s | %s | %s |\n' \
      "$p" \
      "$(awk -F= '/^proved=/{print $2}' "$s")" \
      "$(awk -F= '/^unproved=/{print $2}' "$s")" \
      "$(awk -F= '/^counterexamples=/{print $2}' "$s")" \
      "$(awk -F= '/^vc_proved_by_prover=/{print $2}' "$s")" \
      "$(awk -F= '/^max_steps=/{print $2}' "$s")" \
      "$(awk -F= '/^wall_time=/{print $2}' "$s")"
  done
  printf '\n'
} > "$SUMMARY"

# Unproved-check matrix: every check that at least one prover failed.
{
  printf '## Unproved checks per prover\n\n'
  printf 'Each row is a check that at least one prover could not prove. '
  printf '`x` marks a prover that failed it.\n\n'
  printf '| check |'
  for p in "${PROVERS_ARRAY[@]}"; do printf ' %s |' "$p"; done
  printf '\n|'
  for p in "${PROVERS_ARRAY[@]}"; do printf '%s' '---|'; done
  printf '\n'
} >> "$SUMMARY"

declare -A ALL_UNPROVED=( )
for p in "${PROVERS_ARRAY[@]}"; do
  while IFS= read -r loc; do
    [[ -n "$loc" ]] && ALL_UNPROVED[$loc]=1
  done < <(extract_unproved "$RESULTS_DIR/$p.log" 2>/dev/null)
done

if [[ ${#ALL_UNPROVED[@]} -eq 0 ]]; then
  printf '| *(all checks proved by every prover)* |' >> "$SUMMARY"
  for p in "${PROVERS_ARRAY[@]}"; do printf ' ✓ |' >> "$SUMMARY"; done
  printf '\n' >> "$SUMMARY"
else
  for loc in $(printf '%s\n' "${!ALL_UNPROVED[@]}" | sort); do
    printf '| `%s` |' "$loc" >> "$SUMMARY"
    for p in "${PROVERS_ARRAY[@]}"; do
      if extract_unproved "$RESULTS_DIR/$p.log" 2>/dev/null | grep -qx "$loc"; then
        printf ' x |' >> "$SUMMARY"
      else
        printf ' ✓ |' >> "$SUMMARY"
      fi
    done
    printf '\n' >> "$SUMMARY"
  done
fi

printf '\n---\n\nGenerated by `benchmark.sh` on %s.\n' "$(date -u '+%Y-%m-%d %H:%M UTC')" >> "$SUMMARY"

cat "$SUMMARY"
msg ""
msg "Per-prover logs and summaries are in: $RESULTS_DIR"
msg "Full comparison written to:          $SUMMARY"
