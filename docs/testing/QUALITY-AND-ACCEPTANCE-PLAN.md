# Quality and Acceptance Plan

## 1. Current baseline

| Suite | Count | Result |
|---|---|---|
| Qt Quick Test | 31 | pass |
| Shell helper | 9 checks | pass |
| Apply/revert integration | 1 | pass |
| Crash recovery | 1 | pass |
| Theme library | 1 | pass |
| Packaging lifecycle | 1 | pass |
| QML lint | all files | 0 errors |

## 2. Required matrix for the next campaign

| Area | Automated | Manual / visual |
|---|---|---|
| Validator (schema, duplicates, size, palette) | unit + fixtures | — |
| Capability evaluation | unit with injected versions/features | read-only screen |
| Precedence and fallback | pure resolver tests | golden bar images |
| Transaction stages | fault injection | recovery dialog |
| Theme CRUD | integration harness | library screens |
| Apply/revert | integration + file diff | outcome badges |
| Concurrent edits | simulated writer | conflict dialog |
| Symlink / permissions | shell tests | error copy |
| Install/upgrade/uninstall | isolated HOME | first-run flow |
| Packaging | tarball + AUR build | install notes |
| Accessibility | focus-order test where possible | keyboard + contrast |
| Visual regression | screenshot diff | owner sign-off |

## 3. Screenshot scenarios

Capture at 1.0, 1.25 and 1.5 scale, dark and light where supported:

1. Overview with integration healthy.
2. Overview read-only (missing resolver).
3. Module list with 15 modules.
4. Module detail with supported roles.
5. Module detail with no supported props (`focus`).
6. Preview with candidate colours.
7. Preview with synthetic state (PR-3).
8. Theme library with zero, one and many themes.
9. Import error with path-level messages.
10. Apply confirmation.
11. Verified, written, conflict and failed outcomes.
12. Interrupted transaction banner.
13. Narrow layout (< 800 px).
14. Long module and theme names.

## 4. Visual acceptance criteria

- No clipped or overlapping text at any tested scale.
- Preview is at least 320 px wide on desktop and never smaller than the editor column.
- Contrast: body ≥ 4.5:1, large text/focus ≥ 3:1.
- Every state is distinguishable without colour alone.
- Primary action is unique per screen and visually dominant.
- No more than one persistent warning banner at a time.

## 5. Gate definitions

| Gate | Evidence |
|---|---|
| G-Q1 | Unit and integration suites green; no skipped tests without a linked reason |
| G-Q2 | Fault-injection matrix green; recovery demonstrated |
| G-Q3 | Screenshot set produced and compared; differences explained |
| G-Q4 | Clean install, upgrade, uninstall on a disposable environment |
| G-Q5 | Release classification matches `PROJECT-STATUS.md` |

## 6. Coverage gaps to close

- No QML component tests for views or dialogs.
- No automated visual capture.
- No multi-version shell matrix beyond 2.6.0.
- No AUR build test.
- No accessibility automation.
- No test for `paletteOverride` because PR-2 is absent.

## 7. Definition of a valid failure report

Every failing check must record: command, environment, expected vs actual, and whether it blocks a
release gate. "Flaky" is not a resolution; either fix or quarantine with an issue reference.
