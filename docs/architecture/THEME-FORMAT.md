# Theme Format — `.sstudio.json` v1

Schema artifact: [`schemas/sstudio-theme.schema.json`](schemas/sstudio-theme.schema.json) (JSON Schema
2020-12).

## 1. Purpose and boundary

A Studio theme is a **portable, declarative visual document**. It is not a script, a patch, a QML
fragment, or a configuration dump. It describes:

- bar-level visual properties Studio manages;
- per-module visual roles;
- optionally, a palette bundle.

It does **not** carry behaviour, keybinds, layout, modules placement, autostart, or any value Studio
does not manage.

## 2. Document shape

```json
{
  "schemaVersion": 1,
  "kind": "serpantinum-studio-theme",
  "metadata": { "name": "Example Theme", "description": "…" },
  "compatibility": { "minShellVersion": "2.6.0", "testedShellVersions": ["2.6.0"] },
  "bar": {
    "scope": "global",
    "global": { "height": 40, "style": "fill", "distinctPills": false },
    "modules": {
      "kb": { "background": "#78966C", "foreground": "#101713", "radius": 10 },
      "wifi": { "accent": "#819B9B", "hoverBackground": "#29382E" }
    },
    "groups": { "g_kb": "#78966C" }
  },
  "theme": { "radius": 8, "elementOpacity": 100, "blurBackground": false, "blurStyle": "blur" },
  "palette": {
    "apply": false,
    "colors": { "base": "#101713", "text": "#D5DED3", "green": "#78966C" }
  }
}
```

Required: `schemaVersion`, `kind`, `metadata.name`, plus at least one of `bar`, `theme`, `palette`.

## 3. Field rules

| Field | Rule |
|---|---|
| `schemaVersion` | Exactly `1`. Other values are rejected with a version message. |
| `kind` | Exactly `serpantinum-studio-theme`. |
| `metadata.name` | 1–64 chars, no control characters. Display-only. |
| `metadata.description/author/createdWith` | Optional, ≤ 280/64/64, no control characters. Never linkified or rendered as markup. |
| `compatibility.minShellVersion` | Semver `x.y.z`. If the installed shell is older, the theme can be inspected but not applied. |
| `compatibility.testedShellVersions` | Informational list, ≤ 8. |
| `compatibility.requiresFeatures` | `barStyleResolver`, `groupColorsLive`, `previewState`. Missing feature → partial import with explicit report. |
| `bar.scope` | `"global"` only in v1. Reserved for future per-monitor scopes. |
| `bar.global.*` | `height` 24–96, `style` `fill|solid`, `distinctPills` bool. |
| `bar.modules.<id>` | Id pattern `^[a-z][a-z0-9-]{1,23}$`; ≤ 64 modules; roles as defined by ADR-002; `radius` 0–32. |
| `bar.groups.<id>` | `g_` prefix; ≤ 64; colour only. |
| `theme.*` | Maps to `theme.borderRadius`, `theme.elementOpacity`, `theme.blurBackground`, `theme.blurStyle`. |
| `palette.apply` | Advisory only. Studio **always** requires explicit confirmation to write palette data. |
| `palette.colors` | Subset of the 22 palette names actually applied by `ThemeBackend`; colour values only. Editor-only names (`sky`, `lavender`, `flamingo`, `rosewater`) are rejected because Serpantinum does not apply them. |

### 3.1 Palette contract (exact 22)

Only the 22 names below take effect at runtime: `ThemeBackend.applyColorObject` maps them onto its
properties (`text`/`subtext0`/`subtext1` are stored in the internal `_text`/`_subtext0`/`_subtext1`
slots). The Studio schema accepts exactly this set and rejects anything else.

| Group | Names |
|---|---|
| Surfaces (9) | `base`, `mantle`, `crust`, `surface0`, `surface1`, `surface2`, `overlay0`, `overlay1`, `overlay2` |
| Text (3) | `text`, `subtext0`, `subtext1` |
| Accents (10) | `blue`, `sapphire`, `peach`, `green`, `red`, `mauve`, `pink`, `yellow`, `maroon`, `teal` |

**Editor-only, rejected by Studio:** `lavender`, `sky`, `flamingo`, `rosewater`. The upstream palette
editor exposes 26 keys, but `applyColorObject` never reads these four, so writing them would be a
no-op that the shell silently ignores. Studio rejects them with the reason "not applied by
Serpantinum's runtime palette".

**Relationship to the resolver (ADR-002):** the 22 colours are the fallback layer. Module roles
(`background`, `foreground`, `accent`, …) override them per module; the resolver introduces no new
palette names. Matugen feeds the same 22 slots, so a module override behaves identically under a static
theme and a dynamic palette.

## 4. Validation pipeline

