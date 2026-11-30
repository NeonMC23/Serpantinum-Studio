# GitHub and Repository Audit

Date: 2026-11-30

## 1. Before consolidation

| Ref | Head | State |
|---|---|---|
| `main` | `40e2ecd` | G1 audit only |
| `architecture/g2-design` | `9b30e73` | 17 commits, contained in implementation |
| `implementation/g3-v1` | `73ce219` | 25 commits, all Studio work |
| Tags | none | — |
| Studio PRs | none | — |
| Releases | none | — |
| CI | failing | `qmllint` missing; language check matched its own workflow |

`main` was a strict ancestor of both branches, so consolidation was a fast-forward, not a merge commit.

## 2. Consolidation

- `main` fast-forwarded to `73ce219`, then two CI fixes were committed (`6794504`, `a75cd4c`).
- Local and remote `main` verified identical after push.
- No force-push, no history rewrite, no merge conflict.

## 3. Branch retirement

| Branch | Former tip | Disposition | Reason |
|---|---|---|---|
| `architecture/g2-design` | `9b30e73` | Deleted local + remote | Fully contained in `main` |
| `implementation/g3-v1` | `73ce219` | Deleted local + remote | Fully contained in `main` |

Deletion was performed with `git push origin --delete`, not force-push. The upstream fork branch
`studio/pr-1-guide-provider` in `NeonMC23/serpantinum` was **not** touched.

## 4. Repository metadata

| Field | Value |
|---|---|
| Visibility | Public |
| Default branch | `main` |
| Description | empty (proposed: "Appearance customization extension for the Serpantinum bar") |
| Topics | none |
| Issues | enabled |
| Wiki | enabled |
| Releases | none |
| Tags | none |

## 5. CI

The workflow failed for two reasons: Ubuntu did not expose `qmllint` on `PATH`, and the English-only
grep matched the accented regex inside `.github/workflows/ci.yml`. Both were fixed by resolving Qt
tools dynamically and excluding the workflow file from its own check. The final run status is recorded
in the final report.

## 6. Identity

- All 25 commits on `main` are authored and committed by `NeonMC23
  <NeonMC23@users.noreply.github.com>`.
- Hooks `.githooks/pre-commit` and `.githooks/pre-push` are active via `core.hooksPath`.
- The previous rewrite record is `docs/development/IDENTITY-REWRITE.md`.

## 7. Cleanup performed

- Deleted the two fully integrated development branches.
- No release assets or tags to remove.
- No stale PRs in the Studio repository.
- Build output (`dist/`) is ignored and not tracked.
- Documentation remains; nothing authoritative was deleted.

## 8. Proposed, not executed

| Action | Reason withheld |
|---|---|
| Add repository description/topics | Metadata change, not required for correctness |
| Disable wiki | Governance choice |
| Branch protection on `main` | Requires owner policy decision |
| Delete orphaned GitHub objects | Platform-controlled; not safely forceable |
