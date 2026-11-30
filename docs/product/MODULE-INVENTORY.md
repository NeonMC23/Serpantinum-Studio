# Canonical Module and Variant Inventory

Sources: `bar/BarModuleRegistry.qml` at `v2.6.0` (`2f62c88c`) and current upstream `141d791`.
Faces are relative to `src/quickshell/bar/`.

## 1. Counts

| Measure | v2.6.0 | Current HEAD |
|---|---:|---:|
| Modules | 15 | 15 |
| Variant blocks | 42 | 43 |
| Face files | 38 | 38 |

Difference: `tray` gained `halloween` at current HEAD. All other modules are unchanged.

Three concepts must not be conflated:

- **Registry entry** — a module type in `types`.
- **Variant block** — an entry in a module's `variants` map, selectable through `styleKey`.
- **Face file** — a QML component; several variants share one face.

`focus`, `vis` and `info` have no variant blocks; they render one implicit face. They are still
registry modules and must appear in the product, marked as having no style picker.

## 2. Inventory

Roles are the **target** after PR-2, not current runtime support. Current runtime has no per-module
colours; every face uses `ThemeBackend` literals.

| Module | Variants (face) | Existing per-module props | Target roles | Upstream need |
|---|---|---|---|---|
| `left` | `button`, `icon`, `christmas` — `faces/left/ActionsFace.qml` | `menuStyle`, `menuItems` | bg, fg, accent, hover | PR-2 |
| `workspaces` | `pills` (`PillsFace`), `numbers` (`NumbersFace`), `pacman` (`PacmanFace`), `morph` (`MorphFace`), `trace` (`TraceFace`), `christmas` (`ChristmasFace`), `christmas-2` (`ChristmasGiftsFace`) | `workspacesStyle`, `workspaceCount`, `hideEmptyWorkspaces`, `perMonitorNumbering` | bg, fg, accent, hover, active | PR-2 |
| `focus` | none — `FocusFace.qml` | none | none (explain) | none |
| `media` | `classic`, `ambient`, `christmas` — `MediaFace.qml` | `mediaStyle`, `mediaWidth`, `mediaShowIcon`, `mediaShowControls`, `mediaInfoMode`, `mediaHideWhenIdle` | bg, fg, accent, hover | PR-2 |
| `vis` | none — `VisFace.qml` | `visBarCount`, `visAlignment`, `visContinuous` | bg, accent | PR-2 |
| `tray` | `default`, `christmas`, `halloween` (current) — `TrayFace.qml` | `trayStyle` | bg, fg | PR-2 |
| `timedate` | `classic` (`ClassicFace`), `material` (`MaterialFace`), `badge` (`BadgeFace`), `pill` (`PillFace`), `christmas` (`ChristmasFace`) | `timeStyle`, `timeShowDate` | bg, fg, accent | PR-2 |
| `info` | none — `InfoFace.qml` | none | none (explain) | none |
| `weather` | `default`, `christmas` — `WeatherFace.qml` | `weatherStyle`, `weatherShowIcon` | bg, fg, accent | PR-2 |
| `sysmon` | `wave`, `circle`, `christmas` — `SysMonFace.qml` | `sysmonStyle`, `sysmonStats`, `sysmonShowDisk` | bg, fg, accent, border, radius | PR-2 |
| `kb` | `button`, `text`, `christmas` — `KbFace.qml` | `kbStyle`, `kbShowIcon` | bg, fg, accent, hover, active, radius | PR-2 |
| `wifi` | `button`, `text`, `christmas` — `WifiFace.qml` | `wifiStyle`, `wifiShowIcon`, `wifiShowName` | bg, fg, accent, hover, active, radius | PR-2 |
| `bt` | `button`, `text`, `christmas` — `BtFace.qml` | `btStyle`, `btShowIcon`, `btShowName` | bg, fg, accent, hover, active, radius | PR-2 |
| `vol` | `button`, `text`, `christmas` — `VolFace.qml` | `volStyle`, `volShowIcon`, `volShowPercent` | bg, fg, accent, hover, active, radius | PR-2 |
| `bat` | `classic`, `minimal`, `text`, `button`, `christmas` — `BatFace.qml` | `batStyle`, `batShowPercent`, `batShowIcon` | bg, fg, accent, hover, active, radius | PR-2 |

Variant count: 3+7+0+3+0+3+5+0+2+3+3+3+3+3+5 = **43** at current HEAD; subtract `halloween` for
**42** at v2.6.0.

## 3. Current styling reality

| Property | Supported today | Where |
|---|---|---|
| Global palette (22 names) | yes | `ThemeBackend.applyColorObject` |
| Bar height, position, style, pills | yes | `bar.*` |
| Radius, opacity, blur | yes | `theme.*` |
| Variant selection | yes | per-module `styleKey` |
| Visibility toggles | yes | `*ShowIcon`, `*ShowName`, `*ShowPercent`, `media*` |
| Per-module background / text / accent | **no** | hardcoded in faces |
| Hover / active colours | **no** | inline `Qt.lighter/darker` |
| Per-module radius | **no** | hardcoded geometry |
| Group colours | **no** | `bar.groupColors` written by Guide but not read by the bar |
| Synthetic states | **no** | `isPreview` demo values only |

## 4. Inventory rules for the next campaign

1. Every module appears in the UI, including `focus` and `info`.
2. Every variant block is listed for its module; variants sharing a face share styling support.
3. A role is shown only if the manifest says the module supports it **and** the installed resolver
   version is present.
4. `halloween` must be accepted from themes and shown when the installed shell exposes it; on
   v2.6.0 it is absent from the style picker but must not be erased from imported documents.
5. `sysmon` remains one module with CPU, RAM, temperature and optional disk indicators.
