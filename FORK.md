# About this fork

This is a fork of [wishx127/pi-tokyo-night](https://github.com/wishx127/pi-tokyo-night).
`main` is always upstream's `main` plus a few commits on top. To list them:

```sh
git log --oneline upstream/main..main
```

## What the fork adds

| Change | Why | Drop it when |
| --- | --- | --- |
| Status row for other extensions (`ui/extension-statuses.ts`) | Upstream replaces Pi's footer with an empty one, which hides everything other extensions set through `ctx.ui.setStatus`. | Upstream shows those statuses |
| npm 12 support in `scripts/package-contract.mjs` | npm 12 changed the `npm pack --json` output, so upstream's `npm run check` fails on it. | Upstream reads the new format |
| `scripts/sync-upstream.sh` and this file | Keeping the fork current. | The fork is retired |

If the first two are gone, use upstream's npm package and retire the fork.

## Taking upstream updates

```sh
git switch main
./scripts/sync-upstream.sh
git push --force-with-lease origin main
```

The script saves the old `main` as a local `backup/main-*` branch, rebases the
fork's commits onto upstream, and runs the checks. It never pushes.

- Rebase; do not merge upstream or use GitHub's "Sync fork" button. Both add
  merge commits, or offer to discard the fork's commits.
- On another machine, pick up a rewritten `main` with
  `git fetch origin && git reset --hard origin/main`, once you have no unpushed work there.

## Keeping updates painless

- Put fork code in new files, and touch upstream files only to hook it in.
- Keep one commit per change. Amend it rather than adding follow-up fixes.
- Leave the package version to upstream.
