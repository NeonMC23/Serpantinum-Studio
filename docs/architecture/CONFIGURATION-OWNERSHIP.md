# Configuration Ownership

## 1. Ownership statement

Studio does not own `settings.json`. Serpantinum owns the file and every key in it. Studio owns a
**declared subset of paths** inside that file, writes them only after validation and a snapshot, and
never touches any path outside the manifest below.

This is the difference between "an app with a config file" and "an extension that edits someone else's
config": the second requires path-scoped, reversible writes.

## 2. Managed paths

| Path | Type / range | Capability gate | Written when | Restored by snapshot |
|---|---|---|---|---|
| `bar.moduleStyles.<moduleId>.<role>` | colour / number | `barStyleResolver` ≥ 1 | Apply module or theme | yes |
| `bar.groupColors.<groupId>` | colour | `groupColorsLive` | Apply theme (optional) | yes |
| `bar.height` | int 24–96 | always | Apply theme / bar section | yes |
| `bar.style` | enum `fill`,`solid` | always | Apply theme / bar section | yes |
| `bar.distinctPills` | bool | always | Apply theme / bar section | yes |
| `theme.borderRadius` | int 0–32 | always | Apply theme / bar section | yes |
| `theme.elementOpacity` | int 0–100 | always | Apply theme / bar section | yes |
| `theme.blurBackground` | bool | always | Apply theme / bar section | yes |
| `theme.blurStyle` | enum `blur`,`liquid` | always | Apply theme / bar section | yes |
| `theme.colors.<name>` | colour — exactly the 22 applied names (`THEME-FORMAT.md` §3.1) | always, **opt-in per apply** | Only when user chooses "apply palette" | yes |
| `theme.activePreset` | string | never written | — | — |
| `theme.matugen` | bool | never written | — | — |

`theme.activePreset` and `theme.matugen` are **never** written by Studio. Doing so would silently
change the user's theme workflow and contradict the approved Matugen rules.

## 3. Explicitly unmanaged (never written)

- `bar.modules`, `bar.monitors`, `bar.workspaces*`, `bar.menuItems`, autohide, position.
- `general.*`, `display.*`, `dock.*`, `launcher.*`, `notifications.*`, `idle.*`, `osd.*`.
- Any key Studio does not recognise.
- `bar.moduleColors` (the orphan prototype key) — read never, written never.
- Any `studio.*` namespace — Studio has no private keys inside `settings.json`.

## 4. Merge algorithm

1. Read and parse the current file; abort on parse error.
2. Compute the managed-path diff between current and desired state.
3. For each managed path, **set** the value; never rebuild the parent object from scratch.
4. Preserve every unknown key, ordering, and value at all levels.
5. Write the full document atomically (see `TRANSACTION-MODEL.md`).
6. Re-read and verify each managed path equals the planned value.

Deep-merge rule for `bar.moduleStyles`: modules not present in a theme are left untouched; a module
present with `{}` means "remove all Studio values for that module", implemented as deleting the
subtree only if it is Studio-managed (tracked in the snapshot manifest).

## 5. Defaults and reset

- The **Serpantinum Defaults** profile is derived from the upstream template
  `config/serpantinum/settings.json` at the shell version Studio is compatible with, not from the
  user's current preset or previously applied theme (THM-6).
- Reset writes only managed paths, back to template values or to "absent" where the template has no
  key (e.g. `bar.moduleStyles` absent).
- Reset always snapshots first and is itself revertible.
- Studio never deletes the whole `bar` or `theme` objects.

## 6. Matugen interaction

| Situation | Studio behaviour |
|---|---|
| `theme.matugen` true, module styles applied | Module styles still win for their roles; palette-derived values keep flowing everywhere else. No toggle. |
| `theme.matugen` true, theme bundle carries palette | Applying the bundle's palette requires an explicit "Apply palette anyway" confirmation that explains the conflict; default is to skip palette. |
| `theme.activePreset === "Matugen"` | Treated identically to `theme.matugen` true. |
| Matugen regenerates after apply | Module styles remain; palette-derived values update. Studio does not fight the generator. |
| User disables Matugen later | Studio does nothing; module styles persist. |

Studio never calls `Matugen.generate*`, never writes `qs_colors.json`, and never modifies
`qs_matugen_colors.json`.

## 7. Bar variants and monitors

- V1 styling is global: `bar.moduleStyles` has no monitor or position dimension.
- The module face already adapts to horizontal/vertical, fill/solid, compact/pill, and scale
  (`BarFaceBase.s()`); Studio does not override geometry per variant.
- Future per-monitor styling is reserved as `bar.moduleStylesByMonitor.<monitor>.<moduleId>`; V1
  neither writes nor reads it. The theme envelope carries an optional `bar.scope: "global"` field so a
  future version can extend without breaking v1 documents.
- Capability matrix records which variants were visually verified.

## 8. External edits and concurrency

- Apply uses an optimistic compare-and-swap on the file hash: if the file changed between plan and
  write, the apply aborts with a conflict report. Nothing is overwritten.
- If the user edits `settings.json` while Studio is open, Studio reloads via `Config` signals and marks
  the editor state stale; pending previews are kept but Apply requires re-validation.
- Studio never holds the file open and never writes a lock file inside `~/.config/serpantinum`.

## 9. Localization

- Source strings are English and passed through `I18n.t(key, fallback)`, which returns the fallback
  when a key is absent. Studio therefore works with upstream language files untouched.
- No Studio-specific keys are added to `assets/languages/*.json` in V1; the structure is ready for a
  later upstream translation contribution.

## 10. Auditability

Every apply records, in the snapshot manifest: managed paths, before/after values, shell version,
Studio version, reason, and a hash of the resulting file. This is the basis for exact restore and for
support diagnosis.
