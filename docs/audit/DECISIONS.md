# Decision Log

Project: Serpantinum Studio · Language: English · Owner: project owner

## G1 decisions — 2026-11-29

### D-001 — Accept the three-PR upstream package (amends D2)

**Decision.** Studio will pursue the "Appearance extension points" package described in
`07-integration-proposal.md`, split into three independently reviewable upstream pull requests:

| PR | Scope |
|---|---|
| PR-1 | Guide tab provider (`~/.config/serpantinum/guide-tabs.json`, validated, local files only) |
| PR-2 | Per-module palette resolver in `BarFaceBase` + routing in faces + effective `groupColors` |
| PR-3 | Preview state contract (`previewState`) replacing hardcoded `isPreview` values |

**Supersedes.** Decision D2 in the approved specification ("one small, reviewed upstream patch").
Evidence F1 in `README.md` and `04-capability-matrix.md` shows the required capability is a medium
feature (~300–450 lines across ~35 files), not a one-line registration.

**Unchanged.** The conditions of specification §3.2 remain in force: narrow scope, no unrelated
changes, documented, proposed upstream, explicit approval before submission, no silent patching of
the installed tree, no fragile runtime injection.

**Product consequence.** V1 scope is unchanged. Timeline now depends on upstream review; the
fallback if upstream declines remains open (see Open items).

### D-002 — Treat the installed prototype as the PR-2 seed

**Decision.** The uncommitted local changes in the installed tree (`BarFaceBase.moduleColor`,
`KbFace` colour hook) are accepted as a prototype of PR-2 and will be formalised upstream rather than
reverted.

**Constraints.**

1. Normative evidence remains the pristine `v2.6.0` clone; the installed tree stays marked
   **non-vanilla** in all audit and test documentation.
2. Compatibility and regression tests must run against a clean reference build, not the patched
   environment.
3. Submitting the actual upstream PR requires a separate, explicit go-ahead (fork, branch, PR body,
   review). Approving the direction is not approving the submission.
4. The orphan `settings.json` keys (`moduleColors`, `groupColors`) remain user data; Studio must not
   assume they exist and must never write them without applying the capability check.

**Follow-up for G2.** Define the exact role vocabulary (`background`, `text`, `accent`, `hover`,
`active`, `border`), the precedence rule (`module > group > theme`), and the fallback/contrast
behaviour before PR-2 is drafted.

## Open items

| ID | Item | Needed by |
|---|---|---|
| G1-D4a | Fallback if upstream declines or stalls: V1-lite vs delay | Before G2 exit |
| G1-D4b | Installer-managed patch policy if PR-1 is not merged by release time | G2 (packaging ADR) |

## Pending specification edits (for V1.1 of the PRS)

- §3.2 / D2: replace "one small patch" with the approved three-PR package, referencing this log.
- §17.2: extend the separation model to "Studio repo / three reviewed upstream PRs / Studio runtime files".
- §2: note that the installed environment may be non-vanilla and is never a compatibility baseline.
