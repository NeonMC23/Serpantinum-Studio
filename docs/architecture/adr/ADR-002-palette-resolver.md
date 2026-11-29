# ADR-002 — Palette Resolver and Styling Precedence

| Field | Value |
|---|---|
| Status | Accepted |
| Approved | 2026-11-30 — Q1 + Q5 — resolver contract; key name conditional on upstream acceptance and capability detection |
| Date | 2026-11-30 |
| Deciders | Project owner |
| Related | `../CONFIGURATION-OWNERSHIP.md`, G1 `04-capability-matrix.md`, `07-integration-proposal.md` |

## Context

Upstream v2.6.0 has no per-module colour mechanism. Faces contain 410 `ThemeBackend.*` references,
126 inline `Qt.lighter/darker` derivations, 29 `accentColor` and 18 `textColor` sites, all hardcoded
(G1 F1). `bar.groupColors` is written by the Guide but read only by the Guide's drag box.

The installed environment contains a two-file prototype: `BarFaceBase.moduleColor(role, fallback,
moduleKey)` plus a `KbFace` call site. It proves the shape but covers one role on one module.

The approved product requires registry-complete per-module customization without breaking semantic
states or existing themes.

## Problem

Where should per-module visual values be resolved, how should they be stored, and what wins when
several layers define the same property — without duplicating the shell's colour logic in Studio?

## Requirements

1. Per-module roles: background, foreground, accent, border, hover and active variants, radius.
2. Existing themes, Matugen, and user palettes must keep working unchanged when no override exists.
3. Precedence must be explicit, testable, and documented for users.
4. Faces must opt in mechanically; no central file listing every module's literals.
5. Future modules must gain support by using the resolver, not by editing Studio.
6. Preview must be able to inject a candidate palette without writing configuration.

## Alternatives

| # | Option | Assessment |
|---|---|---|
| A | Resolver in `BarFaceBase`, roles from `bar.moduleStyles`, fallback to legacy expression | Chosen |
| B | Studio re-implements faces with its own colours | Rejected: forks rendering, drifts, violates PRV-2 |
| C | Global palette only, remap semantic slots per module | Impossible: one palette cannot give 15 modules different colours |
| D | Per-face settings keys (`kbBg`, `wifiBg`, …) | Explodes the config surface; every new module needs new keys; inconsistent with role model |
| E | Resolver as a separate singleton consumed by faces | Viable, but faces already inherit `BarFaceBase`; a second import path adds coupling |

## Decision

Introduce a **role-based resolver** in `BarFaceBase`, backed by a pure-function module
`ModuleStyle.js`, reading:

- `bar.moduleStyles.<moduleId>.<role>` (Studio-managed, new);
- `bar.groupColors.<groupId>` (existing key, made effective for `background` only);
- the face's legacy expression as the final fallback.

Faces replace literals with `root.styleColor(role, fallback)` and
`root.styleColor(role, state, fallback)`.

### 3.1 Role vocabulary (V1)

| Role | Type | Notes |
|---|---|---|
| `background` | colour | Base surface |
| `foreground` | colour | Text/icon over `background`; derived by contrast if absent |
| `accent` | colour | State/indicator colour (active Wi-Fi, playing media…) |
| `border` | colour | Optional outline where the face supports one |
| `hoverBackground` | colour | Derived from `background` if absent |
| `hoverForeground` | colour | Derived from `hoverBackground` if absent |
| `activeBackground` | colour | Pressed/toggled state |
| `activeForeground` | colour | Derived from `activeBackground` if absent |
| `radius` | number 0–32 | Optional; faces that hardcode geometry may ignore it |

Per-module opacity is **not** in V1: faces derive opacity locally and the visual result would be
unpredictable. It is a documented limitation, not a hidden control.

### 3.2 Precedence (highest first)

1. **State override** — `hoverBackground`, `activeBackground`, and their foregrounds.
2. **Module override** — `bar.moduleStyles[moduleId][role]`.
3. **Group background** — `bar.groupColors[groupId]`, only for `background`.
4. **Legacy face expression** — the existing `ThemeBackend`-based value.

