#!/usr/bin/env bash
# Replay this fork's commits on top of the latest upstream main. See FORK.md.
# Local only: it never pushes.
set -euo pipefail

UPSTREAM_URL="https://github.com/wishx127/pi-tokyo-night.git"

die() { echo "sync-upstream: $*" >&2; exit 1; }

cd "$(git rev-parse --show-toplevel)"
[ "$(git branch --show-current)" = "main" ] || die "switch to main first"
[ -z "$(git status --porcelain)" ] || die "commit or stash your changes first"

git remote get-url upstream >/dev/null 2>&1 || git remote add upstream "$UPSTREAM_URL"
# Remember conflict resolutions so the same conflict is only solved once.
git config rerere.enabled true
git fetch --no-tags upstream main
git fetch origin main
git merge-base --is-ancestor origin/main HEAD ||
  die "local main is missing commits from origin/main; update it first"

behind="$(git rev-list --count HEAD..upstream/main)"
if [ "$behind" -eq 0 ]; then
  echo "Already up to date with upstream."
  exit 0
fi

echo "$behind new upstream commit(s):"
git --no-pager log --oneline HEAD..upstream/main

backup="backup/main-$(date +%Y%m%d-%H%M%S)"
git branch "$backup"
echo "Previous main saved as $backup"

git rebase upstream/main || die "resolve the conflicts, run 'git rebase --continue', then
  npm ci && npm run check && git push --force-with-lease origin main
To give up instead: git rebase --abort"

npm ci
npm run check || die "checks failed; nothing was pushed. To undo: git reset --hard $backup"

echo
echo "Fork commits on top of upstream:"
git --no-pager log --oneline upstream/main..HEAD
echo
echo "To publish: git push --force-with-lease origin main"
