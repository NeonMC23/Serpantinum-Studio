# Upstream Contribution Plan

Target: `ilyamiro/serpantinum`. Fork: `NeonMC23/serpantinum`. Studio PRs are never merged by the
project.

## 1. Sequence

```mermaid
flowchart LR
    P1[PR-1 provider<br/>#642] --> P2[PR-2 resolver]
    P2 --> P3[PR-3 preview states]
    P2 --> P4[PR-4 reload status]
    P1 -.-> Product[Studio product]
    P2 -.-> Product
    P3 -.-> Product
```

PR-1 is independent and already open. PR-2 must land before per-module colours are real. PR-3 depends
on PR-2. PR-4 is optional but removes the last unverifiable outcome.

## 2. PR-1 — Guide provider (existing #642)

| Item | Value |
|---|---|
| State | Open, mergeable, unreviewed, no CI checks |
| Scope | Read `guide-tabs.json`, validate, append to `tabsModel`; optional `parent` to place the entry under Bar |
| Files | `src/quickshell/guide/GuidePopup.qml`, `docs/configure/guide-providers.md` |
| Risk | Low; inert when absent; local QML only |
| Action | **Retain and amend.** Add `parent` validation/insertion (≈15 lines) so the product path is Settings → Bar → Appearance; update docs and PR body |

## 3. PR-2 — Palette resolver

**Scope.** Add `bar.moduleStyles` and a resolver with precedence `state > module > group > theme`.
Make `bar.groupColors` effective. Expose an optional `BarStyleResolver.revision` for verification.

**Files.**

- `bar/BarFaceBase.qml` — resolver API, `groupId`, optional override.
- `bar/ModuleStyle.js` (new) — pure resolution/contrast/derivation.
- `bar/BarModule.qml` — pass module/group identity.
- ~30 face files — route accent/text/background literals through the resolver.
- `docs/configure/bar-styles.md` (new).

**Contract.**

```qml
styleColor(role, fallback)            // base
styleColor(role, "hover", fallback)
styleValue("radius", fallback)
```

Roles: background, foreground, accent, border, hover/active backgrounds and foregrounds.
Fallback: existing `ThemeBackend` expression, byte-identical when no override exists.

**Tests.**

- Pure resolution: precedence, missing roles, invalid colours, unknown modules.
- Golden-image comparison for every module with no override (must be identical).
- Manual matrix of all 15 modules and one alternative variant each.
- `qmllint` clean.

**Acceptance.** No visual change without `moduleStyles`; all roles honoured on modules that declare
them; group background limited to background; docs published.

## 4. PR-3 — Preview state contract

**Scope.** `previewState` object on `BarFaceBase`; `presentation` (`hovered`, `active`) for state
rendering; convert hardcoded `isPreview` demo values into documented defaults.

**Files.** `bar/BarFaceBase.qml`, stateful faces (`wifi`, `bt`, `vol`, `bat`, `kb`, `sysmon`, `media`,
`workspaces`, `vis`), `guide/bar/modules/BarPreviewWidget.qml`, docs.

**Tests.** Isolation (no setter calls), deterministic scenario rendering, fallback when a field is
absent, no config writes from preview mode.

**Acceptance.** Every declared scenario renders the documented state; fields absent from a scenario
fall back to live values with a label; no service mutation.

## 5. PR-4 — Reload status (optional)

**Scope.** Expose a monotonic configuration revision from `Config` (or `BarStyleResolver`) that Studio
can read through a tiny shell-side bridge, enabling `applied`/`reloaded` to be proven rather than
assumed.

**Files.** `singletons/system/Config.qml`, a small bridge component exported for extensions, docs.

**Acceptance.** Studio can observe a reload after a write; no change for other consumers.

## 6. Strategy constraints

- One concern per PR; no unrelated refactors.
- Every PR must be independently revertible.
- Studio must remain functional at reduced capability when a PR is absent.
- No Studio-specific code in upstream beyond documented contracts.
- No fork divergence: branches are short-lived and rebased only before review, never after merge.
