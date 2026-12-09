#!/usr/bin/env bash
# Regression test for the choice of Python interpreter in scripts/dev.sh.
# Bug fixed on 2026-12-09 (CHANGELOG, Fixed): setup took the first working of python3 and python; on Windows
# python3 was a different installation without the pinned numpy, and pip began to build numpy from source into it.
# Fake interpreters in a temporary folder stand in for python3 and python; nothing real is installed or changed.
# Usage: bash tests/test_dev_python.sh      Exit status: 0 when every case passes, 1 otherwise.
set -u
cd "$(dirname "$0")/.." || exit 2
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
want="$(sed -n 's/^numpy==\([^ ;#]*\).*/\1/p' requirements.txt | head -n 1)"
[ -n "$want" ] || { echo "FAIL  requirements.txt pins no numpy version"; exit 1; }

make_fake() { # name, numpy version it reports
  cat > "$TMP/$1" <<EOF
#!/usr/bin/env bash
case "\$*" in
  *numpy*) echo "$2" ;;
  *sys.version_info*) exit 0 ;;
  *sys.version*) echo "3.0.0-fake" ;;
  *) echo "fake $1 \$*" ;;
esac
EOF
  chmod +x "$TMP/$1"
}

fail=0
check() { # label, interpreter expected, PYTHON value
  local got
  got="$(PATH="$TMP:$PATH" PYTHON="$3" bash scripts/dev.sh python-info 2>&1 | grep '^python=' | head -n 1)"
  if printf '%s\n' "$got" | grep -q "^python=$2 "; then echo "ok    $1: chose $2"
  else echo "FAIL  $1: expected $2, got: ${got:-no python= line}"; fail=1; fi
}

make_fake python3 "9.9.9"
make_fake python "$want"
check "python3 lacks the pinned numpy $want, python has it" python ""
make_fake python3 "$want"
check "both have the pinned numpy" python3 ""
make_fake python3 "9.9.9"
make_fake python "8.8.8"
check "neither has it: the first working interpreter" python3 ""
make_fake python "$want"
check "PYTHON overrides the choice" python3 "python3"

if [ "$fail" -eq 0 ]; then echo "test_dev_python: PASS"; else echo "test_dev_python: FAIL"; fi
exit "$fail"
