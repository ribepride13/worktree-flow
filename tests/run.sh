#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

expect_fail() {
  if "$@" >/dev/null 2>&1; then
    fail "expected failure: $*"
  fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

repo=$tmp/repo
git init -q "$repo"
git -C "$repo" -c user.name=Tester -c user.email=tester commit --allow-empty -m init >/dev/null

run_new() {
  (cd "$repo" && bash "$ROOT/bin/wt-new" "$@")
}

run_rm() {
  (cd "$repo" && bash "$ROOT/bin/wt-rm" "$@")
}

path_a=$(run_new exp-a)
[ -d "$path_a" ] || fail 'worktree directory missing'
git -C "$repo" show-ref --verify --quiet refs/heads/wt/exp-a || fail 'branch missing'

expect_fail run_new exp-a
expect_fail run_new ../escape
expect_fail run_new 'bad name'

run_rm exp-a
[ ! -e "$path_a" ] || fail 'worktree directory still present'
if git -C "$repo" show-ref --verify --quiet refs/heads/wt/exp-a; then
  fail 'merged branch was not deleted'
fi

custom=$tmp/custom
path_b=$(cd "$repo" && WT_ROOT="$custom" bash "$ROOT/bin/wt-new" exp-b)
[ -d "$custom/exp-b" ] || fail 'custom root not used'
[ "$path_b" = "$custom/exp-b" ] || fail 'custom path not reported'

(cd "$repo" && WT_ROOT="$custom" bash "$ROOT/bin/wt-rm" -k exp-b)
[ ! -e "$custom/exp-b" ] || fail 'custom worktree still present'
git -C "$repo" show-ref --verify --quiet refs/heads/wt/exp-b || fail 'kept branch missing'

printf 'ok: worktree flow smoke tests\n'
