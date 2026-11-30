# Visual Review — Interface Rebuild

Date: 2026-11-30 · Method: isolated Quickshell window, 1280×820, captured with `grabToImage`.

## Captures

| Screen | File | Inspected |
|---|---|---|
| Overview | `docs/screenshots/01-overview.png` | yes |
| Global appearance | `docs/screenshots/02-global.png` | yes |
| Modules master–detail | `docs/screenshots/03-modules.png` | yes |
| Theme library | `docs/screenshots/04-themes.png` | yes |
| Advanced | `docs/screenshots/05-advanced.png` | yes |

## Defects found and corrected

| Defect | Correction |
|---|---|
| State badges wrapped onto two lines | Minimum width and no-wrap |
| Segment buttons looked unselected | Dedicated `Segment` component with accent fill |
| Undersized default switches | Dedicated `Toggle` component |
| Overview cards invisible on the panel | Distinct surface colour and border |
| Theme import/export led with raw path fields | File dialogs; path fields hidden |
| Module footer pushed to the window bottom | Fitted editor height, footer follows content |
| Raw capability status ("partial") in the header | Friendly status labels |
| Grey/red confusion on unsupported module dots | Neutral dot for unsupported modules |
| Content stretched across the full width | Global editor capped at 900 px, centred |

## Remaining visual limitations

- Colour picker and hex-error states were not captured; the picker is implemented but needs a
  dedicated interaction harness.
- Only 1.0 scale and the dark palette were captured. 1.25/1.5 and light require changing the shell
  scale and palette; not performed.
- The preview for `sysmon` renders the real face but small; layout tuning is possible.
- Empty theme library is still text-only; a richer empty state is planned.
- Desktop review by the owner remains pending.

## Verdict

The interface is no longer the original form-first stack: it has a navigation rail, an overview with
status and entry points, a global editor with segmented controls and toggles, a master–detail module
editor with search, variants and inheritance, a theme gallery with cards and file dialogs, and a
diagnostics page. It is a credible developer-preview UI, not a final visual sign-off.


## Integrated development build (PR-2) captures

`docs/screenshots/pr2/` contains the same five screens captured against the PR-2 resolver branch
(`STUDIO_MODULE=kb`). They show the intended module editor with real roles (`Background`, `Text`),
variant chips, the module description, and the real keyboard face in the preview.

## Motion

- Navigation rail: 120 ms colour transition.
- Page changes: 140 ms crossfade, disabled pages do not intercept input.
- Module selection: 110 ms row transition.
- No full-window slide, no animation blocks interaction.
- Reduced-motion preference is not yet queried; animation durations are short enough to remain usable.

## Remaining visual gaps

Colour picker, invalid hex, hover/active preview, read-only banner, narrow layout, 1.25/1.5 scale,
light palette, and the page inside the real Guide are still uncaptured.


## Native Guide integration (verified)

`docs/screenshots/guide-bar-appearance.png` was captured from the real patched Guide in an isolated
XDG configuration (`SERPANTINUM_DEV` on `studio/pr-1-guide-provider`), not from a standalone page.

Observed: Settings sidebar shows **Bar → Appearance**; selecting it loads the Studio page inside the
Guide content area; the provider is detected; existing Bar subtabs remain; no duplicate rail.

Two integration defects were found and fixed: the provider subtab loader requires `subTabIndex`, and
Studio rendered its own navigation rail beside Guide's sidebar. The page now uses horizontal tabs and a
single sidebar.

## Full-bar preview

`FullBarPreview.qml` renders the modules from `bar.modules` using their real faces, the candidate
palette/module styles, and a compact bar surface. It is labelled as a preview, not the live bar.
