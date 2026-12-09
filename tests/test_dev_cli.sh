#!/usr/bin/env bash
# Negative tests of the public command boundaries (Build Standard B06). scripts/dev.sh must reject an unknown
# command, an unknown setup stack and a malformed release version with exit status 2 before doing anything,
# and scripts/check_axioms.sh must fail on a log that does not exist. Nothing is built or installed.
# The release cases run in a throwaway git repository in a temporary folder, with a copy of scripts/dev.sh: a release
# whose tag already exists, whose CHANGELOG has no section, or whose CHANGELOG heading still holds a TODO is rejected
# with exit status 2; a release whose push fails ends with exit status 1 (it used to end with 0).
# Usage: bash tests/test_dev_cli.sh
set -u
cd "$(dirname "$0")/.." || exit 2
FAILS=0
N=0
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT

expect() {  # NAME EXPECTED-EXIT PATTERN COMMAND...
  local name="$1" want="$2" pat="$3" out rc
  shift 3
  N=$((N + 1))
  out="$("$@" 2>&1)"; rc=$?
  if [ "$rc" -eq "$want" ] && printf '%s\n' "$out" | grep -q -- "$pat"; then
    echo "ok    $name (exit $rc)"
  else
    echo "FAIL  $name: exit $rc, expected $want and a line matching '$pat'"
    printf '%s\n' "$out" | tail -3
    FAILS=$((FAILS + 1))
  fi
}

expect "dev.sh rejects an unknown command" 2 "unknown command 'no-such-command'" \
  bash scripts/dev.sh no-such-command
expect "dev.sh rejects an unknown setup stack" 2 "unknown stack 'no-such-stack'" \
  bash scripts/dev.sh setup no-such-stack
expect "dev.sh rejects a malformed release version" 2 "usage: dev.sh release X.Y.Z" \
  bash scripts/dev.sh release 1.2
expect "check_axioms.sh fails on a log that does not exist" 1 "does not exist" \
  bash scripts/check_axioms.sh "evidence/no-such-log-$$.log"

# ---------- releases, in a throwaway repository ----------
R="$TMP/rel"
mkdir -p "$R/scripts" && cp scripts/dev.sh "$R/scripts/dev.sh" || exit 2
printf '0.0.1\n' > "$R/VERSION"
printf '%s\n' "# Changelog" "" "## [Unreleased]" "" "## [3.0.0] - TODO" "" "## [4.0.0] - 2026-12-09" > "$R/CHANGELOG.md"
{
  git -C "$R" init -q &&
  git -C "$R" config user.name "test_dev_cli" &&
  git -C "$R" config user.email "test_dev_cli@example.invalid" &&
  git -C "$R" config commit.gpgsign false &&
  git -C "$R" config tag.gpgsign false &&
  git -C "$R" add -A && git -C "$R" commit -q -m "throwaway repository of tests/test_dev_cli.sh" &&
  git -C "$R" tag -a v1.0.0 -m v1.0.0
} >/dev/null 2>&1 || { echo "test_dev_cli: cannot set up the throwaway repository"; exit 2; }

expect "dev.sh release rejects a tag that already exists" 2 "tag v1.0.0 already exists" \
  bash "$R/scripts/dev.sh" release 1.0.0
expect "dev.sh release rejects a version without a CHANGELOG section" 2 "has no '## \[2.0.0\]' section" \
  bash "$R/scripts/dev.sh" release 2.0.0
expect "dev.sh release rejects a CHANGELOG heading that holds a TODO" 2 "still holds a TODO" \
  bash "$R/scripts/dev.sh" release 3.0.0
git -C "$R" remote add origin "$TMP/no-such-remote.git" >/dev/null 2>&1
expect "dev.sh release ends with exit status 1 when the push fails" 1 "push failed" \
  bash "$R/scripts/dev.sh" release 4.0.0

if [ "$FAILS" -eq 0 ]; then
  echo "test_dev_cli: PASS ($N of $N cases)"
  exit 0
fi
echo "test_dev_cli: FAIL ($FAILS of $N cases failed)"
exit 1