```mermaid
flowchart LR
    F[file] --> S{size ≤ 256 KiB}
    S -->|no| R1[reject: too large]
    S -->|yes| P[JSON.parse]
    P -->|error| R2[reject: malformed]
    P --> J{shape check}
    J -->|legacy name+colors| L[legacy converter]
    J -->|studio doc| SC[schema validation]
    SC -->|errors| R3[reject: list of paths]
    SC --> SEM[semantic validation]
    SEM -->|unknown module| W1[warn: unsupported module]
    SEM -->|unknown palette key| R3
    SEM --> C[compatibility check]
    C -->|older shell| RO[read-only import]
    C --> A[apply plan]
```

Stages:

1. **Size gate** — 256 KiB maximum, enforced before parsing.
2. **Parse** — `JSON.parse` only; duplicate keys are rejected by a small duplicate-key scanner, because
   `JSON.parse` silently keeps the last one.
3. **Shape detection** — `{name, colors}` or `{colors}` is treated as a legacy Serpantinum palette and
   converted in memory to a palette-only Studio document.
4. **Schema validation** — strict `additionalProperties: false`; every error is reported as a JSON
   path plus a human message.
5. **Semantic validation** — module ids are checked against the installed registry; unknown ids are
   kept but marked unsupported and never applied. Unknown palette keys are rejected.
6. **Compatibility** — `minShellVersion`, `requiresFeatures`; produces `full`, `partial`, or
   `read-only`.
7. **Plan** — no writes; the import result is a previewable theme.

## 5. Unknown-key policy

| Location | Policy |
|---|---|
| Any object | Rejected (`additionalProperties: false`) |
| Unknown module id | Accepted, flagged unsupported, not applied |
| Unknown role | Rejected |
| Unknown top-level field | Rejected, while `$schema` is tolerated |
| Future `schemaVersion` | Rejected with "created by a newer Studio" |

Strict rejection is chosen because silent dropping makes themes non-reproducible and hides author
mistakes.

## 6. Migration policy

- v1 is the only accepted version now.
- A future v2 must ship a documented migration `v2 → v1` for import, or accept v1 documents unchanged.
- Migration never runs code and never fetches data.
- Documented migrations are pure functions over the JSON tree, with fixture tests.

## 7. Legacy palette-only themes

Upstream ships `{ "name": "Dracula", "colors": {…} }`. Studio accepts this shape as a **palette-only**
document:

- No module styles, no bar properties.
- The palette is offered, never auto-applied.
- The import result explicitly says "legacy palette-only theme; no bar styling included".
- Studio does not write back into `assets/themes`; exports are always `.sstudio.json`.

## 8. Examples

### 8.1 Valid

```json
{
  "schemaVersion": 1,
  "kind": "serpantinum-studio-theme",
  "metadata": { "name": "Mossy Bar", "author": "example" },
  "bar": { "modules": { "kb": { "background": "#78966C", "foreground": "#101713" } } }
}
```

### 8.2 Invalid — code smuggling

```json
{ "schemaVersion": 1, "kind": "serpantinum-studio-theme",
  "metadata": { "name": "x" },
  "bar": { "modules": { "kb": { "background": "#78966C", "script": "rm -rf ~" } } } }
```

Rejected: unknown property `bar.modules.kb.script`.

### 8.3 Invalid — colour format

```json
{ "schemaVersion": 1, "kind": "serpantinum-studio-theme",
  "metadata": { "name": "x" },
  "bar": { "modules": { "kb": { "background": "red" } } } }
```

Rejected: `background` fails `^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$`.

### 8.4 Invalid — external resource intent

```json
{ "schemaVersion": 1, "kind": "serpantinum-studio-theme",
  "metadata": { "name": "x", "description": "https://evil.example/theme.png" },
  "bar": { "global": { "height": 40 } } }
```

Accepted as data, but the description is displayed as inert text; Studio never fetches, renders, or
linkifies it. There is **no** field in the format that accepts a resource location.

### 8.5 Invalid — wrong version

```json
{ "schemaVersion": 2, "kind": "serpantinum-studio-theme", "metadata": { "name": "x" } }
```

Rejected: `schemaVersion` must be 1; message: "created by a newer Studio or unsupported format".

## 9. Export rules

- Always write the full envelope, even when only one module is styled.
- `metadata.createdWith` records the Studio version.
- `compatibility.minShellVersion` is the running shell's version.
- Palette is included only if the user ticks "include palette"; `palette.apply` is `false` by default.
- File name: `<slug>.sstudio.json`; no path components from user input.

## 10. Relationship to the upstream theme format

| Aspect | Upstream | Studio |
|---|---|---|
| File | `assets/themes/*.json`, `{name, colors}` | `.sstudio.json`, versioned envelope |
| Palette editor | Guide Theme tab | None; palette is imported/exported, not edited here |
| Apply path | `ThemeTabState.applyPreset` | Studio transaction, palette only with explicit consent |
| Ownership | Serpantinum | Studio document, applied to managed keys |

Studio never creates a second palette editor and never writes `theme.activePreset`.
