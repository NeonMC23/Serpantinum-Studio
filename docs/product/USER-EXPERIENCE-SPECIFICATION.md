# User Experience Specification

## 1. Mental model

> Studio edits a copy. The bar is the master.

Three states are always visible and never conflated: **Preview**, **Applied**, **Saved theme**.

## 2. Information architecture

```
Settings (Guide)
└── Bar
    ├── General
    ├── Modules
    └── Appearance          ← Serpantinum Studio
        ├── Overview        (status, shortcuts)
        ├── Appearance
        │   ├── Global      (height, style, pills, radius, opacity, blur)
        │   ├── Modules     (list → module detail)
        │   └── Groups      (group surfaces)
        ├── Themes
        │   ├── Library     (cards)
        │   └── Import / export
        └── Advanced        (compatibility, diagnostics)
```

Entry path: **Settings → Bar → Appearance**. The Guide sidebar shows one new subtab; Studio's internal
navigation lives inside the page.

Two clicks maximum from the entry to any editor. The page keeps its own back stack; Guide's sidebar
stays authoritative for leaving Studio.

## 3. Core flow: change one module

1. **Settings → Bar → Appearance → Modules.**
2. Select a module from a grouped list (System, Connectivity, Media and time, Layout).
3. Detail pane shows: module name, variant selector, supported roles, preview.
4. Edit a role. The preview updates immediately; the header badge becomes **Preview changes**.
5. **Apply to module** opens a summary sheet: paths affected, module, snapshot notice.
6. Confirm. Progress states: `Writing…`, `Verifying…`, then `Applied and verified` or a precise failure.
7. **Discard** returns the preview to applied values without writing.

## 4. Screens

### 4.1 Overview

- Status card: shell version, integration state, read-only reason if any.
- Three actions: **Customize bar**, **Browse themes**, **Run diagnostics**.
- "Last applied" line with a Revert shortcut.
- Empty state for fresh installs: "Start from your current bar" with one primary action.

### 4.2 Bar → Global

- Sliders and segmented controls, each with a value readout and a reset-to-default icon.
- Live mini-bar preview pinned at the top of the pane.
- Changes are preview-only until Apply.

### 4.3 Bar → Modules

- Left: searchable list grouped by category; each row shows name, status dot, "styled" indicator.
- Right: header (name, variant pill, status), role groups in collapsible sections:
  **Surface**, **Content**, **States**, **Shape**.
- Each role row: label, swatch, hex field, colour picker, clear button, inherited/default hint.
- Footer: Apply to module · Discard · "Why is this disabled?" when applicable.

### 4.4 Themes → Library

- Grid of cards: name, small bar thumbnail, module count, compatibility badge.
- Card actions: Apply, Open in preview, Duplicate, Rename, Delete (overflow menu).
- Primary action: **Save current appearance**.
- Import drops a `.sstudio.json` file or opens a path field; invalid files show a path-level error list.

### 4.5 Themes → Import/export

- Import: file drop zone + path fallback; validation summary; warnings for quarantine modules.
- Export: name, include palette checkbox, destination path, overwrite confirmation.

### 4.6 Advanced

- Compatibility report (versions, probes, feature flags).
- Module capability table.
- Transaction log: last outcome, changed path count, snapshot list.
- Buttons: Run doctor, Recover interrupted transaction, Reset managed settings.

## 5. State and feedback vocabulary

| State | Badge | Colour | Wording |
|---|---|---|---|
| Preview dirty | Preview changes | accent | "Not applied" |
| Writing | Writing… | muted | — |
| Written, unverified | Written | warning | "File updated; verification pending" |
| Verified | Applied and verified | success | — |
| Conflict | Conflict | danger | "Changed elsewhere; nothing written" |
| Failed | Failed | danger | "Previous state kept" |
| Read-only | Read-only | warning | reason inline |

Never use "Saved" for an apply, and never use "Applied" for a file write.

## 6. Confirmations

Destructive or ambient actions require a dialog naming the exact effect:

- Apply: lists paths and module count.
- Delete theme: permanent file deletion.
- Reset defaults: lists managed paths, offers snapshot-first.
- Revert: shows snapshot time and reason.

## 7. Keyboard and accessibility

- Tab order: navigation → list → detail → footer actions.
- `Enter` applies the focused action; `Escape` closes dialogs then returns to list.
- Every icon-only button has an accessible name.
- Focus ring uses the accent colour with 3:1 contrast.
- Status changes are announced through an accessible live region.

## 8. Responsive behaviour

| Width | Layout |
|---|---|
| ≥ 1100 px | Three columns: nav, list, detail + preview |
| 800–1099 px | Nav + list + detail; preview collapses under detail |
| < 800 px | Single column with a back stack; preview becomes a modal sheet |

No horizontal scrolling. Long module names elide with a tooltip.

## 9. Error and empty states

- No provider: page shows the fallback card with "Run studio-doctor".
- No resolver: colour sections replaced by an explanation card, not empty space.
- No themes: illustration + "Save your current bar as a theme".
- Invalid theme: field-level reasons, not a single toast.
- Face fails to load: card with module, variant, and a copyable diagnostic.

## 10. Anti-patterns to remove

- Stacks of identical buttons per row.
- Bare path text fields as the only import/export affordance.
- A preview smaller than the control panel.
- Disabled controls without a reason.
- Technical nouns ("provider", "resolver", "PR-3") in primary UI; keep them in Advanced.
