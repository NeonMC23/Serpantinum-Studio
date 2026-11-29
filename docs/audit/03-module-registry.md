# 03 — Bar Module Registry

Source: `src/quickshell/bar/BarModuleRegistry.qml` (singleton `BarModuleRegistry`), v2.6.0 [V].

## 1. Registry entries

15 module types are registered. Each type declares `name`, `icon`, `defaultVariant`, `styleKey`,
`groupable`, `defaultZone`, `face`, and a `variants` map.

| Module id | Variants | Style key | Face (default) | Zone |
|---|---:|---|---|---|
| `left` (Menu) | 3 (button, icon, christmas) | `menuStyle` | `faces/left/ActionsFace.qml` | left |
| `workspaces` | 7 (pills, numbers, pacman, morph, trace, christmas, christmas-2) | `workspacesStyle` | `faces/workspaces/WorkspacesFace.qml` | left |
| `focus` | 0 | — | `faces/focus/FocusFace.qml` | left |
| `media` | 3 | `mediaStyle` | `faces/media/MediaFace.qml` | left |
| `vis` | 0 | — | `faces/vis/VisFace.qml` | center |
| `tray` | 2 | `trayStyle` | `faces/tray/TrayFace.qml` | right |
| `timedate` | 5 (classic, pill, badge, material, christmas) | `timeStyle` | `faces/timedate/TimeDateFace.qml` | center |
| `info` | 0 | — | `faces/info/InfoFace.qml` | center |
| `weather` | 2 | `weatherStyle` | `faces/weather/WeatherFace.qml` | center |
| `sysmon` | 3 (wave, circle, christmas) | `sysmonStyle` | `faces/sysmon/SysMonFace.qml` | right |
| `kb` | 3 | `kbStyle` | `faces/kb/KbFace.qml` | right |
| `wifi` | 3 | `wifiStyle` | `faces/wifi/WifiFace.qml` | right |
| `bt` | 3 | `btStyle` | `faces/bt/BtFace.qml` | right |
| `vol` | 3 | `volStyle` | `faces/vol/VolFace.qml` | right |
| `bat` | 5 | `batStyle` | `faces/bat/BatFace.qml` | right |

38 QML files live under `bar/faces/`; variants frequently share one face implementation and differ
only in parameters (e.g. `timedate/PillFace.qml`, `sysmon/SysMonFace.qml`).

## 2. Composite module: `sysmon`

`sysmon` is **one module exposing multiple indicators**, not four modules:

- Default stats from settings: `bar.sysmonStats` (e.g. `["cpu","ram","temp"]`).
- Optional disk indicator: `bar.sysmonShowDisk` (`SysMonFace.qml:34`, `BarModulesSettings.qml:127`).
- Each indicator is rendered by `SysMonBauble.qml` inside `SysMonFace.qml`.

This matches the product brief's CPU/RAM/Temperature/Storage list only if the brief is read as
"indicators". `05`/`08` treat `sysmon` as a single customization unit whose sub-indicators inherit
its styling.

## 3. Bar composition model

- `bar.modules` is `{ left: [...], center: [...], right: [...] }`; entries are module ids or arrays of
  ids (groups). Groups are a layout concept, not a separate registry type.
- Placement, zones, grouping and drag/reorder live in `guide/bar/general/BarGeneralState.qml` and
  `BarDragBox.qml`.
- `BarModule.qml` instantiates the face via `BarModuleRegistry.faceFile(moduleId, variant)` and provides
  `isSolid`, `distinctPills`, `isCompact`, geometry, opacity.

## 4. Implications for Studio

1. The customization unit is the **module id**, not the module variant. Variant is a style choice and
   must be exposed as a first-class control for modules that have variants.
2. Modules with `0` variants and no settings (`focus`, `info`) have **no upstream visual surface at
   all**; they must still appear in the capability model with an explicit "no supported properties"
   explanation (MOD-1).
3. `sysmon` must not be split into four pseudo-modules in the UI (MOD-3); its sub-indicator list is a
   module-level option.
4. Groups are not a color owner today (F4); Studio must not imply group-level colour precedence until
   the live bar actually consumes it.
