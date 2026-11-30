# Themes

Studio themes use the versioned `.sstudio.json` format. The full schema is
`docs/architecture/schemas/sstudio-theme.schema.json`; the normative description is
`docs/architecture/THEME-FORMAT.md`.

## Document shape

```json
{
  "schemaVersion": 1,
  "kind": "serpantinum-studio-theme",
  "metadata": { "name": "Example" },
  "compatibility": { "minShellVersion": "2.6.0" },
  "bar": {
    "scope": "global",
    "global": { "height": 40, "style": "fill" },
    "modules": { "kb": { "background": "#78966C" } },
    "groups": { "g_kb": "#78966C" }
  },
  "theme": { "radius": 8, "elementOpacity": 100 },
  "palette": { "apply": false, "colors": { "base": "#101713" } }
}
```

Required: `schemaVersion`, `kind`, `metadata.name`, and at least one of `bar`, `theme`, `palette`.

## Palette contract

Only the 22 colours actually applied by `ThemeBackend.applyColorObject` are accepted:

`base`, `mantle`, `crust`, `surface0`–`surface2`, `overlay0`–`overlay2`, `text`, `subtext0`,
`subtext1`, `blue`, `sapphire`, `peach`, `green`, `red`, `mauve`, `pink`, `yellow`, `maroon`, `teal`.

`lavender`, `sky`, `flamingo` and `rosewater` appear in Serpantinum's editor but are not applied by the
runtime. Studio rejects them instead of writing inert keys.

Palette data is never applied automatically. `palette.apply` is advisory; the user must tick
"Also apply palette", and a warning is shown when Matugen is active.

## Import

- Maximum size: 256 KiB, checked before parsing.
- Strict schema: unknown keys, duplicate keys, wrong types, out-of-range values and unknown palette
  names are rejected with a path and a reason.
- Unknown module ids are accepted but quarantined: they are never written.
- Legacy Serpantinum themes (`{name, colors}`) are converted in memory to a palette-only document and
  never applied automatically.

## Export

- Always writes the full envelope.
- Includes bar globals, module styles, group colours, theme scalars and, optionally, the palette.
- The file name is chosen by the user; Studio does not derive paths from theme metadata.
- No scripts, URLs, external resources or filesystem references exist in the format.

## Security

A theme is data. Studio never executes it, never loads resources it names, and never uses its strings
as markup or paths. Import produces a previewable plan; only an explicit apply writes configuration.
