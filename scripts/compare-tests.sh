#!/usr/bin/env bash
# Run a repo's test suite on the current checkout and on a clean baseline worktree, then compare failures.
#
# Usage: compare-tests.sh <repo-dir> [test command] [scratch-dir]
#   test command defaults to "npm test"; scratch-dir defaults to $TMPDIR.
#   BASE_REF overrides the baseline (default: origin's default branch, else origin/main, else origin/master).
#   TEST_TIMEOUT_S caps each run (default 600). Env vars such as database URLs are inherited by both runs.
#
# Understands node:test, jest, mocha, vitest, pytest and go test summaries.
set -uo pipefail

REPO=$(cd "${1:?repo dir required}" && pwd)
CMD=${2:-npm test}
SCRATCH=${3:-${TMPDIR:-/tmp}}
LIMIT=${TEST_TIMEOUT_S:-600}
NAME=$(basename "$REPO")
WT="$SCRATCH/${NAME}-baseline-$$"
OUT="$SCRATCH/${NAME}-compare-$$"
mkdir -p "$OUT"

git -C "$REPO" fetch -q origin 2>/dev/null || echo "warning: fetch failed, using local refs" >&2

BASE=${BASE_REF:-}
if [ -z "$BASE" ]; then
  BASE=$(git -C "$REPO" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)
  if [ -z "$BASE" ]; then
    for b in origin/main origin/master; do
      git -C "$REPO" rev-parse -q --verify "$b" >/dev/null 2>&1 && { BASE=$b; break; }
    done
  fi
fi
[ -n "$BASE" ] || { echo "no baseline ref found; set BASE_REF" >&2; exit 1; }

submodule_paths() {
  [ -f "$REPO/.gitmodules" ] && git -C "$REPO" config -f .gitmodules --get-regexp 'submodule\..*\.path' | awk '{print $2}'
}

cleanup() {
  for d in node_modules .venv venv; do [ -L "$WT/$d" ] && rm -f "$WT/$d"; done
  submodule_paths | while read -r p; do [ -L "$WT/$p" ] && rm -f "$WT/$p"; done
  git -C "$REPO" worktree remove --force "$WT" >/dev/null 2>&1 || true
}
trap cleanup EXIT

git -C "$REPO" worktree add -q --detach "$WT" "$BASE" || exit 1

for d in node_modules .venv venv; do
  [ -d "$REPO/$d" ] && ln -sfn "$REPO/$d" "$WT/$d"
done
submodule_paths | while read -r p; do
  rm -rf "${WT:?}/$p" && ln -sfn "$REPO/$p" "$WT/$p"
done

summarise() {
  grep -E '^ℹ (tests|pass|fail)|^✖ |^(Tests|Test Suites|Test Files):|^ ?FAIL |^  [0-9]+ (passing|failing)|^(FAILED|ERROR) |^=+ .*(passed|failed|error)|^--- FAIL: |^(ok|FAIL)[[:space:]]' "$1" \
    | sed -E 's/ \([0-9.]+ ?m?s\)//; s/[[:space:]]+[0-9.]+m?s$//; s/ in [0-9.]+s( \([0-9:]+\))? =+$/ =/; s/\x1b\[[0-9;]*m//g' \
    | sort -u
}

failures() {
  grep -E '^(✖|FAIL|FAILED|ERROR| FAIL|--- FAIL)' "$1" || true
}

run() {
  (cd "$1" && perl -e "alarm $LIMIT; exec @ARGV" bash -c "$CMD" > "$OUT/$2.log" 2>&1)
  echo $? > "$OUT/$2.exit"
  summarise "$OUT/$2.log" > "$OUT/$2.sum"
}

echo "== baseline $BASE ($WT)"; run "$WT" base
echo "== current checkout ($REPO @ $(git -C "$REPO" rev-parse --abbrev-ref HEAD))"; run "$REPO" branch

echo; echo "---- baseline (exit $(cat "$OUT/base.exit"))"; cat "$OUT/base.sum"
echo; echo "---- branch (exit $(cat "$OUT/branch.exit"))"; cat "$OUT/branch.sum"
echo; echo "---- failures only on branch (regressions to investigate)"
comm -13 <(failures "$OUT/base.sum") <(failures "$OUT/branch.sum")
echo "---- failures only on baseline (fixed or removed)"
comm -23 <(failures "$OUT/base.sum") <(failures "$OUT/branch.sum")
echo; echo "full logs: $OUT/{base,branch}.log (exit 142 = hit the ${LIMIT}s limit)"
