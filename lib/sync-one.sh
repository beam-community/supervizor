#!/usr/bin/env bash
# Sync one repo: ensure a bare cache clone, fetch it, and ensure this checkout's worktree.
# Usage: lib/sync-one.sh <org/name> <default-branch>   (SUPERVIZOR_NO_FETCH=1 skips fetch)
# Prints one status line. Exit 1 on failure.
set -uo pipefail
. "$(dirname "$0")/common.sh"

slug="$1" branch="$2"
cache="$CACHE_DIR/$slug.git"
wt="$REPOS_DIR/$slug"
base="origin/$branch"

report() { printf '%-45s %s\n' "$slug" "$*"; }
fail() { report "FAILED: $*"; exit 1; }

# git fetch into a cache another session is also fetching can hit ref locks: retry.
fetch_cache() {
  local i
  for i in 1 2 3; do
    git -C "$cache" fetch --quiet --prune --tags origin 2>/dev/null && return 0
    sleep "$i"
  done
  git -C "$cache" fetch --quiet --prune --tags origin
}

# 1. Cache: a bare repo whose branches live under refs/remotes/origin/*, so no
#    local branch is ever "checked out" by the cache itself.
if [ ! -d "$cache" ]; then
  mkdir -p "$(dirname "$cache")"
  tmp="$cache.tmp.$$"
  git init --quiet --bare "$tmp" \
    && git -C "$tmp" remote add origin "$(clone_url "$slug")" \
    && git -C "$tmp" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*' \
    && git -C "$tmp" fetch --quiet --prune --tags origin \
    || { rm -rf "$tmp"; fail "could not clone $(clone_url "$slug")"; }
  # Another session may have created it meanwhile; keep theirs.
  if [ -d "$cache" ]; then rm -rf "$tmp"; else mv "$tmp" "$cache" 2>/dev/null || rm -rf "$tmp"; fi
  [ -d "$cache" ] || fail "cache missing after clone"
elif [ -z "${SUPERVIZOR_NO_FETCH:-}" ]; then
  fetch_cache || fail "fetch failed"
fi

git -C "$cache" rev-parse --verify --quiet "$base" >/dev/null || fail "$base not found (wrong default branch in manifest?)"
git -C "$cache" worktree prune

# 2. Worktree for this checkout of supervizor. New worktrees start detached at
#    origin/<default>, so any number of sessions can coexist.
if [ ! -e "$wt/.git" ]; then
  if [ -d "$wt" ] && [ -n "$(ls -A "$wt" 2>/dev/null)" ]; then
    fail "$wt exists and is not a worktree; move it aside"
  fi
  mkdir -p "$(dirname "$wt")"
  git -C "$cache" worktree add --quiet --detach "$wt" "$base" 2>/dev/null || fail "worktree add failed"
  report "created at $base ($(git -C "$wt" rev-parse --short HEAD))"
  exit 0
fi

# 3. Existing worktree: fast-forward only when it is detached, clean and behind.
cur_branch="$(git -C "$wt" symbolic-ref --quiet --short HEAD 2>/dev/null || true)"
if [ -n "$cur_branch" ]; then
  report "on branch $cur_branch (left alone)"
  exit 0
fi
if [ -n "$(git -C "$wt" status --porcelain 2>/dev/null)" ]; then
  report "detached with local changes (left alone)"
  exit 0
fi
head="$(git -C "$wt" rev-parse HEAD)"
target="$(git -C "$wt" rev-parse "$base")"
if [ "$head" = "$target" ]; then
  report "up to date"
elif git -C "$wt" merge-base --is-ancestor "$head" "$target"; then
  git -C "$wt" checkout --quiet --detach "$base" || fail "checkout failed"
  report "updated to $base ($(git -C "$wt" rev-parse --short HEAD))"
else
  report "detached at an unpushed commit (left alone)"
fi
