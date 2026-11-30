# Product Requirements — V1

Status: specification for the next campaign. Current implementation: Developer Preview.

## 1. Product definition

A native Serpantinum Settings experience for customizing the entire bar's appearance: choose colours
per module, preview faithfully, apply safely, and save portable themes. It complements the existing
palette editor and never edits code.

## 2. Non-negotiable principles

1. Lives inside Serpantinum Settings; no separate window.
2. Preview first; nothing is written without an explicit Apply.
3. Only capabilities the installed shell can honour are shown.
4. Semantic module states keep working after styling.
5. Every apply is snapshotted and revertible.
6. Unknown shell versions are read-only.
7. Matugen is never silently disabled or overridden.
8. Imported themes are data: no code, URLs, paths or external resources.

## 3. Feature catalogue

Each feature is independently testable. "Upstream" lists what must exist in the shell.

### NAV — navigation and entry

| ID | Requirement | Acceptance | Upstream |
|---|---|---|---|
| NAV-01 | Studio appears as **Bar → Appearance** in Settings | Settings → Bar → Appearance opens the page in two clicks; other Bar subtabs unchanged | PR-1 + `parent` |
| NAV-02 | Internal hierarchy: Overview → Bar / Themes / Advanced | Every screen reachable in ≤ 2 clicks inside the page; back stack works | none |
| NAV-03 | Deep link `settings.sh studio_appearance` opens the page | Command opens Bar → Appearance when the provider is installed | PR-1 + `parent` |

### GLOBAL — bar-wide appearance

| ID | Requirement | Acceptance | Upstream |
|---|---|---|---|
| GLOBAL-01 | Height, style (fill/solid), distinct pills | Changing each updates the live bar after Apply; values validated (24–96, enum) | none |
| GLOBAL-02 | Radius, element opacity, blur mode | Values validated (0–32, 0–100, enum); preview reflects them | none |
| GLOBAL-03 | Palette entry point that links to the native editor | Studio never becomes a second palette editor | none |

### MOD — modules

| ID | Requirement | Acceptance | Upstream |
|---|---|---|---|
| MOD-01 | All registered modules listed, including `focus` and `info` | 15/15 present with status; unsupported ones explain why | none |
| MOD-02 | Per-module roles: background, foreground, accent, border, hover, active, radius where supported | Each role changes only its module; unrelated modules untouched | PR-2 |
| MOD-03 | Variant awareness | Selecting a module shows which variants honour which roles | PR-2 |
| MOD-04 | Group background styling | A group background applies only to `background` of its members | PR-2 |
| MOD-05 | `sysmon` composite handled as one module | CPU/RAM/temp/disk indicators inherit the module style; no fake sub-modules | PR-2 |
| MOD-06 | Unsupported properties absent | No disabled fake control; capability report states the reason | none |

### THEME — library and portability

| ID | Requirement | Acceptance | Upstream |
|---|---|---|---|
| THEME-01 | Create from current appearance | New file appears in library; valid schema; unique name | none |
| THEME-02 | Rename | Metadata and filename update; old file removed; no duplicate | none |
| THEME-03 | Duplicate | Independent copy with a unique name | none |
| THEME-04 | Delete with confirmation | File removed only after explicit confirmation | none |
| THEME-05 | Import | Valid files added to preview; invalid files rejected with path + reason | none |
| THEME-06 | Export | Self-contained `.sstudio.json`; round-trip identical | none |
| THEME-07 | Apply | Explicit action; snapshot; verified file state | PR-2 for colours |
| THEME-08 | Revert / reset | Last apply restorable; defaults snapshot first | none |
| THEME-09 | Legacy palette-only import | Converted and clearly labelled; never auto-applied | none |

### PREVIEW — visual verification

| ID | Requirement | Acceptance | Upstream |
|---|---|---|---|
| PREVIEW-01 | Real faces, module variant, correct scale | Preview loads the same QML the bar loads | none |
| PREVIEW-02 | Candidate colours without applying | Preview uses override; `settings.json` hash unchanged | PR-2 |
| PREVIEW-03 | Synthetic states | Wi-Fi/Bluetooth/volume/battery/keyboard/sysmon/media scenarios selectable | PR-3 |
| PREVIEW-04 | Hover and active rendering | Presentation flag renders the state on the face | PR-3 extension |
| PREVIEW-05 | Honest labels | Live/demo values badged; unsupported states absent, not simulated | none |
| PREVIEW-06 | Failure containment | A broken face shows a card; Settings remains usable | none |

### SAFE — application and configuration

