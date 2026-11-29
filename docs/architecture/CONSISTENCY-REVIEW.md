# Architecture Consistency Review

Date: 2026-11-30 · Scope: all G2 documents and ADRs · Result: **pass with corrections applied**

## 1. Checks performed

| # | Check | Result |
|---|---|---|
| 1 | All eight ADRs agree with one another | Pass after fixes (see §2) |
| 2 | No ADR contradicts the approved product specification | Pass; two interpretation amendments proposed, not applied |
| 3 | Every approved requirement is addressed | Pass (`REQUIREMENTS-TRACEABILITY.md`) |
| 4 | The three upstream contracts are fully specified | Pass (provider, resolver, preview state) |
| 5 | V1-lite fallback is realistic | Pass; recommendation is explicitly "wait", not a silent downgrade |
| 6 | Installer-managed integration risks are explicit | Pass (ADR-008 §3.7, V1-LITE §4) |
| 7 | Preview isolation is enforceable | Pass: written/structural guarantees + tests, not aspiration |
| 8 | Configuration ownership is unambiguous | Pass (managed/unmanaged tables) |
| 9 | Snapshot and rollback semantics are precise | Pass (stages, outcomes, conflicts, crash matrix) |
| 10 | Matugen interactions are safe | Pass: never toggled, palette apply requires consent |
| 11 | Technology decisions are evidence-based | Pass (ADR-007 maps each need to a mechanism) |
| 12 | Implementable without a framework or daemon | Pass: QML + one POSIX helper |

## 2. Contradictions found and corrected

| # | Finding | Correction |
|---|---|---|
| C1 | ADR-005 defined `written` as "shell not observed (not running)", but Studio cannot run while the shell is stopped | Redefined `written` as "no reload observed within the window"; §3.8 rewritten around shell crash vs watcher timeout; same fix in `TRANSACTION-MODEL.md` and `TESTING-STRATEGY.md` |
| C2 | Provider example pointed at `StudioTab.qml`; ADR-001 specifies a fallback-first page | Example now points at `StudioFallback.qml` |
| C3 | ADR-006 manifest showed `kb` as `full`; the compatibility table correctly says `partial` | Manifest snippet set to `partial` |
| C4 | Theme schema accepted 26 palette names; `ThemeBackend.applyColorObject` only applies 22 (the other four are editor-only in upstream) | Schema and docs restricted to the 22 applied names; importing the others is rejected with a clear reason |
| C5 | `groupColorsLive` was used as a gate but not defined as a feature | Defined as implied by resolver v1 in the feature matrix |
| C6 | ADR-002 listed `override` in the resolver API but not in the PR-2 scope; ADR-003 depended on `paletteOverride` | PR-2 scope now explicitly includes the preview override argument; ADR-003 states the descriptor → `paletteOverride` mapping |

## 3. Terminology check

| Term | Single definition |
|---|---|
| Applied | Shell observed the new configuration (not merely written) |
| Verified | Applied + read-back equality on managed paths |
| Managed path | A configuration path listed in `CONFIGURATION-OWNERSHIP.md` §2 |
| Capability | Per-module, per-role support derived from manifest + probes |
| Scenario | Named, complete synthetic state bundle for preview |
| Theme | `.sstudio.json` document, never a live config dump |
| Provider | `guide-tabs.json`, data-only registration |

## 4. Cross-reference integrity

All ADRs link to `../` documents that exist; all documents listed in `README.md` §2 exist; the schema
artifact is referenced from ADR-004 and THEME-FORMAT. No document references a file that is absent.

## 5. Remaining inconsistencies (accepted)

| # | Item | Why accepted |
|---|---|---|
| R1 | Capability table says `partial` for all colour modules; the manifest may narrow roles per variant later | Intentional: the table is the ceiling, the manifest is the truth |
| R2 | Preview environment palette-accuracy is conditional on PR-2 | Documented limitation, not a contradiction |
| R3 | V1-lite Option A presumes PR-1 while PR-2 is absent | Stated explicitly in `V1-LITE-FALLBACK.md` §2 |
| R4 | AUR model requires a per-user registration step | Clean privilege boundary; documented in PACKAGING §6 |

## 6. Requirements coverage summary

- 28 functional acceptance criteria mapped to a design element and a test layer.
- 0 criteria unaddressed.
- 3 criteria conditional on an upstream PR (INT-1, MOD-4, PRV-3).
- 6 interpretation changes proposed; none reduces scope on a fully integrated installation.

## 7. Verdict

The architecture is internally coherent, implementable without a daemon or native component, and
honest about its upstream dependency. G2 exit criteria are met except for the decisions reserved to
the project owner (`README.md` §5: Q1–Q6, F1–F4).
