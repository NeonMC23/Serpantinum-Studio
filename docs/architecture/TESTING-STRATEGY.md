# Testing Strategy

## 1. Principles

- Test the contracts, not the pixels only: every architectural claim must have an executable check
  where feasible.
- The most important tests are the ones that protect the user's configuration and the honesty of the
  UI (no fake controls, no false "verified").
- Anything that cannot be automated is a named manual gate, not an implicit assumption.

## 2. Test layers

| Layer | Scope | Tooling | Runs |
|---|---|---|---|
| L1 Unit | Pure JS: validator, precedence, merge, restore, capability resolution | Qt Quick Test (`qmltestrunner`) | Every commit |
| L2 Data contract | Manifest covers registry; schema ↔ validator parity; theme fixtures | Qt Quick Test + Python (CI only) | Every commit |
| L3 Integration | Page load, provider parsing, transaction against a temp config, read-only mode | Headless Quickshell (Weston/Sway headless) + `QS_SETTINGS` | Every PR |
| L4 Visual | Preview vs real face; module × variant × state baselines | Screenshot harness + pixel diff | Nightly / release |
| L5 Fault injection | Kill -9, disk full, read-only FS, concurrent writer, corrupted snapshot | Shell harness + temp dirs | Nightly |
| L6 Lifecycle | install → doctor → simulate shell update → doctor → uninstall | Container/VM script | Release |
| L7 Manual | Contrast, motion, RTL, HiDPI, actual shell interaction | Checklist | Release |

## 3. L1 — Unit tests

| Module | Cases |
|---|---|
| `Validator` | valid, legacy, 10+ invalid fixtures, duplicate keys, size cap, unknown keys, bad enum, bad colour, wrong version |
| `ModuleStyle.resolve` | theme only; group only; module; hover; active; missing role; invalid colour; unknown module; Matugen palette |
| `ConfigPlan` | diff only managed paths; deep merge; absent keys; removal of a module subtree |
| `Snapshots` | manifest round-trip; 10-slot ring; prune ordering; absent markers |
| `Capabilities` | version boundaries; missing probes; unknown module; manifest corruption |

Property-based checks (generated inputs):

- `restore(apply(doc, plan)) == doc` for all managed paths (idempotence).
- Validator never mutates input.
- Merge never drops an unmanaged key.

## 4. L2 — Data contracts

| Check | Failure means |
|---|---|
| Every `BarModuleRegistry.types` key has a manifest entry | MOD-1 broken |
| Every manifest role is in the ADR-002 vocabulary | UI/server drift |
| Every palette name in the schema exists in `ThemeBackend` | Dead control |
| Schema and JS validator agree on all fixtures | Contract drift |
| Capability table in docs matches manifest (generated) | Documentation lie |

## 5. L3 — Integration

Environment: `QS_SETTINGS=<temp>/settings.json`, `HOME=<temp>`, headless compositor.

| Scenario | Assertion |
|---|---|
| Provider valid | Page loads, tab visible |
| Provider malformed | Guide loads, no Studio tab, no crash |
| Shell below min | Page read-only, Apply disabled |
| Shell minor above testedMinor | Read-only with reason |
| Apply module | File changes only managed paths; snapshot exists; outcome `applied`/`verified` |
| External edit before write | CAS conflict; file unchanged; outcome `failed_conflict` |
| Reload not observed within window | Outcome `written`, not `verified` |
| Editing session | `settings.json` hash unchanged |
| Preview module | Loader status Ready; no config write; no service setter called |

## 6. L4 — Visual regression

Harness: launch the shell headless, open Guide → Studio, capture the preview surface at 1× with a
deterministic theme, compare to baselines with a small perceptual threshold.

Matrix (minimum):

- 15 modules × default variant × `default` scenario.
- Modules with multiple variants: at least one alternative per module (e.g. `times: pill`, `bat: minimal`).
- States: 2 per stateful module.
- Bar variants: fill + solid, top + left (vertical), 1× and 1.25× scale.

Fidelity check: capture the same module in the live bar and in preview under identical state and
palette; expect near-identical crops (documented tolerance).

## 7. L5 — Fault injection

| Injection | Expected |
|---|---|
| `kill -9` after snapshot | Journal `snapshotted`; file unchanged; recovery offers discard |
| `kill -9` after write | Journal `written`; file new; recovery verifies |
| Read-only config dir | Apply fails before snapshot; no partial state |
| Disk full during snapshot | Abort; no journal committed; file untouched |
| Concurrent writer between read and write | CAS conflict |
| Corrupted snapshot JSON | Refuse restore; report; other snapshots intact |
| Symlinked state dir | Refuse to operate; diagnostic |

## 8. L6 — Lifecycle

1. Clean user install → doctor green.
2. Simulate shell update (`cp -r` over install tree) with merged hook → doctor green.
3. Same with unmerged patch → doctor reports integration missing.
4. Upgrade Studio → previous version available → rollback works.
5. Uninstall → provider entry removed, no files remain, `settings.json` unchanged.

## 9. L7 — Manual release gates

- [ ] All 15 modules reachable and previewable (or honestly marked).
- [ ] No unsupported control visible on any module.
- [ ] Contrast of default and custom colours readable in dark/light frames.
- [ ] Reduced motion respected.
- [ ] HiDPI 1×, 1.25×, 1.5× previews not clipped.
- [ ] Keyboard navigation works in the page; focus visible.
- [ ] English strings complete; no hardcoded user-facing text outside `I18n.t`.
- [ ] Apply/revert on a real session with the shell running.
- [ ] Matugen active: warning shown, palette not silently applied.
- [ ] At least one non-default bar position (left) verified.

## 10. Traceability

| FR | Tests |
|---|---|
| INT-1 | L3 provider, L6 install |
| INT-2 | L6 install/uninstall |
| INT-3 | L3 no-write outside declared paths |
| MOD-1 | L2 manifest coverage |
| MOD-2 | L1 precedence + L4 state rendering |
| MOD-3 | L2 capability/UI snapshot, L7 |
| MOD-4 | L1 precedence matrix |
| MOD-5 | L4 variant matrix |
| PRV-1 | L3 config hash |
| PRV-2 | L4 fidelity |
| PRV-3 | L3/L4 scenarios |
| PRV-4 | L7 UI labels |
| THM-1 | L1/L3 library |
| THM-2 | L1 validator fixtures |
| THM-3 | L3 export→import round trip |
| THM-4/5 | L5 + L1 snapshots |
| THM-6 | L3 reset |
| THM-7/8 | L2 schema |
| SAF-1..4 | L1/L3/L5 |
| QLT-1..4 | this document |

## 11. What is deliberately not automated

- The subjective quality of a theme.
- Whether a module "looks right" at a glance (manual gate).
- Upstream acceptance of the PRs.
