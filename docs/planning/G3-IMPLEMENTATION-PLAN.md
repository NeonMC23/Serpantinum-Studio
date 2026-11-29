# G3 — Implementation Plan (Proposal)

| Field | Value |
|---|---|
| Status | **Proposed** — not authorized |
| Date | 2026-11-30 |
| Inputs | Approved G2 architecture (`docs/architecture/`), G1 audit (`docs/audit/`) |
| Upstream | `ilyamiro/serpantinum` @ `v2.6.0` (`2f62c88c`) |
| Repository | `NeonMC23/Serpantinum-Studio` |
| Rule | No code, prototype, installer, or upstream branch may be created until G3 is approved |

## 1. Preconditions

1. Owner authorizes G3 implementation (R1 in `../architecture/DECISIONS.md`).
2. Upstream submission is separately authorized (R2); no upstream branch exists yet.
3. The pinned reference remains `v2.6.0` until a PR lands in a released shell version.
4. Development uses a clean reference checkout and `QS_SETTINGS` temp files; the installed shell is
   never modified for testing.

## 2. Two tracks

| Track | Content | Authorization |
|---|---|---|
| **U** — upstream | PR-1 provider, PR-2 resolver, PR-3 preview contract | R2, separate from Studio code |
| **S** — Studio | QML package, transactions, themes, capability, packaging | R1 |

Track S can start on M0/M2/M3/M4 without any upstream acceptance. Track S integration milestones
require the corresponding upstream PR to be present in the test shell (a developer patch is acceptable
locally, never in a public artefact).

## 3. Milestones

| ID | Milestone | Depends on | Independent? |
|---|---|---|---|
| M0 | Repository bootstrap and CI skeleton | R1 | Yes |
| M1 | Studio QML skeleton, fallback page, provider registration | M0; PR-1 for real Guide test | Partly |
| M2 | Capability manifest, detection, read-only mode | M0 | Yes |
| M3 | Theme schema validator, library, import/export | M0 | Yes |
| M4 | Transaction engine, `studio-fileio`, snapshots, journal | M0 | Yes |
| M5 | Palette editor and resolver consumption | M2, M4, PR-2 | Blocked on PR-2 |
| M6 | Preview host and base-state rendering | M1, M4; PR-2 for colour preview | Partly |
| M7 | Synthetic state scenarios | M6, PR-3 | Blocked on PR-3 |
| M8 | Compatibility/read-only UX and `studio-doctor` | M2, M1 | Mostly |
| M9 | Packaging, install/upgrade/uninstall | M1, M8 | Yes (public release blocked) |
| M10 | Test suites, visual/fault gates, documentation | all | Continuous |

### M0 — Repository bootstrap

- **Scope:** LICENSE (AGPL-3.0), README, CONTRIBUTING, code of conduct, issue/PR templates, CI skeleton
  (format, link check, schema validation), branch conventions.
- **Files:** repo root, `.github/`, `docs/` index.
- **Tests/acceptance:** CI green on an empty project; docs links valid; conventional-commit policy
  documented.
- **Risks:** over-engineering governance before code; keep minimal.
- **Rollback:** revert the bootstrap commit; no user-facing impact.
- **Gate:** G3-a.

### M1 — Studio skeleton and Guide registration

- **Scope:** `StudioFallback.qml`, `StudioTab.qml`, internal navigation shell, provider writer in the
  installer, deep link via `embeddedSettings`.
- **Files:** `qml/`, `bin/`, installer provider merge.
- **Tests:** page loads in a dev-patched shell; provider merge preserves other entries; malformed
  provider does not break Guide.
- **Risks:** Guide loader lifecycle differences; coupling to private Guide internals.
- **Rollback:** remove provider entry; the shell is unaffected.
- **Gate:** needs PR-1 present in the test shell for acceptance; code can start with a local patch.

### M2 — Capability model

- **Scope:** `capabilities.json`, `StudioCaps`, probes (`BarStyleResolver`, `PreviewContract`), version
  parsing, status taxonomy, read-only triggers.
- **Files:** `share/capabilities.json`, `qml/core/Capabilities.js`.
- **Tests:** registry/manifest diff; version boundaries; missing probes; unknown module; corrupted
  manifest.
- **Risks:** manifest drift; wrong `testedMinor` blocking users.
- **Rollback:** ship a data-only manifest update.
- **Gate:** G3-b (capability report reviewed).

### M3 — Theme format

- **Scope:** validator, duplicate-key scanner, size gate, legacy converter, library, export naming.
- **Files:** `qml/core/Validator.js`, `ThemeLibrary.qml`, fixtures.
- **Tests:** 1 valid, 1 legacy, ≥10 invalid, future version, oversized, palette 22/26 boundary.
- **Risks:** strictness frustrating users; error message quality.
- **Rollback:** feature flag to keep import read-only.
- **Gate:** G3-c (schema/validator parity).

### M4 — Transactions

- **Scope:** `studio-fileio`, snapshot ring, journal, CAS write, observation, verification, rollback,
  crash recovery, permissions.
- **Files:** `bin/studio-fileio`, `qml/core/Transaction.js`, `Snapshots.js`.
- **Tests:** kill -9 at each stage; disk full; read-only dir; concurrent writer; 10-slot pruning;
  three-way restore conflict.
- **Risks:** shell helper portability; partial verification semantics.
- **Rollback:** disable Apply; read-only mode; manual restore from snapshots.
- **Gate:** G3-d (fault-injection suite green).

### M5 — Palette editor and resolver use

