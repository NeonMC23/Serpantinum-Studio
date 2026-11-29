# ADR-003 — Preview Isolation and Synthetic State Contract

| Field | Value |
|---|---|
| Status | Accepted |
| Approved | 2026-11-30 — Q1 + PRS amendment — preview state contract; PRV-3 conditional on PR-3 |
| Date | 2026-11-30 |
| Deciders | Project owner |
| Related | `../PREVIEW-AND-STATE-CONTRACT.md`, G1 `05-preview-feasibility.md` |

## Context

Guide already renders real module faces in `BarModulePreview.qml` with a stub widget
(`BarPreviewWidget.qml`) and input disabled. Faces honour a boolean `isPreview`, but the values they
show are hardcoded per face (Wi-Fi always "Home-WiFi", volume always 65 %, keyboard always live).
Several faces read live services regardless (clock, weather, tray, battery, keyboard locks).

The approved product requires faithful previews **and** selectable semantic states, with a guarantee
that experimentation never mutates the desktop.

## Problem

How can Studio render the shell's real module components, under candidate colours and arbitrary
semantic states, without reading or writing live service state, and without forking any face?

## Requirements

1. Preview must reuse real faces (PRV-2).
2. No configuration writes while previewing (PRV-1).
3. No registration of synthetic values with real services; no calls to setters.
4. Every module exposes the states its rendering genuinely supports; unsupported states are stated.
5. Preview errors are contained to the preview surface.
6. Candidate colours are rendered, not approximated.
7. The mechanism is additive upstream and inert without Studio.

## Alternatives

| # | Option | Assessment |
|---|---|---|
| A | Extend `isPreview` with an injected `previewState` object + `paletteOverride`, keep both on `BarFaceBase` | Chosen |
| B | Replace `isPreview` with a verbose preview context object | Breaking for 38 faces and existing Guide previews; unnecessary |
| C | Studio-side face copies | Rejected: drift, violates fidelity requirement |
| D | Drive preview by toggling real services (mock adapters, fake NetworkManager) | Rejected: affects the desktop, brittle, security-sensitive |
| E | Screenshot-based preview | Not interactive, cannot show states or colours; rejected |

## Decision

Adopt **A**. `isPreview` remains a boolean meaning "this instance is not live". Two optional properties
are added to `BarFaceBase`:

```qml
property var previewState: null      // module-specific synthetic data, see contract
property var paletteOverride: null   // candidate visual roles, see ADR-002
```

Faces read synthetic values with an explicit fallback:

```qml
property bool isMuted: root.previewState && root.previewState.muted !== undefined
    ? root.previewState.muted
    : (isPreview ? false : Audio.defaultSink.audio.muted)
```

When the field is absent, the face falls back to its current behaviour and the UI labels the value
**live**, not synthetic. No face is allowed to invent a synthetic value silently.

### 3.1 Preview descriptor

Studio constructs one descriptor per preview instance:

| Field | Type | Purpose |
|---|---|---|
| `moduleId` | registry id | Identity, capability lookup |
| `variant` | string | Which face variant to load |
| `scenario` | string | Named state bundle (`default`, `muted`, `charging`, …) |
| `state` | object | Validated synthetic fields |
| `palette` | object or null | Candidate roles for `paletteOverride` |
| `environment` | `"dark"` \| `"light"` \| `"wallpaper"` | Frame comparison |
| `reducedMotion` | bool | Disable preview animations |

`state` and `palette` may be `null`. `null` means "use the live/default value", and the UI must label
the value as live. In QML, `descriptor.palette` is passed to the face as `paletteOverride`; the
resolver consults it before `bar.moduleStyles` (ADR-002).

### 3.2 Isolation model

| Boundary | Enforcement |
|---|---|
| Configuration | Preview host has no reference to `StudioConfig`; only `StudioState` (local) |
| Services | `isPreview` gates every setter found in G1; contract tests forbid setter calls in preview paths |
| Registry | Stub widget is passed as `widget`, never registered in `BarModuleRegistry` |
| Process | Same Quickshell process; isolation is by construction, not by sandboxing |
| Filesystem | Preview never touches `settings.json`, snapshots, or the theme library |
| Input | Preview container is `enabled: false`; `togglePanel` early-returns |

