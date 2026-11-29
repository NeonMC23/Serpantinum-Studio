# Preview and State Contract

Normative contract for preview instances. Implementation-agnostic; consumed by `ADR-003` and the
capability manifest.

## 1. Principles

1. **Real faces only.** A preview loads the same QML component the live bar loads.
2. **No writes, ever.** Previewing never touches `settings.json`, snapshots, or the theme library.
3. **No service mutation.** Preview code paths must not call setters on Networking, Audio, UPower,
   Mpris, SysData, or any singleton.
4. **Honesty over completeness.** A value that cannot be simulated is shown as **live**, labelled as
   such; a state that cannot be produced is absent from the scenario list.
5. **Containment.** A failing module shows a diagnostic card; it cannot break Guide.

## 2. Preview descriptor

```json
{
  "moduleId": "wifi",
  "variant": "button",
  "scenario": "disconnected",
  "state": { "enabled": true, "connected": false, "ssid": "Home-WiFi", "signal": 0 },
  "palette": {
    "background": "#202D25",
    "foreground": "#D5DED3",
    "accent": "#819B9B",
    "hoverBackground": "#29382E"
  },
  "environment": "dark",
  "reducedMotion": true
}
```

`state` and `palette` may be `null`. `null` means "use the live/default value" and the UI must label
the corresponding values as live.

## 3. Per-module state vocabulary (V1)

All fields are optional. Unknown fields are dropped. Invalid values are clamped and reported.

| Module | Fields | Scenarios | Live-only |
|---|---|---|---|
| `wifi` | `enabled: bool`, `connected: bool`, `ssid: string(≤32)`, `signal: int 0–100`, `secure: bool` | `connected`, `weak`, `disconnected`, `off` | — |
| `bt` | `enabled: bool`, `connected: bool`, `deviceName: string(≤48)` | `connected`, `paired-idle`, `off` | adapter details |
| `vol` | `volume: int 0–100`, `muted: bool` | `muted`, `low`, `half`, `max` | device name |
| `bat` | `percent: int 0–100`, `charging: bool`, `timeRemaining: string(≤16)` | `low`, `charging`, `full`, `critical` | — |
| `kb` | `capsLock: bool`, `numLock: bool`, `layout: string(≤8)` | `default`, `caps`, `num`, `alt-layout` | — |
| `sysmon` | `stats: string[]`, `cpu/ram/temp/disk: number` (0–100, temp 0–120) | `idle`, `load`, `hot`, `disk-full` | — |
| `media` | `title: string(≤96)`, `artist: string(≤64)`, `playing: bool`, `hasArt: bool` | `playing`, `paused`, `idle` | real artwork (never loaded) |
| `workspaces` | `count: int 1–16`, `active: int 0–15`, `occupied: int[]` | `sparse`, `dense` | window titles |
| `vis` | `levels: number[]` (0–1, ≤64 entries) | `silent`, `music`, `speech` | — |
| `timedate` | `time: string(HH:mm)`, `date: string(≤32)` | `morning`, `evening` | — |
| `weather` | — | — | **yes** (real forecast only) |
| `tray` | — | — | **yes** (real tray items) |
| `left` | — | — | **yes** (menu opens are disabled) |
| `focus` | — | — | no rendering state |
| `info` | — | — | no rendering state |

`sysmon` fields map to the enabled sub-indicators (`bar.sysmonStats`, `bar.sysmonShowDisk`); a field
for a disabled indicator is ignored.

## 4. Scenario catalogue rules

- A scenario is a named, complete state bundle; partial bundles are invalid.
- Scenarios are declared in `capabilities.json` per module and shell range, so an older shell never
  offers a state its faces cannot render.
- Each module gets at most six scenarios; `default` always exists.
- A scenario must be visually distinguishable from `default`; otherwise it is removed (honesty).

## 5. Validation

| Rule | Action |
|---|---|
| Unknown key | Drop, record diagnostic |
| Wrong type | Drop field, record diagnostic |
| Number out of range | Clamp, record diagnostic |
| String too long | Truncate, record diagnostic |
| `stats` contains unknown indicator | Drop entry |
| `levels` array > 64 | Truncate |
| Non-plain object | Reject state, fall back to `default` |

Validation is deterministic and side-effect free; it never writes.

## 6. Rendering contract

