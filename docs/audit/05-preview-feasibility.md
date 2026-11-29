# 05 — Preview Feasibility

## 1. What already exists

Serpantinum's Guide already previews real bar modules:

- `guide/bar/modules/BarModulePreview.qml` — a framed container with `Loader`, scaled to fit both bar
  axes, `clip: true`, wallpaper blur/glass background, and input **disabled**
  (`Item { anchors.fill: parent; enabled: false }`).
- `guide/bar/modules/BarPreviewWidget.qml` — the stub `widget` object injected into faces:

```qml
property bool isCompact: false
property string orientation: tab.isSideBar ? "vertical" : "horizontal"
property bool isPreview: true
property bool moduleActive: tab ? tab.visible : false
property var barWindow: ({ startupCascadeFinished: true, isStartupReady: true, isDataReady: true,
                           barOpacity: …, s: …, cs: … })
```

- Faces honour a read-only `isPreview` flag. `BarFaceBase.togglePanel()` returns early in preview, so
  module activation cannot fire from the preview.

**Verdict: PRV-2 (rendering fidelity) is achievable by reuse.** Studio does not need to imitate
modules; it needs to instantiate the real faces with a stub widget, exactly as the Modules tab does.

## 2. Synthetic states: coverage today

`isPreview` does **not** carry a state; each face hardcodes one flattering state [V]:

| Module | Preview behaviour today | States previewable |
|---|---|---|
| `wifi` | forced `Enabled`, SSID `Home-WiFi`, connected icon | 1 of 3 (no disconnected/off) |
| `vol` | forced 65 %, unmuted | 1 of 3 (no mute/low/max) |
| `media` | fake art/playback (`isPreview` branches in `MediaFace`) | 1 of 2–3 |
| `vis` | `previewDemo` animation | demo only |
| `sysmon` | layout forced, metrics from real `SysData` | live values only |
| `bat` | 12 `isPreview` references (layout/animation gating) | live battery only |
| `bt` | 5 references | live adapter only |
| `kb` | 4 references | **live lock state** |
| `timedate`, `weather`, `tray`, `workspaces`, `left`, `focus`, `info` | no `isPreview` usage | live data only |

Consequences:

- **PRV-3 is not supported.** There is no mechanism to request "muted", "charging", "Caps Lock on",
  "disconnected", or "low disk". Hardcoded fake values cannot be switched.
- Some previews leak live data (clock, weather, tray, battery, keyboard locks). That is not a violation
  of isolation (read-only), but it makes preview non-deterministic and sometimes empty (weather).

## 3. Isolation analysis

| Concern | Finding |
|---|---|
| Writes to services | Guarded: `togglePanel` early-returns; volume right-click guarded; sysmon interaction disabled (`enabled: !isPreview`); media actions gated |
| Reads of live services | Present and unavoidable with the current contract (Networking, Audio, UPower, MprisController, SysData, DateTime, Weather) |
| Config mutation | Preview components never call `Config.set*`; editing state is local |
| Registration as live module | Not performed; the stub is passed as `widget`, not registered in `BarModuleRegistry` |

Isolation for **configuration** is therefore structural and safe. Isolation for **data** is not
achieved and cannot be without a state-override contract.

## 4. Required upstream contract (proposal input)

A single additive contract serves both state simulation and per-module styling:

```qml
// BarFaceBase
property var previewState: null          // { muted: true, charging: false, … }
property var paletteOverride: null       // { background, accent, text, hover, active }
```

Faces then read `previewState?.x ?? <current expression>` and route colours through the palette
resolver. Defaults are `null`, so behaviour is unchanged when Studio is absent.

Without (at least) `previewState`, Studio cannot satisfy PRV-3 and must either drop state previews
from V1 or patch faces itself (rejected).

## 5. Preview environments (light / dark / wallpaper)

`ThemeBackend` is a QML singleton. Faces read it directly (410 references). A single preview instance
therefore **cannot** render under a different palette than the live desktop, unless faces accept a
palette object (the `paletteOverride` above).

Practical options:

| Option | Cost | Verdict |
|---|---|---|
| A. Draw a neutral light/dark/wallpaper **frame** behind the real face; face keeps the live palette | Low | Acceptable partial: tests contrast against the frame, not a full re-theme |
| B. Temporarily change the global theme, render, revert | Mutates the live desktop (forbidden) | Rejected |
| C. Refactor faces to accept a palette provider | Same work as per-module styling (shared design) | Recommended **if** the upstream feature is approved |
| D. Drop environment preview from V1 | None | Acceptable fallback |

This must be stated honestly in the UI: a preview under option A is "module on a light surface", not
"module with a light theme".

## 6. Conclusions

| Requirement | Verdict |
|---|---|
| PRV-1 (no config mutation while editing) | Structurally achievable; verify with a diff-based test |
| PRV-2 (real rendering) | Achievable by reusing `BarModulePreview` + `BarPreviewWidget` |
| PRV-3 (semantic state preview) | **Not achievable** without an upstream `previewState` contract |
| PRV-4 (clear "unapplied" state) | UI concern, achievable |
| §6.4 environments | Partially achievable (frame only) without palette indirection |
