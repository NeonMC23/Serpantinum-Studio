# Compatibility Model

Companion to `ADR-006`. Defines how Studio decides what it may offer on a given installation.

## 1. Inputs

| Input | Source | Failure behaviour |
|---|---|---|
| Shell version | `~/.local/share/serpantinum/src/version.txt` | Unparsable → read-only |
| Feature: resolver | `typeof BarStyleResolver !== "undefined"`, `BarStyleResolver.version` | Absent → module colours unavailable |
| Feature: preview states | `typeof PreviewContract !== "undefined"` | Absent → live-only previews |
| Module registry | `BarModuleRegistry.types` | Absent → page diagnostic, no editors |
| Manifest | shipped `capabilities.json` | Invalid → read-only |
| Config readability | `Config.rawSettings` | Unparsable → read-only |

No detection path writes to disk.

## 2. Version policy

| Condition | Mode |
|---|---|
| `version < manifest.shell.min` | Read-only, "requires Serpantinum ≥ X" |
| `version` minor ≤ `testedMinor` | Full mode, per-property capability |
| `version` minor > `testedMinor` | Read-only, "untested Serpantinum version" |
| Version string unparsable | Read-only, diagnostic |

`testedMinor` is raised only after the release checklist (manual visual matrix + automated tests) has
run against that shell release. Friction is accepted in exchange for never writing into a schema
Studio does not understand.

## 3. Feature matrix

| Feature | Introduced by | Enables | Absent behaviour |
|---|---|---|---|
| Provider tab | PR-1 | Studio appears in Guide | Page unreachable; `studio-doctor` explains |
| `barStyleResolver` | PR-2 | per-module colours, group colours, preview palette | Colour controls hidden; style/visibility/bar-level remain |
| `groupColorsLive` | PR-2 (implied by resolver v1) | `bar.groupColors` affects the live bar | Group colour controls hidden |
| `previewState` | PR-3 | synthetic module states, scenario selector | Base-state preview only; live/upstream demo data labelled; PRV-3 unmet |

Feature versions are integers; Studio requires a minimum and ignores higher versions it does not know.

## 4. Module status matrix (v1 manifest, shell 2.6.0 + PR-2/PR-3)

| Module | Status | Colour roles | Geometry | Preview states |
|---|---|---|---|---|
| `left` | partial | background, foreground, accent, hover | — | live-only |
| `workspaces` | partial | background, foreground, accent, hover | — | sparse, dense |
| `focus` | none | — | — | — |
| `media` | partial | background, foreground, accent, hover | width (global setting) | playing, paused, idle |
| `vis` | partial | background, accent | — | silent, music, speech |
| `tray` | partial | background, foreground | — | live-only |
| `timedate` | partial | background, foreground, accent | — | morning, evening |
| `info` | none | — | — | — |
| `weather` | partial | background, foreground, accent | — | live-only |
| `sysmon` | partial | background, foreground, accent, border | radius | idle, load, hot, disk-full |
| `kb` | partial | background, foreground, accent, hover, active | radius | default, caps, num, alt-layout |
| `wifi` | partial | background, foreground, accent, hover, active | radius | connected, weak, disconnected, off |
| `bt` | partial | background, foreground, accent, hover, active | radius | connected, paired-idle, off |
| `vol` | partial | background, foreground, accent, hover, active | radius | muted, low, half, max |
| `bat` | partial | background, foreground, accent, hover, active | radius | low, charging, full, critical |

"partial" is the honest default: every module supports at least background/foreground, but borders,
radius, or some states may not be honoured by every variant. The manifest narrows this per variant
during implementation; the table above is the architecture-level ceiling.

## 5. UI projection

- Navigation lists all registry modules, grouped by status.
- A module with `none` is visible with an explanatory card (MOD-1), not hidden.
- A module `unavailable` in this shell is listed under "Not available" (only if the manifest knows it).
- Role controls are generated from `supports(moduleId, role)`; there is no static form to drift.
- The Advanced tab shows the full capability report: versions, features, per-module status, reasons.

## 6. Read-only mode UX

```text
Appearance Studio
⚠ Read-only — Serpantinum 2.7.0 is newer than the tested 2.6.x.
  Your settings can be inspected and exported, but not modified.
  [View diagnostics]  [Check for Studio updates]
```

No destructive action is offered. Export remains available because it is read-only.

## 7. Compatibility drift handling

| Drift | Detection | Response |
|---|---|---|
| Upstream adds a module | Registry vs manifest | "detected, not yet supported" |
| Upstream removes a module | Manifest vs registry | Hidden from editor, report in Advanced |
| Upstream changes a key | Apply verification fails | Roll back, report path |
| Upstream renames a face | Preview Loader error | Diagnostic card; other modules unaffected |
| Provider hook disappears | `studio-doctor` / page unreachable | Recovery instructions |
| Config schema changes | Parse/verify failure | Read-only until manifest updated |

## 8. Testing strategy (summary)

| Test | Type |
|---|---|
| Manifest covers every registry module | Unit (data diff) |
| Version boundaries (below, at, above) | Unit with injected versions |
| Feature probes absent/present/unknown | Unit with stubs |
| Unknown module appears as unsupported | Integration |
| Read-only mode blocks writes | Integration |
| Capability report matches UI controls | Snapshot test |

Full strategy in `TESTING-STRATEGY.md`.
