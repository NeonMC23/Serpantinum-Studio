# ADR-004 — Theme Envelope and JSON Schema

| Field | Value |
|---|---|
| Status | Accepted |
| Approved | 2026-11-30 — G2 finalization — architecture package |
| Date | 2026-11-30 |
| Deciders | Project owner |
| Related | `../THEME-FORMAT.md`, `../schemas/sstudio-theme.schema.json`, G1 `06-config-theme-runtime.md` |

## Context

Serpantinum themes are loose `{name, colors}` JSON files (96 shipped, one empty). The Guide loads them
through an external sorter script and applies them by writing `theme.colors` plus `activePreset`, then
recolouring live. There is no schema, no version, no validation, and no concept of bar styling.

Studio needs a portable document that carries bar styling, optional palette data, and compatibility
metadata — without becoming a second palette editor or an import path for executable content.

## Problem

What file format allows a Studio user to export a complete bar appearance, import it elsewhere, and be
certain that nothing in the file can execute, fetch, or escape its declared scope?

## Requirements

1. Versioned, documented, schema-validated.
2. Carries per-module roles, bar properties, optional palette.
3. Strict allowlist; no URLs, paths, scripts, or external assets.
4. Bounded size and bounded collections.
5. Distinguishes bundle palette, active palette, and user-requested palette application.
6. Legacy palette-only themes import gracefully.
7. Forward compatibility without silent acceptance of unknown semantics.

## Alternatives

| # | Option | Assessment |
|---|---|---|
| A | Versioned envelope + JSON Schema 2020-12 + strict rejection | Chosen |
| B | Reuse upstream `{name, colors}` and add optional keys | No versioning, no way to reject unknown keys, collides with upstream semantics |
| C | TOML/YAML | Extra parser dependency, no schema tooling parity, no benefit |
| D | Directory bundle with assets | External resources and path traversal risk; explicitly out of V1 |
| E | Signed themes | Key distribution and UX not justified in V1; can be layered later |

## Decision

Adopt `.sstudio.json` with `schemaVersion: 1`, `kind: "serpantinum-studio-theme"`, and the structure
defined in `THEME-FORMAT.md`:

```json
{
  "schemaVersion": 1,
  "kind": "serpantinum-studio-theme",
  "metadata": { "name": "Example" },
  "compatibility": { "minShellVersion": "2.6.0" },
  "bar": { "global": { "height": 40 } },
  "palette": { "apply": false, "colors": { "base": "#101713" } }
}
```

Validation is a four-stage pipeline: size → parse (with duplicate-key detection) → JSON Schema →
semantic/compatibility. Unknown keys are rejected. Unknown module ids are accepted but quarantined
(never applied). Palette data is inert until an explicit user action.

### 3.1 Palette contract

The palette block is limited to the **22 colours actually applied** by `ThemeBackend.applyColorObject`:
`base`, `mantle`, `crust`, `surface0`–`surface2`, `overlay0`–`overlay2`, `text`, `subtext0`,
`subtext1`, `blue`, `sapphire`, `peach`, `green`, `red`, `mauve`, `pink`, `yellow`, `maroon`, `teal`.

The Guide editor exposes four additional names (`lavender`, `sky`, `flamingo`, `rosewater`) that the
runtime ignores. Studio rejects them rather than writing inert keys. This keeps the schema and runtime
in exact agreement (verified against the v2.6.0 source on 2026-11-30).

The resolver (ADR-002) consumes these 22 slots only as fallbacks; it does not define new palette names.

## Rationale

- Strictness is a feature: a theme either reproduces exactly or fails with a precise reason.
- Schema 2020-12 is widely supported by editors and CI, and can be published as a URL for authoring.
- The envelope separates "what the bar looks like" from "which palette the author happened to use".
- Legacy conversion avoids breaking the 96 existing presets while keeping exports unambiguous.
- No asset references means the security surface is bounded to JSON parsing and validation.

## Consequences

### Positive

- Deterministic import/export; reproducible across machines.
- Palette application is always an explicit, separate consent.
- Future modules can appear in themes without a Studio release (quarantined until supported).
- Schema doubles as documentation for third-party theme authors.

### Negative / costs

- Authors cannot embed preview images or fonts; out of V1 by design.
- Strict rejection may frustrate users with hand-edited files; error messages must be precise and
  actionable.
- A schema bump requires migration tooling and fixtures.

## Security and reliability implications

- 256 KiB cap before parsing; 64 modules/groups; strings capped; 8-entry arrays.
- No field accepts a URL, filesystem path, MIME type, or binary payload.
- Metadata strings are displayed as inert text and never linkified or rendered as markup.
- Duplicate JSON keys are rejected (prevents parser-differential tricks).
- Unknown keys rejected (prevents smuggling future behaviour).
- Import never writes; it produces a previewable plan.

## Rejected alternatives

B lacks versioning and allowlisting; C adds dependencies for no gain; D reintroduces resource loading
and traversal; E is premature and does not solve integrity against a malicious author anyway.

## Open questions

- Should author identity be a free string or a future signed identity? V1: free string, display-only.
- Should `bar.modules` accept `null` to mean "clear module styling"? V1: `{}` means clear; `null`
  rejected to keep types unambiguous.
- Do we need an `icon`/`preview` field for the theme browser? V1 no; the preview is generated live.

## Evidence

- G1 `06-config-theme-runtime.md` §4 (preset format, sorter, one empty file).
- G1 `04-capability-matrix.md` §1–2 (the properties a theme may carry).
- G1 `DECISIONS.md` D-001 (upstream package context).

## Implementation implications

- The validator is a hand-written QML/JS module (no runtime dependency), tested against the published
  schema using a CI-only Python validator.
- Fixtures: 1 valid, 1 legacy, ≥ 10 invalid, 1 future-version, 1 oversized.
- Export always writes the envelope, never a bare `{name, colors}`.