| ID | Requirement | Acceptance | Upstream |
|---|---|---|---|
| SAFE-01 | Managed-path writes only | Diff after apply touches only declared paths | none |
| SAFE-02 | Conflict detection | Concurrent edit aborts with `conflict`; file unchanged | none |
| SAFE-03 | Snapshots | Every apply has a snapshot; ten retained | none |
| SAFE-04 | Crash recovery | Journal offers Restore/Dismiss; restore is three-way | none |
| SAFE-05 | Outcome honesty | `written` ≠ `verified`; UI never claims runtime reload without evidence | shell status contract |
| SAFE-06 | Matugen | Warning + explicit palette choice; no toggling | none |
| SAFE-07 | Unknown version | Read-only with reason; no writes | none |

### DIAG/A11Y — support and access

| ID | Requirement | Acceptance | Upstream |
|---|---|---|---|
| DIAG-01 | Compatibility report and `studio-doctor` | Report versions, probes, modules, journal, provider | none |
| A11Y-01 | Keyboard navigation and focus | All actions reachable by keyboard; focus visible | none |
| A11Y-02 | Contrast | Text and controls meet WCAG AA on default palettes | none |
| A11Y-03 | Scalability | Usable at 1.0–1.5 UI scale; no clipped labels | none |

## 3.1 Global appearance editor — exact behaviour

| Control | Behaviour |
|---|---|
| Height | Integer 24–96, slider + numeric field, live mini-bar preview, reset to template value |
| Style | Segmented `fill` / `solid`; changes apply to the whole bar |
| Distinct pills | Toggle; preview updates immediately |
| Radius | 0–32, affects panels/pills; reset to template |
| Opacity | 0–100; values below 100 enable blur controls |
| Blur | Toggle + `blur`/`liquid`; disabled with explanation when opacity is 100 |
| Reset all | Confirmation lists managed paths; snapshot created first |

Global controls never write `bar.moduleStyles`. They write only `bar.height`, `bar.style`,
`bar.distinctPills`, `theme.borderRadius`, `theme.elementOpacity`, `theme.blurBackground`,
`theme.blurStyle`.

## 3.2 Per-module editor — exact behaviour

| Aspect | Requirement |
|---|---|
| Selection | Every registry module listed; `focus`/`info` show an explanation card instead of controls |
| Variants | Variant chip group; selecting a variant updates preview; support may differ per variant |
| Roles | Background, text, accent, border, hover background/text, active background/text, radius — only where supported |
| Colour input | Clicking the swatch opens a picker (HSV area, hue, recent, palette slots). Hex field accepts `#RGB`? No: `#RRGGBB` only; invalid input shows an inline error and does not update preview |
| Inheritance | Empty value = inherited. A "Reset" action removes the key so the runtime falls back to palette/theme |
| Hover/active | Separate state tabs in the role group; preview reflects the selected state when presentation is available |
| Unsupported | Absent, not disabled; an inline note states which upstream contract is missing |
| Preview sync | Every edit updates the preview within one frame; no write occurs |
| Apply | Confirmation lists module and paths; snapshot; CAS write; verified read-back |
| Discard | Restores preview to applied values; no write |
| Multi-module | Editing module B preserves unsaved changes for module A until applied or discarded separately |

## 4. Module coverage matrix (target)

All 15 modules must be selectable (43 variant blocks on current HEAD; 42 on v2.6.0). Roles are only shown where the face can honour them after PR-2.

| Module | Variants | Target roles |
|---|---:|---|
| `left` | 3 | background, foreground, accent, hover |
| `workspaces` | 7 | background, foreground, accent, hover, active |
| `focus` | 0 | none (explain) |
| `media` | 3 | background, foreground, accent, hover |
| `vis` | 0 | background, accent |
| `tray` | 2 | background, foreground |
| `timedate` | 5 | background, foreground, accent |
| `info` | 0 | none (explain) |
| `weather` | 2 | background, foreground, accent |
| `sysmon` | 3 | background, foreground, accent, border, radius |
| `kb` | 3 | background, foreground, accent, hover, active, radius |
| `wifi` | 3 | background, foreground, accent, hover, active, radius |
| `bt` | 3 | background, foreground, accent, hover, active, radius |
| `vol` | 3 | background, foreground, accent, hover, active, radius |
| `bat` | 5 | background, foreground, accent, hover, active, radius |

## 5. Theme document

Unchanged from `docs/architecture/THEME-FORMAT.md`: schema version 1, strict keys, 256 KiB, 22 applied
palette names, `palette.apply` advisory, legacy `{name, colors}` accepted. No assets, URLs or code.

## 6. Out of scope for V1

Community catalogue, networking, signing, per-monitor styling, non-bar surfaces, animation editing,
layout editing, font/icon packs, wallpaper management, arbitrary QML.

## 7. Definition of done for the product

- Every NAV/GLOBAL/MOD/THEME/PREVIEW/SAFE/DIAG criterion above has an automated or documented manual
  check.
- No control is present without a runtime effect.
- A new user can change one module and apply it in under two minutes without documentation.
- Screenshot baselines exist for every module and the key states.
- The release classification is truthful against the gates.
