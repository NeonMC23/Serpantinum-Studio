# 04 — Visual Capability Matrix (Upstream v2.6.0)

All claims in this document are **[V]** against the pristine v2.6.0 clone. Nothing here relies on the
locally patched installed tree.

## 1. Bar-level properties that are genuinely honoured

| Property | Config path | Evidence | Notes |
|---|---|---|---|
| Bar thickness | `bar.height` | `Bar.qml` (`barHeight`, `thicknessSetting`) | Scaled by `general.uiScale` |
| Bar position | `bar.position` | `Bar.qml:231` (`top/bottom/left/right`) | Vertical mode derived (`isVertical`) |
| Bar style | `bar.style` | `SurfaceRegistry.barStyle`, `Bar.qml:156` | `fill` / `solid` paths differ materially |
| Distinct pills | `bar.distinctPills` | `Bar.qml:162` | Changes per-module surface rendering |
| Corner radius | `theme.borderRadius` | `ThemeBackend.borderRadius`, `clampedBorderRadius` | Global, applies to pills/panels |
| Opacity / glass | `theme.elementOpacity` (0–100) | `ThemeBackend.syncElementOpacity` | Drives `barOpacity`, `glassActive`, liquid glass |
| Blur | `theme.blurBackground`, `theme.blurStyle` | same | `blur` / `liquid` |
| UI scale | `general.uiScale` | `singletons/theme/Scaler.qml` | Global |
| Palette | `theme.colors` (22 keys) | `ThemeBackend.applyColorObject` | Global semantic palette |
| Font | `theme.fontFamily` | `ThemeBackend.fontFamily` | Global |

These are **global**. There is no per-monitor or per-position styling path anywhere in v2.6.0.

## 2. Per-module properties that are genuinely honoured

Only layout/visibility/style-variant properties exist. Each key below is consumed by a face [V].

| Module | Style variants | Supported module properties |
|---|---|---|
| `left` (Menu) | 3 | `menuStyle`, `menuItems` |
| `workspaces` | 7 | `workspacesStyle`, `workspaceCount`, `hideEmptyWorkspaces`, `workspaces.perMonitorNumbering` |
| `focus` | 0 | — |
| `media` | 3 | `mediaStyle`, `mediaWidth`, `mediaShowIcon`, `mediaShowControls`, `mediaInfoMode`, `mediaHideWhenIdle` |
| `vis` | 0 | `visBarCount`, `visAlignment`, `visContinuous` |
| `tray` | 2 | `trayStyle` |
| `timedate` | 5 | `timeStyle`, `timeShowDate` |
| `info` | 0 | — |
| `weather` | 2 | `weatherStyle`, `weatherShowIcon` |
| `sysmon` | 3 | `sysmonStyle`, `sysmonStats`, `sysmonShowDisk` |
| `kb` | 3 | `kbStyle`, `kbShowIcon` |
| `wifi` | 3 | `wifiStyle`, `wifiShowIcon`, `wifiShowName` |
| `bt` | 3 | `btStyle`, `btShowIcon`, `btShowName` |
| `vol` | 3 | `volStyle`, `volShowIcon`, `volShowPercent` |
| `bat` | 5 | `batStyle`, `batShowPercent`, `batShowIcon` |

No module exposes a colour, opacity, radius, border, spacing or hover property.

## 3. Colour reality

| Observation | Evidence |
|---|---|
| Faces hardcode colours from the global palette | 410 `ThemeBackend.*` references across `bar/faces/**` |
| Hover/active states are derived inline per site | 126 `Qt.lighter` / `Qt.darker` expressions |
| Surface colour is passed as a per-widget `accentColor` | 29 sites in 12 face files |
| Foreground colour is passed as `textColor` | 18 sites in 9 face files |
| No `moduleColors` reader exists | absent from v2.6.0 |
| `bar.groupColors` is written by the Guide but never read by the bar | only `guide/bar/general/BarGeneralState.qml` and `BarDragBox.qml` |

**Conclusion:** the brief's candidate properties — background colour, accent colour, text colour,
hover appearance, active appearance, per-module opacity/radius/spacing — are **0% supported per
module** in upstream v2.6.0. What exists is the ability to choose a module *style variant* and toggle
elements, plus global palette and bar properties.

The installed tree's `moduleColor()` + `KbFace` change is a one-module prototype of the missing
capability, not evidence of support.

## 4. Mapping to the approved acceptance criteria

| FR | Status | Basis |
|---|---|---|
| MOD-1 registry coverage | **Achievable** | 15 types + `focus`/`info` documented as having no visual surface |
| MOD-2 semantic preservation | **Achievable** | Styling is presentation-only; states live in faces; regression tests required |
| MOD-3 capability accuracy | **Achievable only if** unsupported colour controls are absent | Today, almost all requested colour controls would be absent |
| MOD-4 precedence | **Blocked** | Module/group/theme precedence cannot ship while only theme exists at runtime |
| MOD-5 variant compatibility | **Achievable** | 38 faces / 42 variant blocks (v2.6.0) must be checked; see `docs/product/MODULE-INVENTORY.md` |

## 5. What per-module colour would actually cost

A minimal, upstream-quality implementation:

1. `BarFaceBase`: add a palette resolver (`moduleColor(role, fallback, moduleId)` plus derived
   hover/active/foreground variants and contrast handling). ~40–60 lines.
2. Route 29 `accentColor` sites and 18 `textColor` sites (plus the literals that feed them) through
   the resolver. Touches 15 module families / ~30 of 38 face files, mostly mechanical.
3. Decide and implement precedence (`module > group > theme`) and migrate `groupColors` to real
   consumers. ~50 lines.
4. Document the per-module role vocabulary and add regression coverage.

This is a **medium upstream feature** (~200–300 changed lines across ~30 files), not the "one small
patch" assumed in D2. It is reviewable if split into mechanical and semantic commits, but it is a
different approval category.

## 6. Options if upstream collaboration is not available

| Option | Consequence |
|---|---|
| V1-lite: ship only what upstream honours (styles, visibility, bar-level, global palette) | Honest and safe, but does not deliver the brief's core differentiator |
| Studio-owned face fork | Violates PRV-2/MOD-2, guaranteed drift, high maintenance — not recommended |
| Install-time patching of the user's shell | Contradicts spec §10 and the "no fragile injection" rule |
| Defer per-module colour to V2, pending upstream feature | Keeps V1 shippable and trustworthy |

This choice is escalated in `07-integration-proposal.md`; it is not an architecture decision that can
be made unilaterally in G2.
