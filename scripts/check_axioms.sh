#!/usr/bin/env bash
# Axiom check of the replay log(s) and forbidden-token scan of our own Lean sources.
# Usage: bash scripts/check_axioms.sh [LOG ...]     (default LOG: evidence/replay.log, written by scripts/replay.sh)
#
# Part 1, axiom reports. Every '#print axioms' report in every LOG must list only propext, Classical.choice and
#   Quot.sound. Lean may wrap a long list over several lines; the lines are joined up to the closing ']'.
#   "does not depend on any axioms" passes. A LOG that is missing, or that holds no report at all, fails.
# Part 2, forbidden tokens in our own Lean sources (lean/DZTeardown.lean, lean/DZTeardown/, lean/Audit/), using the
#   token list of the forbidden-token heuristic in the owner's research playbook (section 1): sorry, admit,
#   native_decide, implemented_by, @[extern, and declarations that start with `axiom`.
#   Comments (-- to the end of the line, and nested /- -/ blocks, doc comments included) are removed first by a
#   simple scanner that does not parse string literals. Hits that remain fail the check. Hits that occur only
#   inside comments are printed as notes for a human to judge; they do not fail the check. A string literal that
#   contains "--" or "/-" makes the scanner treat the rest as a comment, so read the notes too.
# Exit status: 0 when both parts pass, 1 when either fails, 2 when the repository root cannot be entered.
# CI runs this script for information only; it never blocks a commit or a push.
set -u
cd "$(dirname "$0")/.." || { echo "check_axioms: cannot enter the repository root" >&2; exit 2; }

[ $# -gt 0 ] || set -- evidence/replay.log
fail=0

# ---------- part 1: axiom reports ----------
for LOG in "$@"; do
  echo "== axiom reports in $LOG (allowed: propext, Classical.choice, Quot.sound)"
  if [ ! -f "$LOG" ]; then
    echo "FAIL  $LOG does not exist (run scripts/replay.sh first)"
    fail=1
    continue
  fi
  awk '
    function finish_report(   name, list, n, parts, i, ax, extra) {
      reports++
      name = buf
      sub(/[ \t]*depends on axioms:.*$/, "", name)
      sub(/^.*info:[ \t]*/, "", name)
      list = buf
      sub(/^.*depends on axioms:[ \t]*\[/, "", list)
      sub(/\].*$/, "", list)
      n = split(list, parts, ",")
      extra = ""
      for (i = 1; i <= n; i++) {
        ax = parts[i]
        sub(/^[ \t]+/, "", ax)
        sub(/[ \t]+$/, "", ax)
        if (ax == "") continue
        if (!(ax in allowed)) extra = extra (extra == "" ? "" : ", ") ax
      }
      if (extra == "") printf "ok    %s: [%s]\n", name, list
      else { printf "FAIL  %s depends on unapproved axioms: %s\n", name, extra; bad++ }
      buf = ""
      inlist = 0
    }
    BEGIN { allowed["propext"] = 1; allowed["Classical.choice"] = 1; allowed["Quot.sound"] = 1 }
    { sub(/\r$/, "") }
    inlist {
      buf = buf " " $0
      if (index($0, "]") > 0) finish_report()
      next
    }
    /does not depend on any axioms/ {
      reports++
      line = $0
      sub(/^.*info:[ \t]*/, "", line)
      printf "ok    %s\n", line
      next
    }
    /depends on axioms:/ {
      buf = $0
      inlist = 1
      if (index($0, "]") > 0) finish_report()
      next
    }
    END {
      if (inlist) { printf "FAIL  unterminated axiom list: %s\n", buf; bad++ }
      if (reports == 0) { print "FAIL  no #print axioms report found"; bad++ }
      printf "reports checked: %d; failures: %d\n", reports, bad
      exit (bad > 0 ? 1 : 0)
    }
  ' "$LOG" || fail=1
done

# ---------- part 2: forbidden tokens in our own Lean sources ----------
echo "== forbidden tokens in our own Lean sources"
SRC=()
[ -f lean/DZTeardown.lean ] && SRC+=("lean/DZTeardown.lean")
while IFS= read -r f; do
  SRC+=("$f")
done < <(find lean/DZTeardown lean/Audit -type f -name '*.lean' 2>/dev/null | LC_ALL=C sort)

if [ ${#SRC[@]} -eq 0 ]; then
  echo "FAIL  no Lean sources found in lean/DZTeardown.lean, lean/DZTeardown/ or lean/Audit/"
  fail=1
else
  awk '
    # Remove Lean comments from one line. depth (nested /- -/ blocks) carries over between lines of a file.
    function strip(s,   out, i, n, c2) {
      out = ""
      n = length(s)
      i = 1
      while (i <= n) {
        c2 = substr(s, i, 2)
        if (depth > 0) {
          if (c2 == "/-") { depth++; i += 2; continue }
          if (c2 == "-/") { depth--; i += 2; continue }
          i++
          continue
        }
        if (c2 == "/-") { depth = 1; i += 2; continue }
        if (c2 == "--") break
        out = out substr(s, i, 1)
        i++
      }
      return out
    }
    function forbidden(s) { return (s ~ TOKEN) || (s ~ AXIOM) }
    BEGIN {
      # POSIX awk has no \b: the token must not be part of a longer Lean identifier.
      TOKEN = "(^|[^A-Za-z0-9_.'\''])(sorry|admit|native_decide)([^A-Za-z0-9_'\''!?]|$)|implemented_by|@\\[extern"
      AXIOM = "^[ \t]*(@\\[[^]]*\\][ \t]*)?((private|protected|noncomputable|unsafe|partial)[ \t]+)*axiom([ \t]|$)"
      code_hits = 0; comment_hits = 0
    }
    FNR == 1 { depth = 0 }
    {
      raw = $0
      sub(/\r$/, "", raw)
      code = strip(raw)
      if (forbidden(code)) { printf "FAIL  %s:%d: %s\n", FILENAME, FNR, raw; code_hits++ }
      else if (forbidden(raw)) { printf "note  %s:%d: (inside a comment, not counted) %s\n", FILENAME, FNR, raw; comment_hits++ }
    }
    END {
      printf "files scanned: %d; hits in code: %d; hits only inside comments: %d\n", ARGC - 1, code_hits, comment_hits
      exit (code_hits > 0 ? 1 : 0)
    }
  ' "${SRC[@]}" || fail=1
fi

if [ "$fail" -eq 0 ]; then echo "RESULT: PASS"; else echo "RESULT: FAIL"; fi
exit "$fail"