- **Scope:** role controls generated from capabilities, preview override, precedence display, group
  colours, Matugen warning.
- **Depends:** PR-2 merged or dev patch.
- **Tests:** precedence matrix; byte-identical fallback when no override; snapshot restore.
- **Risks:** upstream naming differences (`bar.moduleStyles` provisional).
- **Rollback:** hide colour controls via manifest; no config writes.
- **Gate:** G3-e (visual matrix).

### M6 — Preview host

- **Scope:** reuse `BarModulePreview`/`BarPreviewWidget`, descriptor, disposal, error cards, live/demo
  badges, frame environments.
- **Tests:** config hash unchanged; Loader error containment; fidelity crops; no service setters.
- **Risks:** face lifecycle, animations leaking.
- **Rollback:** disable preview, keep editors with swatches.
- **Gate:** G3-e.

### M7 — Synthetic states

- **Scope:** scenario catalogue, validation, state injection, UI selector, PR-3 integration.
- **Depends:** PR-3.
- **Tests:** each scenario renders; unknown fields dropped; PRV-3 evidence.
- **Risks:** PR-3 scope creep (hover/active presentation).
- **Rollback:** capability flag hides scenarios.
- **Gate:** G3-f (PRV-3 acceptance).

### M8 — Compatibility UX and doctor

- **Scope:** read-only mode, compatibility report, `studio-doctor` checks/repair/rollback.
- **Tests:** version matrix; missing hook detection; provider repair; journal detection.
- **Risks:** doctor becoming a second installer; keep read-only by default.
- **Rollback:** doctor is standalone; remove it.
- **Gate:** G3-g.

### M9 — Packaging and lifecycle

- **Scope:** tarball, AUR PKGBUILD, per-user registration, upgrade/rollback, uninstall, manifest hashes.
- **Tests:** clean install → doctor → simulate shell update → uninstall; no residue; `settings.json`
  untouched.
- **Risks:** AUR model split (package files + user step); shell update durability.
- **Rollback:** keep previous version dir; uninstall restores provider.
- **Gate:** G3-h (clean-environment test).

### M10 — Test suites and documentation

- **Scope:** unit/contract/integration/visual/fault suites, user guide, format spec, troubleshooting.
- **Tests:** release checklist; manual matrix; accessibility/contrast; HiDPI.
- **Risks:** visual harness flakiness; manual gate drift.
- **Rollback:** none needed; gates block release.
- **Gate:** G3-i (release readiness).

## 4. Dependency graph

```mermaid
flowchart LR
    M0 --> M2 & M3 & M4
    M0 --> M1
    M1 --> M6
    M2 --> M5
    M4 --> M5
    M3 --> M10
    M4 --> M6
    M6 --> M7
    M2 --> M8
    M1 --> M8
    M8 --> M9
    U1[PR-1] -.-> M1
    U2[PR-2] -.-> M5
    U2 -.-> M6
    U3[PR-3] -.-> M7
    M5 & M7 & M9 --> M10
```

Solid: Studio work. Dotted: upstream dependency.

## 5. Independent vs blocked

| Work | Can start now (after R1) | Blocked |
|---|---|---|
| M0, M2, M3, M4 | Yes | — |
| M1 code | Yes, with a local dev patch | Acceptance needs PR-1 |
| M5 | UI scaffolding only | Colour application/preview needs PR-2 |
| M6 base rendering | Yes, via a local dev patch | Page-in-Guide needs PR-1; colour preview needs PR-2 |
| M7 | No | PR-3 |
| M8, M9 tooling | Yes | Public install/release needs PR-1 |
| M10 | Yes | Final release gate |
| U1/U2/U3 | No | R2 + upstream maintainer |

## 6. Test gates

| Gate | Evidence required |
|---|---|
| G3-a | CI green, docs links, schema validation |
| G3-b | Capability matrix vs registry, read-only proofs |
| G3-c | Validator fixtures incl. palette boundary |
| G3-d | Fault-injection suite, crash recovery |
| G3-e | Visual fidelity + config-isolation diff |
| G3-f | Every scenario renders; PRV-3 evidence |
| G3-g | Doctor matrix, hook-loss recovery |
| G3-h | Clean install/upgrade/uninstall on a VM |
| G3-i | Manual release checklist complete |

## 7. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Upstream rejects or delays PR-1/PR-2 | Public V1 stays blocked (Option B); Studio core still develops |
| PR-2 breadth causes upstream review fatigue | Split into mechanical commits; offer to co-maintain |
| `bar.moduleStyles` renamed | Internal mapping layer; schema stays key-agnostic |
| QML-only transaction edge cases | Fault-injection suite before any Apply ships |
| Visual harness flakiness | Deterministic theme, fixed scale, perceptual threshold |
| AUR user-registration confusion | Doctor + clear docs; package prints the next step |

## 8. Out of scope for G3

Community catalogue, networking, signing, per-monitor profiles, non-bar surfaces, animations, docks,
fonts/icons, telemetry, installer-managed patching.

## 9. Authorization requested

| ID | Request | Effect |
|---|---|---|
| G3-A | Approve this plan and authorize Track S (M0, M2, M3, M4 first) | Coding may begin on independent milestones |
| G3-B | Authorize Track U submission (fork/branch/PR text) | Upstream PRs may be prepared |
| G3-C | Confirm packaging targets and release cadence | M9 scope fixed |
| G3-D | Confirm the developer-preview policy | Optional pre-merge publication |

No implementation begins until at least G3-A is granted.
