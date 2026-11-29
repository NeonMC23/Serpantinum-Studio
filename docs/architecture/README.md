# Serpantinum Studio — Architecture (G2)

| Field | Value |
|---|---|
| Status | **Proposed** — awaiting user approval (G2 complete) |
| Date | 2026-11-30 |
| Product spec | V1.0 (approved, G0) |
| Upstream reference | `ilyamiro/serpantinum` @ `v2.6.0` (`2f62c88c`) |
| Evidence base | [`docs/audit/`](../audit/README.md) (G1, complete) |
| License | AGPL-3.0 |
| Implementation status | **None.** This phase authorizes documentation only. |
| Consistency review | **Pass** — see [`CONSISTENCY-REVIEW.md`](CONSISTENCY-REVIEW.md) |

## 1. What this architecture is

Studio is a QML package that Guide loads as one additional page, plus a small set of local files
(provider registration, capability manifest, snapshots, themes). It writes only validated values to a
documented subset of `settings.json`, and it previews changes with Serpantinum's own module faces
before anything is written.

There is no daemon, no separate window, no Rust binary, and no runtime modification of upstream files.

## 2. Document index

| Document | Purpose |
|---|---|
| [`SYSTEM-OVERVIEW.md`](SYSTEM-OVERVIEW.md) | Components, layers, process model, data flow, UI state model |
| [`INTEGRATION-MODEL.md`](INTEGRATION-MODEL.md) | Guide provider contract, page lifecycle, ownership |
| [`CONFIGURATION-OWNERSHIP.md`](CONFIGURATION-OWNERSHIP.md) | Exact managed keys, merge rules, Matugen, variants |
| [`PREVIEW-AND-STATE-CONTRACT.md`](PREVIEW-AND-STATE-CONTRACT.md) | Synthetic state schema per module, isolation rules |
| [`THEME-FORMAT.md`](THEME-FORMAT.md) | `.sstudio.json` format, validation, migration |
| [`COMPATIBILITY-MODEL.md`](COMPATIBILITY-MODEL.md) | Capability manifest, detection, read-only mode |
| [`TRANSACTION-MODEL.md`](TRANSACTION-MODEL.md) | Snapshot, apply, verify, rollback, crash recovery |
| [`SECURITY-THREAT-MODEL.md`](SECURITY-THREAT-MODEL.md) | Assets, threats, mitigations, residual risk |
| [`TESTING-STRATEGY.md`](TESTING-STRATEGY.md) | Unit, contract, visual, fault-injection, release gates |
| [`PACKAGING-AND-LIFECYCLE.md`](PACKAGING-AND-LIFECYCLE.md) | Install layout, upgrades, patch durability, uninstall |
| [`V1-LITE-FALLBACK.md`](V1-LITE-FALLBACK.md) | Options if upstream declines; recommendation |
| [`REQUIREMENTS-TRACEABILITY.md`](REQUIREMENTS-TRACEABILITY.md) | FR → ADR → test mapping; interpretation changes |
| [`CONSISTENCY-REVIEW.md`](CONSISTENCY-REVIEW.md) | Cross-document review, contradictions found and fixed |
| [`schemas/sstudio-theme.schema.json`](schemas/sstudio-theme.schema.json) | JSON Schema 2020-12 for `.sstudio.json` v1 |
| [`ADR-INDEX.md`](ADR-INDEX.md) | Decision register, statuses, dependency order |

## 3. ADRs

| ADR | Title | Status |
|---|---|---|
| [001](adr/ADR-001-guide-integration.md) | Guide integration and provider contract | Proposed |
| [002](adr/ADR-002-palette-resolver.md) | Palette resolver and styling precedence | Proposed |
| [003](adr/ADR-003-preview-isolation.md) | Preview isolation and synthetic state contract | Proposed |
| [004](adr/ADR-004-theme-format.md) | Theme envelope and JSON Schema | Proposed |
| [005](adr/ADR-005-transaction-model.md) | Snapshot, apply and rollback transactions | Proposed |
| [006](adr/ADR-006-capability-detection.md) | Capability detection and compatibility | Proposed |
| [007](adr/ADR-007-rust-vs-qml.md) | Runtime technology (Rust vs QML) | Proposed |
| [008](adr/ADR-008-packaging-and-upgrades.md) | Packaging, upgrades, integration durability | Proposed |

## 4. Major decisions at a glance

| # | Decision | Consequence |
|---|---|---|
| A1 | Two-file provider contract (`guide-tabs.json`) instead of a vendor-specific hook | Small, generic upstream PR; Studio stays outside the shell tree |
| A2 | Native, documented config keys (`bar.moduleStyles`, not a private namespace) | Styling is real to Serpantinum; Studio is not a parallel config system |
| A3 | Resolver lives in `BarFaceBase`; faces migrate mechanically | One place for precedence; no duplicated colour logic in Studio |
| A4 | Preview reuses real faces; `isPreview` is kept and extended with `previewState` | Fidelity without forking rendering |
| A5 | Snapshot = full settings copy + managed-path manifest; ring of 10 | Exact restore, bounded growth, unrelated keys preserved |
| A6 | Four distinct apply outcomes: written / applied / reloaded / verified | No silent success claims |
| A7 | Capability is version-ranged and property-level | No fake controls; unknown versions degrade to read-only |
| A8 | QML-only, plus a POSIX shell file-IO helper shipped by Studio | No Rust, no daemon, no IPC surface |
| A9 | Public V1 requires merged upstream integration; installer patching is not a public policy | Honest distribution model (see fallback doc) |

## 5. Open questions blocking implementation

| ID | Question | Owner |
|---|---|---|
| Q1 | Are the three upstream PRs accepted (at least PR-1 + PR-2)? | Project owner / upstream maintainer |
| Q2 | If upstream declines: V1-lite, wait, or supported patch? (`V1-LITE-FALLBACK.md`) | Project owner |
| Q3 | Installer-managed patch policy for public releases | Project owner |
| Q4 | Packaging targets for V1 (AUR + tarball assumed) | Project owner |
| Q5 | Does the owner accept `bar.moduleStyles` as the canonical key name? | Project owner |
| Q6 | Guide search indexing of provider tabs (needs runtime measurement) | Implementation |

## 6. Amendments proposed to the product specification

None to the product scope. Two interpretation changes are proposed for PRS v1.1:

1. **§3.2 / D2** — "one small patch" is replaced by the approved three-PR package
   (`docs/audit/DECISIONS.md`, D-001).
2. **§6.4 preview environments** — palette-wide environment preview is not technically possible
   without per-face palette indirection. V1 offers background-frame comparison only, unless PR-2's
   resolver is present, in which case palette-accurate preview is achievable. See
   `PREVIEW-AND-STATE-CONTRACT.md` §7.
