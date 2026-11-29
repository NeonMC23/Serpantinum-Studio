# G1 — Official Upstream Audit

| Field | Value |
|---|---|
| Gate | G1 (read-only upstream audit) |
| Date | 2026-11-29 |
| Auditor | OpenCode |
| Specification | Product Requirements Specification V1.0 (G0 approved) |
| Reference revision | `ilyamiro/serpantinum` @ `v2.6.0` (`2f62c88c6ba217d11f3891b0246c9f0a1fe79d89`) |
| Result | **Pass** — evidence complete; the scope-level blocker (F1) was resolved by D-001 on 2026-11-29 (see `DECISIONS.md`) |

## Sources

| # | Source | Path | State |
|---|---|---|---|
| S1 | Official upstream, pristine clone | `/tmp/opencode/serpantinum-upstream` | Read-only reference, tag `v2.6.0` |
| S2 | Installer checkout (same revision) | `~/.cache/serpantinum-installer` | Clean tree + 2 untracked installer logs |
| S3 | Installed environment | `~/.local/share/serpantinum/src` | Deployed copy, **locally modified** (see `01-upstream-reference.md`) |

Nothing in S1–S3 was modified during this audit. The only writes were the creation of this
documentation set.

## Method

1. Identify the official repository and pin an exact revision; verify it against `git ls-remote`.
2. Clone that revision to a scratch path and treat it as the only normative source.
3. Trace symbols, not heuristics: tab registry → loader → page contract; registry → face → colors;
   config write path → reload path.
4. Diff the installed tree against the pinned revision to separate upstream behaviour from local drift.
5. Record only what is visible in code, with file paths and symbols as evidence.

## Evidence levels

- **[V]** Verified in the official v2.6.0 clone.
- **[O]** Observed in the installed environment only (not upstream, may be local drift).
- **[A]** Assumption or inference requiring confirmation in G2.

## Headline findings

| ID | Finding | Level | Impact |
|---|---|---|---|
| F1 | Upstream has **no per-module color system**: every module colour is a literal expression over the global palette. Documented customization is limited to style variants, visibility flags and bar-level properties. | [V] | V1's central capability requires a real upstream feature, not a one-line registration patch. |
| F2 | Preview infrastructure already exists and is reusable (`BarModulePreview`, `BarPreviewWidget`, `isPreview` contract), but synthetic states are **hardcoded per face**, not parameterizable. | [V] | PRV-2 is achievable; PRV-3 needs an additional override contract. |
| F3 | The installed tree is **not vanilla v2.6.0**: `BarFaceBase.moduleColor()` and a `KbFace` colour hook were added locally, plus orphan `moduleColors`/`groupColors` keys in `settings.json`. | [O] | The installed environment must not be used as a specification. Provenance needs your confirmation. |
| F4 | `bar.groupColors` is written by the Guide and read only by the Guide's drag-box preview; the live bar never consumes it. | [V] | The existing "group colour" feature is half-wired; MOD-4 precedence cannot be documented as working today. |
| F5 | No plugin/extension mechanism exists. Guide pages are a static array (`GuidePopup.qml:623`). | [V] | Integration requires a small upstream change. |
| F6 | Configuration writes are atomic (temp file + `mv`) but **no backup, snapshot or validation** exists. | [V] | THM-4/THM-5 are Studio's responsibility end to end. |
| F7 | Palette authority is `settings.json → theme.colors`; presets are loose JSON (`{name, colors}`), 96 shipped, one empty, no schema/version. | [V] | D1 boundary is workable; Studio needs its own versioned envelope. |
| F8 | No per-monitor or per-bar-position styling support; styling is global (`theme.borderRadius`, `theme.elementOpacity`, bar `height`/`position`/`style`). | [V] | A9 decision (global V1) matches upstream reality. |

## Documents

| File | Content |
|---|---|
| `01-upstream-reference.md` | Revision identification, install layout, installed-vs-upstream drift |
| `02-guide-integration.md` | Guide tab model, loader contract, integration options |
| `03-module-registry.md` | Complete module registry, variants, faces |
| `04-capability-matrix.md` | What is genuinely customizable, per bar / per module |
| `05-preview-feasibility.md` | Preview reuse, `isPreview`, state simulation gaps, isolation |
| `06-config-theme-runtime.md` | Config write path, palette/themes, IPC, reload, Matugen |
| `07-integration-proposal.md` | Upstream patch options, scope estimate, approval request |
| `08-fr-traceability.md` | FR → evidence → status |
| `DECISIONS.md` | Decision log (D-001, D-002) and open items |

## Limitations

- Static code audit only. No runtime experiments were performed on the installed environment.
- Guide search indexing of a dynamically added page was not traced to completion; flagged in `02`.
- Upstream maintainer appetite for a feature PR is unknown by definition and is a human decision.
