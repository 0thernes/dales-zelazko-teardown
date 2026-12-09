#!/usr/bin/env bash
# Axiom check of the replay log(s) and forbidden-token scan of our own Lean sources.
# Usage: bash scripts/check_axioms.sh [LOG ...]     (default LOG: evidence/replay.log, written by scripts/replay.sh)
#   A relative LOG is read from the folder this script was called from.
#
# Part 1, axiom reports. Every '#print axioms' report in every LOG must list only propext, Classical.choice and
#   Quot.sound. Lean may wrap a long list over several lines; the lines are joined up to the closing ']' that
#   follows "depends on axioms:". A list still open when the next report starts fails. "does not depend on any
#   axioms" passes. A LOG that is missing, that holds no report at all, or that holds a line with "error:" fails.
#   When the LOG names the Audit files it ran (lines such as `lake env lean Audit/Replay.lean`), the reported names
#   must be exactly those of the `#print axioms` lines of those files: one report each, none missing, none extra
#   (a report name may carry a namespace prefix that the `#print axioms` line leaves out).
# Part 2, forbidden tokens in our own Lean sources (lean/DZTeardown.lean, lean/DZTeardown/, lean/Audit/) and in
#   lean/lakefile.toml, which could set options for the whole library. Starting from the token list of the
#   forbidden-token heuristic in the owner's research playbook (section 1): sorry, sorryAx, admit, native_decide,
#   +native, implemented_by, [extern, the word `axiom` anywhere in code, and the constructs that can bypass the
#   kernel or run code at elaboration time: set_option (pretty-printer options `set_option pp.NAME VALUE` excepted,
#   since they change only how statements are printed), debug.skipKernelTC, unsafe, macro, syntax, elab, notation,
#   initialize, run_cmd, run_elab, run_meta and #eval.
#   Comments (-- to the end of the line, and nested /- -/ blocks, doc comments included) are removed first by a
#   simple scanner that does not parse string literals. Hits that remain fail the check. Hits that occur only
#   inside comments are printed as notes for a human to judge; they do not fail the check. A string literal that
#   contains "--" or "/-" makes the scanner treat the rest as a comment, so read the notes too.
# Exit status: 0 when both parts pass, 1 when either fails, 2 when the repository root cannot be entered.
# CI runs this script for information only; it never blocks a commit or a push.
set -u
CALLER_PWD="$PWD"
cd "$(dirname "$0")/.." || { echo "check_axioms: cannot enter the repository root" >&2; exit 2; }

