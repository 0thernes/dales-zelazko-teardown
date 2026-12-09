#!/usr/bin/env bash
# Run from any directory in the existing Ubuntu WSL replay environment.
set -euo pipefail
evidence=$(cd "$(dirname "$0")" && pwd)
cd "$evidence/../lean"
cache=${DZ_MATHLIB:-"$HOME/dz-audit-20261208/mathlib"}
export PATH="$HOME/.elan/bin:$PATH"
export ELAN_TOOLCHAIN=$(<lean-toolchain)
export LEAN_NUM_THREADS=1
[[ "$(<"$cache/lean-toolchain")" == "$ELAN_TOOLCHAIN" ]]
bin=$(dirname "$(elan which lean)")
build="$evidence/positive-build"
mkdir -p "$build/DZTeardown"
module=DZTeardown/Dichotomy
src="$module.lean"
obj="$build/$module.olean"

# Use only this output directory and the existing native dependency cache.
paths=("$build" "$cache/.lake/build/lib/lean")
for lib in "$cache"/.lake/packages/*/.lake/build/lib/lean; do
  paths+=("$lib")
done
export LEAN_PATH=$(IFS=:; echo "${paths[*]}")
opts=(-j1 -DautoImplicit=false -DrelaxedAutoImplicit=false -DwarningAsError=true)
date -u '+UTC %FT%TZ'
"$bin/lean" --version
printf 'Mathlib cache %s\n' "$cache"
python3 -c 'import json; print("Workspace Mathlib pin", next(p["rev"] for p in json.load(open("lake-manifest.json"))["packages"] if p["name"] == "mathlib"))'
sha256sum lean-toolchain lake-manifest.json "$src" "$evidence/positive-axioms.lean" "$evidence/positive-replay.sh"
while read -r keyword name; do
  if [[ "$keyword" == import && "$name" == Mathlib.* ]]; then
    sha256sum "$cache/.lake/build/lib/lean/${name//./\/}.olean"
  fi
done < "$src"

set -x
"$bin/lean" "${opts[@]}" -o "$obj" "$src"
"$bin/leanchecker" -v DZTeardown.Dichotomy
"$bin/lean" "${opts[@]}" --stdin < "$evidence/positive-axioms.lean"
set +x
sha256sum "$obj"
echo 'PASS: source compilation, compiled-module kernel replay, and transitive axiom audit.'