| Situation | Behaviour |
|---|---|
| Face loads | Render at 1× logical scale inside the preview frame, scaled to fit |
| Face throws | `Loader.Error` → diagnostic card with module, variant, source |
| Module absent from registry | Card: "not available in this Serpantinum version" |
| Module has no visual props | Card: "this module exposes no supported visual properties" (focus, info) |
| Palette override absent | Render live palette; badge **live palette** |
| Field absent from state | Render live value; badge **live** on the preview header |
| Reduced motion | Disable animations, force final states |

## 7. Environments

| Mode | V1 behaviour |
|---|---|
| `dark` / `light` | Frame colour changes; face uses live palette unless `paletteOverride` is present |
| `wallpaper` | Frame uses a read-only blurred thumbnail of the current wallpaper; wallpaper is never read into faces |
| Palette-accurate environment | Available only when the resolver (PR-2) is present; otherwise explicitly unavailable |

The UI must not claim "light theme preview" when it only changed the surrounding frame.

## 8. Isolation checklist (enforced by tests)

- [ ] `settings.json` hash unchanged after an editing session.
- [ ] No snapshot or journal file created by preview.
- [ ] No calls to `Networking.*`, `Audio.*`, `UPower.*`, `MprisController.*` setters from preview paths.
- [ ] No entry added to `BarModuleRegistry` or any singleton.
- [ ] No timers left running after dispose.
- [ ] Preview instances are destroyed on module switch and page unload.

## 9. Capability without PR-3 (mandatory disclosure)

PR-3 is a separate upstream contribution. Until it is present, Studio must not describe previews as
"full", "complete", or "verified".

### 9.1 Available with PR-1 + PR-2 only

- Studio page reachable from Guide; module list and capability gating.
- Real module faces, correct variant, correct geometry and bar context.
- Base-state rendering (not hovered, not pressed, not toggled).
- Candidate colours via `paletteOverride`, including hover/active roles as **stored values**.
- Live values from the running shell for data the face reads (clock, weather, tray, battery, keyboard
  locks, media metadata).
- Upstream's built-in `isPreview` demo values may appear (e.g. Wi-Fi "Home-WiFi", volume 65 %). They
  are upstream constants, not Studio scenarios, and must be labelled **demo state**.

### 9.2 Requires PR-3

- Any selectable scenario in §3 (`muted`, `charging`, `disconnected`, `caps`, `low`, `paused`, …).
- Deterministic previews independent of the user's live system state.
- Per-module state validation and the "simulate state" UI.
- Isolation from live service reads for the fields a scenario covers.

Hover and active **rendered** states are not covered by the current PR-3 field vocabulary. They are an
open item (`ADR-003`): either PR-3 adds a `presentation` flag (`hovered`, `active`) or the UI presents
hover/active as colour swatches only. Until then, Studio must not claim to preview them on the face.

### 9.3 Unavailable or degraded without PR-3

| Capability | State |
|---|---|
| Scenario selector | Visible but disabled, with the exact reason |
| State-dependent appearance review | Unavailable; live/demo values only |
| Contrast check for state-specific roles | Unavailable on the face; swatch only |
| Non-deterministic previews | Possible (live data changes while editing) |
| Weather and tray states | Live-only even with PR-3 |
| PRV-3 acceptance | **Not met** |

### 9.4 Required UI communication

- Badge on the preview header: **Live data** or **Demo state (upstream)** when applicable.
- Disabled scenario control with text: "State simulation requires the Serpantinum preview-state
  contract (PR-3), which is not installed."
- Advanced → Compatibility report: `previewState: absent` and the affected modules.
- When PR-3 is absent, a developer-preview banner appears once per session:
  "Developer preview — colours and layout only; module states are not simulated."
- The word "verified" is reserved for the transaction outcome (`WRITTEN`/`APPLIED`/`VERIFIED`) and
  never used for preview completeness.

### 9.5 Why a developer preview is not a user-facing preview

- It would implicitly claim PRV-3, which is false.
- A style that looks correct in the default state may be unreadable when muted, charging, or
  disconnected; users would apply changes they have never seen in the states that matter.
- Screenshots and documentation would misrepresent the product's core promise.
- It would create support expectations that depend on an unmerged upstream feature.

A developer preview may be published **only** with the banner, the disabled controls, and a release
note stating which requirements are unmet.

## 10. Explicit non-goals

- Simulating notifications, tray menus, weather data, or menu popups.
- Emulating a different Serpantinum version's rendering.
- Rendering at non-1× DPI to "predict" another screen.
- Any preview that requires writing configuration.
