# Requirements Traceability — V1

Maps every acceptance criterion from the approved PRS to a design element and a test surface.
Statuses: **Covered** (design exists), **Conditional** (depends on an upstream PR being present at
runtime, gated by capability), **Amendment** (approved interpretation change, see §3).

## 1. Functional requirements

| FR | Requirement | Design | Test | Status |
|---|---|---|---|---|
| INT-1 | Studio appears as one Guide page | ADR-001, INTEGRATION-MODEL | L3 provider, L6 install | Conditional (PR-1) |
| INT-2 | Independent repository and documented install | ADR-008, PACKAGING | L6 | Covered |
| INT-3 | No runtime modification of shell source | ADR-001/008, SYSTEM-OVERVIEW | L3 file-scope check | Covered |
| MOD-1 | Every registered module has a capability entry | ADR-006, COMPATIBILITY | L2 registry/manifest diff | Covered |
| MOD-2 | Styling does not break semantic states | ADR-002, ADR-003 | L1 precedence, L4 states | Covered |
| MOD-3 | No unsupported control is functional | ADR-006 | L2 UI projection, L7 | Covered |
| MOD-4 | Module/group/theme precedence documented | ADR-002 §3.2 | L1 matrix | Conditional (PR-2) |
| MOD-5 | Bar variants remain legible | ADR-002, TESTING §6 | L4 variant matrix | Covered |
| PRV-1 | Editing never changes active config | ADR-003 §3.2 | L3 config hash | Covered |
| PRV-2 | Preview reuses real rendering | ADR-003 | L4 fidelity | Covered |
| PRV-3 | Documented states can be previewed | ADR-003, PREVIEW contract §9 | L3/L4 scenarios | Conditional (PR-3); without it: base-state only, disabled scenarios, live/demo badges |
| PRV-4 | Preview always identified as unapplied | SYSTEM-OVERVIEW §5 | L7 | Covered |
| THM-1 | Create/duplicate/edit/save locally | ADR-004, THEME-FORMAT | L1/L3 | Covered |
| THM-2 | Invalid/unsafe imports rejected with reasons | ADR-004, schema | L1 fixtures | Covered |
| THM-3 | Export re-imports on a clean profile | ADR-004 | L3 round trip | Covered |
| THM-4 | Every apply creates a snapshot first | ADR-005 | L5 | Covered |
| THM-5 | Previous state restorable accurately | ADR-005, TRANSACTION | L1/L5 | Covered |
| THM-6 | Defaults defined; reset reversible | ADR-005, CONFIG §5 | L3 reset | Covered |
| THM-7 | Themes carry palette + bar styling + metadata | ADR-004 | L2 | Covered |
| THM-8 | Schema versioned and documented | ADR-004 | L2 | Covered |
| SAF-1 | Imported themes cannot execute or fetch | ADR-004, SECURITY T1 | L1 fuzz + fixtures | Covered |
| SAF-2 | Unrelated settings preserved | CONFIG ownership, ADR-005 | L1 merge, L3 | Covered |
| SAF-3 | Failures rolled back, never "success" | ADR-005, TRANSACTION | L5 | Covered |
| SAF-4 | Unsupported versions handled safely | ADR-006 | L3 version matrix | Covered |
| QLT-1 | Automated tests for validation/precedence/snapshots | TESTING | all | Covered |
| QLT-2 | Regression checks documented | TESTING §6, §9 | L4 + manual | Covered |
| QLT-3 | User guide, format spec, integration notes | THEME-FORMAT, PACKAGING, README | docs review | Covered |
| QLT-4 | Install/uninstall verified on clean environment | PACKAGING §5 | L6 | Covered |

## 2. Non-functional requirements

| NFR | Design answer |
|---|---|
| Minimal dependencies | QML + POSIX helper only (ADR-007) |
| No unnecessary daemon | None (ADR-007) |
| No network in V1 | No client; themes are local files |
| No telemetry | Not present |
| Atomic writes | ADR-005, helper CAS |
| Recoverable data | Snapshot ring + journal |
| Strict preview isolation | ADR-003 + tests |
| Compatibility-aware writes | Capability manifest + verification |
| Predictable startup | No background work; lazy page load |
| English + localizable | `I18n.t(key, fallback)` |
| Clear errors | Outcome vocabulary, conflict reports |
| Modular architecture | Six QML singletons, manifest-driven UI |

All six interpretation changes below were **approved on 2026-11-30** (see `DECISIONS.md`, PRS-A1).

## 3. Interpretation amendments (approved 2026-11-30)

| # | Original | Proposed interpretation | Why |
|---|---|---|---|
| 1 | PRV-3 "documented semantic states can be previewed" | Conditional on PR-3; absent → live-only previews, explicitly labelled | Upstream has no state injection; hardcoded values are not a contract |
| 2 | §6.4 light/dark/wallpaper environments | Frame comparison; palette-accurate only when resolver present | Palette is a global singleton; per-preview palette requires the same indirection as PR-2 |
| 3 | MOD-4 group precedence | Group layer becomes real only with PR-2; otherwise hidden | G1 shows `groupColors` is dead in the live bar |
| 4 | THM-6 "reset to defaults" | Defaults derived from upstream template at the supported shell version | Avoids ambiguous "current preset" semantics |
| 5 | A9 per-monitor | Global in V1; `bar.moduleStylesByMonitor` reserved, never written | Matches upstream reality; avoids a redesign |
| 6 | D2 "one small patch" | Three-PR package (already approved, D-001) | Evidence-based |

None of these reduces the approved V1 scope on a supported installation; they make the dependency on
upstream explicit.

## 4. Requirement → document map

| Area | Primary document |
|---|---|
| Integration | `INTEGRATION-MODEL.md`, ADR-001 |
| Styling | `CONFIGURATION-OWNERSHIP.md`, ADR-002 |
| Preview | `PREVIEW-AND-STATE-CONTRACT.md`, ADR-003 |
| Themes | `THEME-FORMAT.md`, ADR-004 |
| Safety | `TRANSACTION-MODEL.md`, ADR-005 |
| Compatibility | `COMPATIBILITY-MODEL.md`, ADR-006 |
| Technology | ADR-007 |
| Lifecycle | `PACKAGING-AND-LIFECYCLE.md`, ADR-008 |
| Fallback | `V1-LITE-FALLBACK.md` |

## 5. Gaps that remain open by design

| Gap | Owner decision |
|---|---|
| Public release requires merged PR-1/PR-2 | F1/F2 (`V1-LITE-FALLBACK.md`) |
| Installer patch policy | Q3 (`README.md`) |
| Packaging targets beyond AUR + tarball | Q4 |
| Key name `bar.moduleStyles` | Q5 |
| Search indexing of provider pages | Q6 |
