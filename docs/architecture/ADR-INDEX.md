# ADR Index and Decision Register

Status values: `Accepted` (approved direction), `Superseded`. All eight ADRs were accepted on 2026-11-30.

| ADR | Decision (one line) | Status | Approval basis | Depends on | Primary FRs |
|---|---|---|---|---|---|
| [001](adr/ADR-001-guide-integration.md) | Guide reads a validated provider file; page is loaded fallback-first | Accepted | Q1 | — | INT-1, INT-3, SAF-4 |
| [002](adr/ADR-002-palette-resolver.md) | `BarFaceBase` resolves `state > module > group > theme`; faces consume roles | Accepted | Q1, Q5 | 001 (UI), 006 (gating) | MOD-1…5, THM-7 |
| [003](adr/ADR-003-preview-isolation.md) | Real faces + injected `previewState`/`paletteOverride`; no service writes | Accepted | Q1, PRS amendment | 002 | PRV-1…4 |
| [004](adr/ADR-004-theme-format.md) | `.sstudio.json`, schema v1, strict allowlist, palette opt-in | Accepted | G2 package | 002 (key shape) | THM-2,3,7,8, SAF-1 |
| [005](adr/ADR-005-transaction-model.md) | Snapshot → compare-and-swap → observe → verify; 10-slot ring; journal | Accepted | G2 package | 004, 006 | THM-4,5,6, SAF-3 |
| [006](adr/ADR-006-capability-detection.md) | Version-ranged, property-level manifest; read-only on unknown | Accepted | G2 package | 001, 002 | MOD-1,3, SAF-4 |
| [007](adr/ADR-007-rust-vs-qml.md) | QML only + one POSIX file-IO helper; no daemon | Accepted | G2 package | 005 | NFR (minimal deps) |
| [008](adr/ADR-008-packaging-and-upgrades.md) | User-local install, provider-based integration, no public patching | Accepted | Q3, Q4 | 001, 007 | INT-2, QLT-4 |

## Decision identifiers used across documents

| ID | Statement |
|---|---|
| A1 | Provider-based Guide integration, fallback-first page loading |
| A2 | Studio writes native, documented `settings.json` keys — no private config namespace |
| A3 | One resolver in `BarFaceBase`, driven by a pure `ModuleStyle.js`; faces opt in mechanically |
| A4 | Preview reuses real faces; `isPreview` retained, `previewState`/`paletteOverride` added |
| A5 | Snapshot = full settings copy + managed-path manifest, stored as a 10-slot ring |
| A6 | Apply outcomes are distinct: written / applied / reloaded / verified |
| A7 | Capabilities are version-ranged and evaluated per property and per module |
| A8 | QML-only runtime; one shipped shell helper for atomic file operations |
| A9 | Public V1 requires merged upstream integration; installer patching is not the public policy |

## Ordering constraint

The ADRs are not independent:

```mermaid
flowchart LR
    A1[001 integration] --> A6[006 capability]
    A2[002 resolver] --> A3[003 preview]
    A2 --> A4[004 theme format]
    A4 --> A5[005 transactions]
    A6 --> A5
    A5 --> A7[007 technology]
    A1 --> A8[008 packaging]
    A7 --> A8
```

Implementing palette work (002) before capability gating (006) would force a rewrite of the editor;
implementing transactions (005) before the theme envelope (004) would freeze the wrong manifest shape.

## Changes to approved product decisions

None. Two interpretation changes are recorded in `../README.md` §6 and
`REQUIREMENTS-TRACEABILITY.md`:

- D2's "one small patch" → three-PR package (already approved as D-001).
- §6.4 preview environments → frame comparison in V1; palette-accurate environments only when the
  resolver (PR-2) is present.
