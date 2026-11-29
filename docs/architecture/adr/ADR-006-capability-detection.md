# ADR-006 — Capability Detection and Compatibility Model

| Field | Value |
|---|---|
| Status | Accepted |
| Approved | 2026-11-30 — G2 finalization — architecture package |
| Date | 2026-11-30 |
| Deciders | Project owner |
| Related | `../COMPATIBILITY-MODEL.md`, `../CONFIGURATION-OWNERSHIP.md`, G1 `08-fr-traceability.md` |

## Context

V1 must cover every registered bar module, but modules differ radically: `workspaces` has seven
variants and no colours, `focus` has no visual surface, `sysmon` is one module with four indicators,
and per-module colours only exist if the upstream resolver (PR-2) is present. The shell version, the
integration method, and the feature set can each vary independently.

The specification forbids presenting unsupported controls as functional and requires safe behaviour on
unknown versions.

## Problem

How does Studio know, at runtime, which module properties it may expose and write — without assuming a
single shell version, and without a central file that has to be edited for every new module?

## Requirements

1. Property-level and module-level capability, not one global "supported" flag.
2. Four honest states: unavailable, detected-but-uncustomizable, partial, full.
3. Safe behaviour on older, newer, unknown, and modified shells.
4. New modules must degrade gracefully without a Studio release.
5. Capabilities must drive the UI (controls are generated, not hardcoded).
6. Detection must be testable without installing multiple shells.

## Alternatives

| # | Option | Assessment |
|---|---|---|
| A | Version-ranged manifest + optional feature probes + registry intersection | Chosen |
| B | Probe by attempting a write and observing the result | Mutates user config; unacceptable |
| C | Parse upstream QML to infer support | Brittle, slow, privileged; rejected |
| D | Hardcode one supported version | Breaks on every update; violates MOD-1 |
| E | Ask upstream for a formal capability API | Ideal, but not available in V1; the manifest emulates it |

## Decision

Adopt **A**. Capability is computed from four inputs:

1. **Shell version** — `src/version.txt` (e.g. `2.6.0`).
2. **Feature probes** — optional singletons added by the upstream PRs:
   - `BarStyleResolver.version` (PR-2) → per-module roles.
   - `PreviewContract.version` (PR-3) → synthetic states.
   - Provider presence is implicit (Studio is only reachable through it) and confirmed by
     `studio-doctor`.
3. **Registry intersection** — `BarModuleRegistry.types` keys against the manifest.
4. **Manifest** — shipped with Studio, keyed by module and property, with the features it requires.

### 3.1 Manifest shape

```json
{
  "manifestVersion": 1,
  "shell": { "min": "2.6.0", "testedMinor": "2.6" },
  "global": {
    "bar.height": { "requires": [] },
    "bar.style": { "requires": [] },
    "theme.borderRadius": { "requires": [] },
    "theme.colors": { "requires": [], "optIn": true }
  },
  "modules": {
    "kb": {
      "status": "partial",
      "variants": ["button", "icon", "christmas"],
      "roles": ["background", "foreground", "accent", "hoverBackground", "activeBackground"],
      "geometry": ["radius"],
      "previewStates": ["default", "caps", "num", "alt-layout"],
      "requires": { "barStyleResolver": 1, "previewState": 1 }
    },
    "focus": {
      "status": "none",
      "variants": [],
      "roles": [],
      "previewStates": [],
      "requires": {}
    }
  }
}
```

### 3.2 Resolution algorithm

```mermaid
flowchart TD
    V[read shell version] --> M{below min?}
    M -->|yes| RO[read-only: unsupported shell]
    M -->|no| N{minor newer than testedMinor?}
    N -->|yes| RO2[read-only: untested shell]
    N -->|no| P[probe features]
    P --> R[intersect registry with manifest]
    R --> U{module in registry?}
    U -->|no| X[unavailable]
    U -->|yes| S{manifest status}
    S -->|none| NC[detected, uncustomizable]
    S -->|partial/full| F{required features present?}
    F -->|no| LIM[partial: only feature-free roles]
    F -->|yes| OK[full or partial as declared]
```

For each property, Studio asks `StudioCaps.supports(moduleId, role)`. The editor builds controls from
that answer; an unsupported role cannot be rendered by mistake because it has no descriptor.

### 3.3 Status taxonomy

| Status | Meaning | UI |
|---|---|---|
| `unavailable` | Module not registered in this shell | Listed under "Not available here", no controls |
| `none` | Registered, no visual properties (`focus`, `info`) | Informational card, no controls |
| `partial` | Some roles or variants supported; others not | Only supported controls; "why" tooltip |
| `full` | All manifest roles/variants supported | Full editor |

### 3.4 Read-only mode

Triggered by: shell below `min`, shell minor above `testedMinor`, missing resolver feature, provider/version
mismatch, unparsable `settings.json`, or an active transaction conflict.

In read-only mode Studio:

- shows current applied values and a compatibility report;
- disables editing and Apply;
- still allows export of the current state (read-only inspection is useful);
- links to diagnostics with exact reasons and versions.

### 3.5 Unknown modules

A module present in the registry but absent from the manifest is shown as "detected, not yet
supported" — visible, honest, no controls. This keeps MOD-1 true without requiring a Studio release for
every upstream addition.

### 3.6 Manifest lifecycle

- The manifest is versioned independently of the Studio package (`manifestVersion`).
- Adding a module or role is a data change, testable without QML changes.
- Removing a role is a breaking change and requires a migration note.

## Rationale

- Runtime probes are exact where the upstream feature exists, and avoid guessing.
- A manifest keeps module knowledge as data, not code, so tests can diff it against the registry.
- Read-only on untested versions is the only defensible behaviour for a tool that writes someone
  else's configuration.

## Consequences

### Positive

- No fake controls: the UI is a projection of capabilities.
- Adding a module is a manifest entry plus face work, not editor surgery.
- Compatibility failures are explicit, not silent.

### Negative / costs

- `testedMinor` must be raised deliberately with each shell release; users on a brand-new shell get
  read-only until Studio updates. This is intentional friction.
- Probes depend on upstream singletons being named as agreed in PR-2/PR-3.
- The manifest must be kept truthful; a wrong entry is worse than a missing one.

## Security and reliability implications

- No write probing: detection never mutates configuration.
- Version parsing is strict and failure-safe (unparsable → read-only).
- The manifest is local data, validated at load; a corrupted manifest triggers read-only mode rather
  than partial support.
- Codes and strings from the registry are display-only.

## Rejected alternatives

B risks user data; C is brittle and effectively reverse-engineering; D breaks on updates; E is
desirable but unavailable, and the manifest is compatible with a future upstream API.

## Open questions

- Should `testedMinor` allow a "compatible patch range" (e.g. `2.6.x`) instead of exact? V1: exact minor (`"2.6"`), any patch
  within it is accepted.
- Should Studio offer an "enable untested writes" expert toggle? No — violates SAF-4.
- Who updates the manifest after upstream releases? Project maintainer, covered by the release checklist.

## Evidence

- G1 `03-module-registry.md` (15 types, variants, composite sysmon).
- G1 `04-capability-matrix.md` (which properties exist).
- G1 `08-fr-traceability.md` (MOD-1, MOD-3, SAF-4).
- Upstream `version.txt`, `BarModuleRegistry.types`.

## Implementation implications

- `StudioCaps` singleton: loads manifest, probes features, exposes `supports()`, `status()`, `report()`.
- Editor components are generated from descriptors, not hand-written per module.
- CI test: manifest ∪ registry diff; every registry module must have an entry (even `status: none`).