Isolation is **asserted by tests**, not assumed: a diff of `settings.json` before/after an editing
session must be empty, and a static grep test checks that preview-mode branches contain no service
setters.

### 3.3 State provider interface

```qml
// StudioPreview (singleton)
function scenarios(moduleId) -> string[]                 // from capability manifest
function stateFor(moduleId, scenario) -> object          // validated, defaults applied
function validate(moduleId, state) -> { ok, errors }     // schema-clamped
```

States are declarative data in the capability manifest, not code. Unknown fields are dropped; invalid
ranges are clamped and reported in **Advanced → Diagnostics**.

### 3.4 Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Loading: select module / theme
    Loading --> Ready: face loaded
    Loading --> Failed: Loader.Error
    Ready --> Ready: scenario or colour change (property updates)
    Ready --> Disposed: navigate away / unload page
    Failed --> Disposed
    Disposed --> [*]
```

- One preview instance per visible editor; switching modules disposes the previous instance.
- Page unload disposes all instances; no timers or animations survive.
- `reducedMotion` is forced when the user has reduced motion enabled.

### 3.5 Failure containment

- `Loader.Error` → diagnostic card with module id, variant, source path, and a "report" affordance.
- A face that throws at construction cannot take down Guide because it is loaded into an isolated
  `Loader` inside the page, and the page itself is loaded behind `StudioFallback.qml`.
- Missing manifest entry → module shown as "preview not available", never a blank card.

### Approval status

**Accepted 2026-11-30 (Q1, PRS-A1).** PRV-3 is explicitly conditional on PR-3. Without PR-3, only
base-state rendering with live or upstream demo data is available: the scenario control is disabled,
values are badged as live/demo, and hover/active cannot be rendered on the face. The UI must say so and
must not claim full preview support (`PREVIEW-AND-STATE-CONTRACT.md` §9).

## Rationale

- Reuses the exact component the desktop uses, so fidelity is structural.
- Additive properties keep upstream Guide previews working and make the PR small.
- Explicit fallback + "live" labelling prevents the most dangerous preview failure: silently showing
  a fake state that the user believes is real.
- Declarative scenarios keep module knowledge in the manifest, not in Studio code.

## Consequences

### Positive

- PRV-1/2 satisfied by construction; PRV-3 becomes possible.
- Same contract powers Guide's own module previews once merged.
- Capability manifest doubles as preview documentation.

### Negative / costs

- Touches every face that exposes a state (wifi, bt, vol, bat, kb, sysmon, media, workspaces, vis,
  timedate).
- Some modules (weather, tray) remain live-only; this must be visible in the UI.
- `paletteOverride` requires the resolver (ADR-002) to be present; without it, colour preview falls
  back to the live palette and must say so.

## Security and reliability implications

- Preview data is untrusted input from themes only in the sense that a theme may carry `previewState`
  defaults; it is schema-validated and never executed.
- No file paths, URLs, or code in state objects.
- A malformed state cannot crash the bar: it is consumed by a preview-only instance.

## Rejected alternatives

B breaks compatibility; C duplicates rendering; D mutates the desktop; E is not a preview.

## Open questions

- Should `previewState` be part of the theme document (saved showcase states) or Studio-only? V1:
  Studio-only; themes never carry preview states.
- Does `BarPreviewWidget` need `paletteOverride` plumbing, or is `BarModule` sufficient? Implementation
  detail, resolved in PR-3.
- Weather/tray: accept live-only, or add synthetic fields later? V1 accepts live-only, documented.

## Evidence

- G1 `05-preview-feasibility.md` §1–3 (infrastructure, hardcoded states, isolation).
- `guide/bar/modules/BarModulePreview.qml`, `BarPreviewWidget.qml`.
- `isPreview` guards: `BarFaceBase.togglePanel`, `VolFace`, `SysMonFace`, `MediaFace`.

## Implementation implications

- PR-3 adds the two properties, documents the state vocabulary, and converts hardcoded `isPreview`
  literals into defaults.
- Studio ships the scenario catalogue in `capabilities.json` and a validator in QML.
- Tests: config-diff isolation, per-module scenario rendering, Loader error injection.
