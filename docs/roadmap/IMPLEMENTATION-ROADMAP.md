# Implementation Roadmap

> **Project paused (2026-11-30).** This roadmap/specification is retained for a future resumption;
> it is not an active campaign. See [`docs/PROJECT-STATUS.md`](../PROJECT-STATUS.md).

Organized by user-visible outcomes, not infrastructure. Each phase ends with a demonstrable product
state and a visual gate.

## Phase A — Real product shell (no upstream dependency)

**Outcome:** Studio looks and behaves like a finished Settings page, even in read-only mode.

- Split `StudioBackend.qml` into `CapabilitiesService`, `ConfigService`, `LibraryService`,
  `PreviewService`.
- Build Overview, Bar, Themes, Advanced with the specified hierarchy.
- Master-detail module editor; theme cards; import drop zone; confirmation dialogs.
- Keyboard navigation, focus ring, empty/loading/error states.
- Component tests for navigation and state transitions.

**Exit:** every screen reachable; no fake controls; component tests green; screenshots reviewed.

## Phase B — Resolver integration (requires PR-2 in a test shell)

**Outcome:** per-module colours genuinely change the bar.

- Consume `BarStyleResolver`, `bar.moduleStyles`, group backgrounds.
- Real colour preview with `paletteOverride`.
- Role editor driven by capability manifest; per-variant support.
- Golden-image fixtures for all 15 modules; alternative variants.
- Recursive colour derivation (hover/active/contrast) validated.

**Exit:** apply one module colour, see it on the real bar; no visual diff when nothing is styled.

## Phase C — Preview states (requires PR-3)

**Outcome:** the preview shows connected/disconnected, muted, charging, locks, load.

- Scenario chips per module; state validation; deterministic data.
- Hover/active presentation.
- Isolation tests: no writes, no service calls.
- Screenshot set per module/scenario.

**Exit:** every declared scenario renders; PRV-3 evidence recorded.

## Phase D — Reliability hardening

**Outcome:** applying cannot lose user configuration.

- Fault injection at every transaction stage; symlink/path tests; permission failures.
- Reload observation via PR-4 if available; otherwise explicit limitation.
- Ten-snapshot retention and recovery UI exercised in the real page.

**Exit:** fault suite green; recovery demonstrated from the UI.

## Phase E — Theme product

**Outcome:** a theme library a user can live in.

- Create from current, rename, duplicate, delete, import, export, apply, revert, reset.
- Legacy theme import with warnings.
- Compatibility badges and quarantine of unknown modules.
- Round-trip tests on clean profiles.

**Exit:** no path input required for normal use; all CRUD tested; exports re-import identically.

## Phase F — Packaging and release

**Outcome:** installable artefacts and honest release notes.

- Deterministic tarball (already present) with docs and checksums.
- AUR package built and installed in a clean Arch environment; dependency strategy verified.
- Upgrade/uninstall lifecycle tests.
- Release notes state exactly which upstream PRs are required.

**Exit:** tarball and AUR both install; classification matches gates.

## Phase G — Visual and accessibility sign-off

**Outcome:** evidence that the UI is good, not merely functional.

- Screenshot baselines at 1.0/1.25/1.5, dark/light, narrow/wide.
- Contrast audit; keyboard-only walkthrough; reduced motion.
- Manual desktop review by the owner (deferred).

**Exit:** visual checklist signed; no critical a11y defects.

## Dependencies

| Phase | Depends on |
|---|---|
| A | none |
| B | PR-2 merged (or a pinned test build) |
| C | PR-3 merged |
| D | A, optionally PR-4 |
| E | A |
| F | A–E for a truthful release |
| G | A–F |

Phases A, D, E, and most of F can proceed in parallel with upstream review. B and C are blocked
without the corresponding contracts in the test shell.