# A relative LOG given on the command line names a file in the caller's folder; the default is the repository's.
if [ $# -gt 0 ]; then BASE="$CALLER_PWD"; else BASE="$PWD"; set -- evidence/replay.log; fi
fail=0

# expected_names LOG: the names in the `#print axioms` lines of the Audit files that LOG says it ran, one per line,
# with a leading `_root_.` removed; nothing when LOG names no Audit file. A named file that is missing gives a line
# that no report can match, so the check fails.
expected_names() {
  local f
  for f in $(tr -d '\r' < "$1" | grep -o 'lake env lean Audit/[A-Za-z0-9_]*\.lean' | sed 's/^lake env lean //' | LC_ALL=C sort -u); do
    if [ -f "lean/$f" ]; then
      tr -d '\r' < "lean/$f" | sed -n 's/^#print axioms[[:space:]]\{1,\}\([^[:space:]]*\).*/\1/p' | sed 's/^_root_\.//'
    else
      echo "(missing Audit file lean/$f)"
    fi
  done
}

# ---------- part 1: axiom reports ----------
for LOG in "$@"; do
  case "$LOG" in /*|[A-Za-z]:[\\/]*) FILE="$LOG" ;; *) FILE="$BASE/$LOG" ;; esac
  echo "== axiom reports in $LOG (allowed: propext, Classical.choice, Quot.sound)"
  if [ ! -f "$FILE" ]; then
    echo "FAIL  $LOG does not exist (run scripts/replay.sh first)"
    fail=1
    continue
  fi
  awk -v EXPECTED="$(expected_names "$FILE")" -v q="'" '
    # The declaration name of a report line, without the quotes Lean prints around it.
    function report_name(s,   i) {
      sub(/[ \t]*(depends on axioms:|does not depend on any axioms).*$/, "", s)
      # What remains ends with the quoted name; Lean may put "info:" or a position (Audit/X.lean:1:0:) before it.
      i = index(s, q)
      if (i > 0) s = substr(s, i + 1)
      if (substr(s, length(s), 1) == q) s = substr(s, 1, length(s) - 1)
      return s
    }
    # Match a reported name with the most specific expected name it equals or ends with (after a dot).
    function record_name(name,   i, best, bl, e) {
      if (n_expected == 0) return
      best = 0; bl = 0
      for (i = 1; i <= n_exp; i++) {
        e = exp_names[i]
        if (e == "") continue
        if (name == e || (length(name) > length(e) && substr(name, length(name) - length(e)) == "." e)) {
          if (length(e) > bl) { best = i; bl = length(e) }
        }
      }
      if (best == 0) { printf "FAIL  report for %s, which no #print axioms line of the Audit files named in the log asks for\n", name; bad++ }
      else seen[best]++
    }
    function finish_report(   name, list, n, parts, i, ax, extra) {
      reports++
      name = report_name(buf)
      record_name(name)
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
    BEGIN {
      allowed["propext"] = 1; allowed["Classical.choice"] = 1; allowed["Quot.sound"] = 1
      check_errors = 1
      n_exp = split(EXPECTED, exp_names, "\n")
      n_expected = 0
      for (i = 1; i <= n_exp; i++) if (exp_names[i] != "") n_expected++
      if (n_expected == 0) print "note  the log names no Audit file: the reported names are not compared with a list"
      else printf "expected reports (from the #print axioms lines of the Audit files named in the log): %d\n", n_expected
    }
    { sub(/\r$/, "") }
    check_errors && index($0, "error:") > 0 { printf "FAIL  error line: %s\n", $0; bad++; next }
    inlist && (/depends on axioms:/ || /does not depend on any axioms/) { printf "FAIL  unterminated axiom list (a new report starts): %s\n", buf; bad++; buf = ""; inlist = 0 }
    inlist {
      buf = buf " " $0
      if (index($0, "]") > 0) finish_report()
      next
    }
    /does not depend on any axioms/ {
      reports++
      record_name(report_name($0))
      line = $0
      sub(/^.*info:[ \t]*/, "", line)
      printf "ok    %s\n", line
      next
    }
    /depends on axioms:/ {
      buf = $0
      inlist = 1
      # Only a bracket after "depends on axioms:" closes the list: a name or path before it may hold one too.
      rest = $0
      sub(/^.*depends on axioms:/, "", rest)
      if (index(rest, "]") > 0) finish_report()
      next
    }
    END {
      if (inlist) { printf "FAIL  unterminated axiom list: %s\n", buf; bad++ }
      if (reports == 0) { print "FAIL  no #print axioms report found"; bad++ }
      if (n_expected > 0) {
        for (i = 1; i <= n_exp; i++) {
          if (exp_names[i] == "") continue
          if (!(i in seen)) { printf "FAIL  no report for %s, although an Audit file named in the log asks for one\n", exp_names[i]; bad++ }
          else if (seen[i] > 1) { printf "FAIL  %d reports for %s, which is asked for once\n", seen[i], exp_names[i]; bad++ }
        }
      }
      printf "reports checked: %d; failures: %d\n", reports, bad
      exit (bad > 0 ? 1 : 0)
    }
  ' "$FILE" || fail=1
done

# ---------- part 2: forbidden tokens in our own Lean sources ----------
echo "== forbidden tokens in our own Lean sources and lean/lakefile.toml"
SRC=()
[ -f lean/DZTeardown.lean ] && SRC+=("lean/DZTeardown.lean")
[ -f lean/lakefile.toml ] && SRC+=("lean/lakefile.toml")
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
    function forbidden(s,   t) {
      t = s
      # Pretty-printer options change only how statements are printed (the Audit files print binder types).
      gsub(PPOPT, " ", t)
      return (t ~ TOKEN) || (t ~ AXIOM)
    }
    BEGIN {
      # POSIX awk has no \b: the token must not be part of a longer Lean identifier.
      TOKEN = "(^|[^A-Za-z0-9_.'\''])(sorry|sorryAx|admit|native_decide)([^A-Za-z0-9_'\''!?]|$)|implemented_by|\\[extern|\\+native|(^|[^A-Za-z0-9_.'\''])(set_option|unsafe|macro|syntax|elab|notation|initialize|run_cmd|run_elab|run_meta)([^A-Za-z0-9_'\''!?]|$)|#eval|debug\\.skipKernelTC"
      # The word axiom anywhere in code (`#print axioms` does not match: the s follows).
      AXIOM = "(^|[^A-Za-z0-9_.'\''])axiom([ \t]|$)"
      PPOPT = "set_option[ \t]+pp\\.[A-Za-z0-9_.]+[ \t]+(true|false|[0-9]+)"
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
