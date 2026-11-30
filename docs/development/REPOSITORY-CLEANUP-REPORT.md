# Repository Cleanup Report

Date: 2026-11-30 · Repository: `NeonMC23/Serpantinum-Studio`

## 1. State before

| Ref | Head | Notes |
|---|---|---|
| `main` | `40e2ecd` | G1 audit only |
| `architecture/g2-design` | `9b30e73` | 17 commits, contained in implementation |
| `implementation/g3-v1` | `73ce219` | 25 commits, all product work |
| Tags | none | — |
| Releases | none | — |
| CI | failing | tool path and self-matching language check |

## 2. State after

| Ref | Head | Notes |
|---|---|---|
| `main` | `a75cd4c` then documentation commits | Consolidated product |
| Other branches | none | Integrated branches retired |
| Tags | none | — |
| Releases | none | Developer Preview only |

## 3. Operations performed

1. Verified `main` was an ancestor of both development branches (no merge conflicts possible).
2. Fast-forwarded `main` to `73ce219`.
3. Fixed CI: locate `qmllint`/`qmltestrunner` dynamically; exclude the workflow file from its own
   language check. Commits `6794504`, `a75cd4c`.
4. Pushed `main`; verified remote head.
5. Deleted `architecture/g2-design` and `implementation/g3-v1` locally and remotely after confirming
   containment. Former tips: `9b30e73`, `73ce219`.
6. Left the upstream fork and PR #642 untouched.

## 4. Artifacts and ignored files

- `dist/` is ignored; the tarball is reproducible via `scripts/build-tarball.sh`.
- No secrets, caches or temporary files are tracked.
- `refs/original` and old reflogs were removed in the earlier identity operation, not in this phase.

## 5. Identity

All reachable commits are authored and committed by `NeonMC23
<NeonMC23@users.noreply.github.com>`. Hooks remain active (`core.hooksPath=.githooks`). No rewrite
was performed in this phase.

## 6. Documentation added

- `docs/status/PROJECT-STATUS.md`
- `docs/audit/STUDIO-IMPLEMENTATION-AUDIT.md`
- `docs/audit/UPSTREAM-SERPANTINUM-AUDIT.md`
- `docs/audit/GITHUB-AND-REPOSITORY-AUDIT.md`
- `docs/product/PRODUCT-REQUIREMENTS.md`
- `docs/product/USER-EXPERIENCE-SPECIFICATION.md`
- `docs/product/VISUAL-DESIGN-SPECIFICATION.md`
- `docs/architecture/INTEGRATION-ARCHITECTURE.md`
- `docs/architecture/UPSTREAM-CONTRIBUTION-PLAN.md`
- `docs/roadmap/IMPLEMENTATION-ROADMAP.md`
- `docs/roadmap/OVERNIGHT-CAMPAIGN-SPECIFICATION.md`
- `docs/testing/QUALITY-AND-ACCEPTANCE-PLAN.md`
- this report

## 7. Deliberately preserved

- Complete G1/G2 audit and architecture evidence.
- Campaign log and identity rewrite record.
- Upstream provider patch and contribution notes.
- All test fixtures and user documentation.

## 8. Proposed but not executed

| Action | Reason |
|---|---|
| Repository description/topics | Metadata choice, not correctness |
| Branch protection | Owner policy |
| Delete GitHub orphaned objects | Platform-controlled |
| Archive G3 campaign log | Still useful provenance |

## 9. Verification commands

```sh
git log --oneline -10
git branch -a
git status -sb
gh api repos/NeonMC23/Serpantinum-Studio/branches --jq '.[].name'
gh run list --repo NeonMC23/Serpantinum-Studio --limit 3
```
