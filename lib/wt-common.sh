# shellcheck shell=bash

wt_die() {
  printf 'wt: %s\n' "$*" >&2
  exit 1
}

wt_note() {
  printf '%s\n' "$*"
}

wt_validate_name() {
  local name=$1
  [ -n "$name" ] || return 1
  [ "${#name}" -le 64 ] || return 1
  case "$name" in
    .|..|*/*|*..*|*[!A-Za-z0-9._-]*) return 1 ;;
  esac
  return 0
}

wt_repo_root() {
  git rev-parse --show-toplevel 2>/dev/null || wt_die 'not a git repository'
}

wt_worktree_root() {
  local repo=$1 root=${WT_ROOT:-}
  if [ -z "$root" ]; then
    printf '%s\n' "$repo/.worktrees"
  elif [ "${root#/}" != "$root" ]; then
    printf '%s\n' "${root%/}"
  else
    printf '%s\n' "$repo/${root%/}"
  fi
}

wt_branch_for() {
  printf 'wt/%s\n' "$1"
}

wt_path_for() {
  local root=$1 name=$2
  printf '%s/%s\n' "${root%/}" "$name"
}

wt_branch_exists() {
  git show-ref --verify --quiet "refs/heads/$1"
}

wt_worktree_exists() {
  git worktree list --porcelain | grep -Fx "worktree $1" >/dev/null 2>&1
}
