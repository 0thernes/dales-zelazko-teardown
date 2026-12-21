#!/usr/bin/env bash
# Source this helper. The runner must return 1 and end with its own failure report.
# A matching report means that the named test failed, not that it diagnosed a unique cause.
expected_failure() {
  local test="$1" arg="$2" status="$3" out="$4" last
  [ "$status" -eq 1 ] && [ -s "$out" ] || return 1
  last=$(tail -n 1 "$out") || return 1
  last=${last%$'\r'}
  case "$test" in
    t_py)              [[ $last == "ASSERTION FAILED $arg" ]] ;;
    t_replay)          [[ $last == "test_replay: FAIL ("*")" ]] ;;
    t_negative)        [[ $last == "NEGATIVE TESTS: FAIL ("*")" ]] ;;
    t_python_choice)   [[ $last == "test_dev_python: FAIL" ]] ;;
    t_lake_order)      [[ $last == "test_dev_lake_order: FAIL ("*")" ]] ;;
    t_statements)      [[ $last == "test_statements: FAIL ("*")" ]] ;;
    t_cli)             [[ $last == "test_dev_cli: FAIL ("*")" ]] ;;
    t_determinism)
      [[ $last == "test_determinism: FAIL" ]] &&
        grep -q '^FAIL  the two runs printed different output:' "$out" &&
        ! grep -q '^FAIL  run .* exited nonzero' "$out" ;;
    *) return 1 ;;
  esac
}
