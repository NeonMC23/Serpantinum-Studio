# G2 Finalization Review

Date: 2026-11-30 · Scope: G2 finalization (decisions, preview dependency, palette contract, commit
count) · Result: **pass with corrections**

This review supersedes `CONSISTENCY-REVIEW.md` for final status; the earlier document remains as the
design-phase record.

## 1. Review points resolved

### 1.1 Preview behaviour without PR-3

Recorded in `PREVIEW-AND-STATE-CONTRACT.md` §9 and ADR-003.

| Question | Resolution |
|---|---|
| What works with PR-1 + PR-2? | Page, module list, capability gating, base-state rendering of real faces, candidate colours via `paletteOverride`, live or upstream demo data |
| What requires PR-3? | Every selectable scenario, deterministic data, state validation, isolation from live reads for covered fields |
| What is unavailable/degraded? | Scenario selector disabled; no muted/charging/disconnected/caps/low-disk/playback states; hover/active not rendered (swatch only unless PR-3 adds a presentation flag); weather/tray live-only |
| How is it communicated? | Live/demo badges, disabled control with reason, compatibility report `previewState: absent`, developer-preview banner |
| Why not a full user preview? | PRV-3 would be falsely claimed; state-dependent defects invisible; screenshots would misrepresent the product |

No document now describes preview as fully functional without PR-3.

### 1.2 Palette colour contract

Verified against the pinned v2.6.0 checkout:

- `ThemeBackend.applyColorObject` reads exactly **22** names.
- `ThemeEditor.colorKeys` exposes **26**; `lavender`, `sky`, `flamingo`, `rosewater` are never read by
  the runtime and produce no effect.
- The Studio schema accepts exactly the 22 applied names; the four editor-only names are rejected with
  a stated reason.
- Set equality between schema and runtime was checked programmatically (22 = 22, no extras).
- The resolver uses these names only as fallbacks; it adds none.

Recorded in `THEME-FORMAT.md` §3.1, ADR-004 §3.1, `CONFIGURATION-OWNERSHIP.md` §2, and the schema
`description`.

### 1.3 Commit count

Git history confirms **10 G2 commits** (`1d59f14`…`d876771`), not nine. The correction is recorded in
`G2-COMPLETION.md` §1. History was not rewritten.

## 2. Additional issues found and fixed

| # | Issue | Fix |
|---|---|---|
| 1 | `ADR-INDEX.md` described precedence as `theme → group → module → state`, ambiguous and opposite to ADR-002 | Rewritten as `state > module > group > theme` |
| 2 | ADR table rows lost a column during editing | Rebuilt the table with a consistent six-column schema |
| 3 | Approved decisions were still marked `Proposed` | All eight ADRs set to `Accepted` with an explicit approval basis |
| 4 | Q4 "AUR + tarball" could be read as a system-wide install | Clarified: package files plus a separate per-user registration step |
| 5 | Outcome wording in one historical table implied an impossible state | Re-checked; only the consistency record mentions it, as history |

## 3. Mandatory consistency checklist

| Check | Result |
|---|---|
| Architecture, ADRs, requirements and schema agree | Pass |
| PR-1/PR-2/PR-3 dependencies explicit | Pass (ADR-001/002/003, compatibility matrix, traceability) |
| PRV-3 conditional on PR-3 | Pass (three documents) |
| No automatic patching presented as public mechanism | Pass (ADR-008 §3.7, V1-LITE §4, PACKAGING) |
| Public V1 requires PR-1 + PR-2 | Pass (DECISIONS, V1-LITE, README, ADR-008) |
| Palette limitations consistent | Pass (22 applied, 4 rejected, resolver fallback) |
| Preview isolation not overstated | Pass (§9 disclosure, "structural, asserted by tests") |
| `written` / `applied` / `reloaded` / `verified` distinct | Pass (TRANSACTION §1, ADR-005 §3.3) |
| 10-snapshot retention consistent | Pass (ADR-005, TRANSACTION, README) |
| Unknown versions read-only | Pass (ADR-006, COMPATIBILITY, TESTING) |
| No document implies implementation started | Pass (README header, DECISIONS §4) |

## 4. Validation executed

| Check | Method | Result |
|---|---|---|
| Schema JSON validity | `json.load` | Pass |
| Palette set equality | Python comparison against upstream source | Pass |
| Internal links | Relative link resolver over all Markdown | Pass (0 broken) |
| JSON in docs | All fenced JSON examples parsed manually where complete | Pass |
| Stale terms | Search for superseded version-field names, palette counts, and impossible runtime states | Only historical review mentions remain |

## 5. Remaining accepted limitations

1. Palette-accurate preview environments require PR-2.
2. Hover/active rendering in preview is an open PR-3 design item.
3. Guide search indexing is unmeasured (Q6).
4. Public release is blocked until PR-1/PR-2 are in a released shell.
5. The `bar.moduleStyles` name is provisional pending upstream review.

## 6. Verdict

G2 documentation is finalized, internally consistent, and accurately records approvals and
dependencies. Implementation remains **not authorized**.