Rationale: state is the most specific intent; module beats group; group only ever supplied a surface
colour in upstream UI; the global palette remains the default through the legacy expression. There is
no separate "theme layer" object, because a Studio theme is a saved set of module/global values, not a
runtime layer.

### 3.3 Resolver API

```qml
// BarFaceBase
function styleColor(role, fallback)              // base state
function styleColor(role, state, fallback)       // state: "base" | "hover" | "active"
function styleValue(role, fallback)              // numbers (radius)

// ModuleStyle.js (pure)
resolve({ role, state, moduleId, groupId, moduleStyles, groupColors, palette, override })
contrastForeground(background, palette)
deriveState(base, state, palette)
```

Resolution is cached per `configRevision` and per module/role; no per-frame allocations.

`groupId` is added to `BarModule` by PR-2 (currently only `isGrouped` exists), and is derived from the
bar layout model.

### 3.4 Face migration pattern

```qml
// before
accentColor: root.festiveFill(isActive ? ThemeBackend.blue : ThemeBackend.surface0, isActive)

// after
accentColor: root.styleColor("accent", isActive ? "active" : "base",
    root.festiveFill(isActive ? ThemeBackend.blue : ThemeBackend.surface0, isActive))
```

Mechanical, one call site at a time, with the original expression preserved as fallback.

### Approval status

**Accepted 2026-11-30 (Q1, Q5).** `bar.moduleStyles` is the approved target key, subject to upstream
acceptance of PR-2 and runtime capability detection. If upstream selects a different name, Studio maps
to it internally and the theme format remains key-agnostic.

## Rationale

- The resolver lives where faces already look for shared behaviour; no new import graph.
- Storing values under `bar.moduleStyles` keeps them in the shell's own configuration, so styling is
  real to Serpantinum and survives Studio's absence.
- Role names describe intent, not module internals, so new modules adopt them without Studio changes.
- Fallback-first migration makes regressions attributable and reversible per call site.

## Consequences

### Positive

- One precedence implementation, testable with pure functions.
- Existing users see byte-identical rendering until an override exists.
- Studio's editor is generated from the role vocabulary and capability manifest.

### Negative / costs

- PR-2 is broad: ~30 face files, ~47 colour call sites, plus `groupId` plumbing.
- Some faces cannot honour `radius` without geometry changes; capability must mark them partial.
- `groupColors` semantics become real for the first time; Guide's existing UI must stay truthful.

## Security and reliability implications

- Values are validated as colours/ranges before ever reaching the resolver (theme import + apply).
- JSON keys are module ids from the registry; unknown ids are ignored by the resolver.
- No dynamic code, no expression evaluation, no string-to-colour beyond strict hex parsing.
- A malformed override falls back rather than failing the bar.

## Rejected alternatives

B duplicates 38 faces; C cannot express per-module identity; D multiplies keys and blocks new modules;
E adds a parallel inheritance path for no benefit.

## Open questions

- Does `radius` belong in `moduleStyles` or in a future `bar.moduleGeometry`? V1 keeps it in the same
  object, marked partial per module.
- Should `border` be exposed in V1 if only a few faces draw borders? Capability-gated per module.
- Key name confirmation: `bar.moduleStyles` (preferred) vs reusing the orphan `moduleColors`.

## Evidence

- G1 `04-capability-matrix.md` §3 (counts), §5 (cost estimate).
- G1 `01-upstream-reference.md` §3 (installed prototype).
- Installed prototype: `BarFaceBase.moduleColor` + `KbFace` hook.

## Implementation implications

- PR-2 is split into: (a) resolver + `groupId` + no-op fallback + an optional `override` argument
  used by preview (ADR-003); (b) per-module routing commits by module family; (c) docs +
  golden-image fixtures.
- Studio must not write `bar.moduleStyles` unless `BarStyleResolver.available` is true
  (`ADR-006`).
- The prototype key `bar.moduleColors` is **not** adopted; it is legacy user data and is ignored
  unless a future explicit migration is approved.
