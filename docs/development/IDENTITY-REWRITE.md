# Commit Identity Rewrite — Audit Record

Date: 2026-11-30 · Repository: `NeonMC23/Serpantinum-Studio` · Authorization: explicit owner request.

## Scope

All 23 reachable commits carried `OpenCode <opencode@users.noreply.github.com>` as both author and
committer. All three branches were rewritten. No tags existed. Upstream PR #642 was not touched.

| Branch | Old head | New head | Commits rewritten |
|---|---|---|---|
| `main` | `a3dae93` | `40e2ecd` | 1 |
| `architecture/g2-design` | `de5a120` | `9b30e73` | 17 |
| `implementation/g3-v1` | `6da53c5` | `66a0bf3` then `43bb96d` after the identity-policy commit | 23 + 1 new |

## Method

1. Repository-local identity set to `NeonMC23 <NeonMC23@users.noreply.github.com>`.
2. Backup bundle written outside the repository.
3. `git filter-branch --env-filter` rewrote author and committer **only when either contained the tool
   identity**; messages, trees, parents and timestamps were preserved.
4. `refs/original`, reflogs and unreachable objects were purged locally.
5. Branches were published with per-ref `--force-with-lease` against the exact old heads.
6. Hooks and contributor instructions added; the policy commit is `43bb96d`.

## Commit mapping

| Old | New | Subject |
|---|---|---|
| `a3dae935` | `40e2ecda` | docs: add G1 upstream audit (v2.6.0) |
| `1d59f14d` | `25a15061` | docs: add architecture overview and integration model |
| `ac66fc7f` | `75c24943` | docs: define palette resolver and preview isolation contracts |
| `c991d03b` | `168fb170` | docs: specify theme envelope and validation schema |
| `98fd5a85` | `22abc814` | docs: define snapshot, apply and rollback transactions |
| `4fc1b308` | `e746a267` | docs: document capability detection and compatibility model |
| `159f7f25` | `6439b763` | docs: evaluate runtime technology choices |
| `80e6ae3c` | `0adf0da1` | docs: define packaging, upgrades and integration durability |
| `e878eddd` | `148f7c92` | docs: assess v1-lite fallback and integration policy |
| `1a764b9b` | `19786f9b` | docs: document security threat model and testing strategy |
| `d876771d` | `567338b6` | docs: complete requirements traceability and consistency review |
| `12d8dc92` | `03e4e3d3` | docs: approve g2 architecture decisions |
| `005c8ce8` | `d238fa5f` | docs: clarify preview capabilities and dependencies |
| `0e3467ca` | `31aa7390` | docs: reconcile palette contract and release requirements |
| `0530fda7` | `ce80624b` | docs: finalize g2 review report |
| `f0357527` | `482d157b` | docs: add g3 implementation plan |
| `de5a120b` | `9b30e734` | docs: enforce English-only project language policy |
| `0ba6beea` | `de467f7d` | feat: implement core validation, capabilities and transaction primitives |
| `13393b1a` | `ea5011ef` | feat: add Studio page, preview host and verified apply/revert flow |
| `d5285721` | `0266e199` | feat: add crash recovery, doctor, installer and packaging |
| `802984bb` | `b8ea424d` | docs: record upstream contribution status |
| `c80622ce` | `3ea05429` | test: keep language check free of literal accented characters |
| `6da53c58` | `66a0bf3c` | feat: complete theme library and release tarball |

## Verification

- `git log --all` reports only `NeonMC23 <NeonMC23@users.noreply.github.com>` for author and committer.
- The GitHub API reports the same identity for the head of every branch.
- Local and remote heads match after `fetch --prune`.
- PR #642 remains open, head `c723512`, authored by `NeonMC23`; untouched.
- Working tree clean; no tags or extra refs.

## Residual limitation

GitHub may keep orphaned commits addressable by their old SHA until its internal garbage collection
runs. The old SHAs are no longer reachable from any branch, but they are not guaranteed to disappear
immediately. GitHub caches, notification links and external clones may also retain the previous
identity. Rewriting a fork cannot remove those copies.

A pre-rewrite backup bundle was kept outside the repository for recovery during the operation.
