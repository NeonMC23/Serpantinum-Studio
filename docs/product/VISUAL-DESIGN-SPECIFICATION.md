# Visual Design Specification

## 1. Principles

- **Native first:** Studio must look like a Guide page, not an embedded app.
- **One primary action per screen.**
- **Preview dominates** where appearance is edited.
- **Quiet surfaces:** accents only for state, never decoration.
- **Honest affordances:** unavailable actions are absent or explained, never fake.

## 2. Design tokens

Derived from the live Serpantinum palette, so Studio follows the user's theme.

| Token | Source | Use |
|---|---|---|
| `bg.base` | `theme.colors.base` | Page background |
| `bg.mantle` | `theme.colors.mantle` | Cards, panels |
| `bg.surface` | `theme.colors.surface0` | Inputs, hover rows |
| `bg.surfaceAlt` | `theme.colors.surface1` | Selected row, chips |
| `text.primary` | `theme.colors.text` | Headings, values |
| `text.secondary` | `theme.colors.subtext0` | Labels, hints |
| `accent` | `theme.colors.blue` | Focus, primary action |
| `success` | `theme.colors.green` | Verified |
| `warning` | `theme.colors.yellow` | Written, read-only |
| `danger` | `theme.colors.red` | Conflict, delete |
| `radius.panel` | `theme.borderRadius` | Cards, dialogs |
| `radius.control` | `min(6, borderRadius)` | Inputs, chips |

Fallbacks exist for every token when settings cannot be read.

## 3. Typography

| Level | Size / weight | Use |
|---|---|---|
| Page title | 20 / 600 | "Appearance Studio" |
| Section | 14–16 / 600 | "Modules", "Library" |
| Body | 12 / 400 | Labels, descriptions |
| Caption | 10 / 400 | Hints, badges |
| Mono | 11 | Hex values, paths |

Font family follows `ThemeBackend.fontFamily` when available; otherwise the Guide default.

## 4. Spacing and layout

- 4 px base grid; 8, 12, 16, 24.
- Page padding 16; card padding 12–16; row height 34–40.
- Three-column layout at ≥ 1100 px: 180 nav, 260 list, flex detail.
- Preview panel: 320–420 px wide, 16:9-ish, pinned top-right on wide screens.

## 5. Components

### 5.1 Module row

`[status dot] Name                     [styled chip]`
Selected: `surfaceAlt` background, 2 px accent left border. Hover: `surface`.

### 5.2 Role editor row

`Label (120)  [swatch 28×22]  [hex field flex]  [picker icon]  [clear icon]`
Inherited value shown as placeholder with "Default" hint. Invalid hex: red border + inline message.

### 5.3 Colour picker

Popover anchored to the swatch: HSV area, hue strip, alpha only if the role supports it, recent
colours, palette slots from the current theme, hex input. No arbitrary external picker dependency.

### 5.4 Preview card

Header `PREVIEW · variant · live/demo badge`; face centred at 1×; footer with scenario chips
(disabled with reason when PR-3 is absent); background switch (dark/light/wallpaper frame).

### 5.5 Theme card

Name, 64 px bar thumbnail (rendered from token values, not a screenshot), module count, compatibility
chip; overflow menu for duplicate/rename/delete; primary Apply on hover/focus.

### 5.6 Buttons

| Type | Style |
|---|---|
| Primary | Accent fill, `base` text, 6 px radius |
| Secondary | Transparent, 1 px `surfaceAlt` border |
| Ghost | Text only, hover surface |
| Destructive | `danger` text; fill only in the confirmation dialog |

Disabled: 40 % opacity plus tooltip reason; never silent.

### 5.7 Badges

Pill, 9–10 px uppercase, 1 px border. Preview=accent, applied=success, written=warning, conflict=danger,
read-only=warning.

## 6. Motion

- 120–150 ms ease-out for hover, focus, view transitions.
- No animation on data changes that could be mistaken for application success.
- Respect `reducedMotion`; disable transitions and preview demos.

## 7. Accessibility

- Contrast ≥ 4.5:1 for body text, ≥ 3:1 for large text and focus indicators.
- Focus visible on every interactive element.
- Accessible names for icon buttons; live region for outcome changes.
- Colour is never the only signal: pair with text/icon.
- Target size ≥ 32×32 px.

## 8. Iconography

Nerd Font glyphs already used by Serpantinum, one family, 16 px optical size. No emoji in product UI.

## 9. Do / do not

| Do | Do not |
|---|---|
| Show a real face at real size | Show a stylised mock of the module |
| Explain why a role is unavailable | Disable a control silently |
| Keep Apply in a stable footer | Put Apply inside a scrolling form |
| Use the user's palette | Hardcode a Studio brand colour |
| Confirm destructive actions | Apply changes on slider release |

## 10. Visual acceptance artefacts

- Token snapshot for dark and light palettes.
- Screenshots at 1.0/1.25/1.5 scale for: overview, modules list, module detail, theme library,
  import error, apply confirmation, read-only mode.
- Pixel-diff thresholds and a manual sign-off checklist.


## 11. Screen layouts

### Overview (inside Bar → Appearance)

```
┌ Bar · Appearance ─────────────────────────────────────────────┐
│ Appearance Studio                              [Preview][Applied] │
│ Customize the bar; nothing changes until you apply.              │
├───────────────┬──────────────────────────────────────────────────┤
│ Overview      │  ┌ Integration ────────────────────────────────┐  │
│ Appearance    │  │ Serpantinum 2.6.0 · resolver present        │  │
│  Global       │  │ [Customize bar] [Browse themes]             │  │
│  Modules      │  └─────────────────────────────────────────────┘  │
│  Groups       │  Last applied: 2 minutes ago · [Revert]           │
│ Themes        │                                                  │
│ Advanced      │                                                  │
└───────────────┴──────────────────────────────────────────────────┘
```

### Modules (master–detail)

```
┌ list 260 ─────────┬ detail flex ──────────────────┬ preview 360 ─┐
│ Search modules     │ Keyboard · [button][text]…    │ PREVIEW      │
│ ● System           │ Surface                       │  [face]      │
│   System Monitor   │ Background [swatch][#202D25]  │              │
│   Battery          │ Text       [swatch][#D5DED3]  │ live data    │
│ ● Connectivity     │ States                        │              │
│   Wi-Fi            │ Hover      [swatch][inherit]  │              │
│   Bluetooth        │ Active     [swatch][inherit]  │              │
│ ● Media and time   │ Shape                         │              │
│   Media            │ Radius     [10]               │              │
│                    │ [Apply to module] [Discard]   │              │
└────────────────────┴───────────────────────────────┴──────────────┘
```

### Themes → Library

```
┌ Library ──────────────────────────────── [Save current] ┐
│ ┌─────────┐ ┌─────────┐ ┌─────────┐                     │
│ │ thumb   │ │ thumb   │ │ thumb   │                     │
│ │ Moss    │ │ Dusk    │ │ Paper   │                     │
│ │ 4 mods  │ │ 2 mods  │ │ 7 mods  │                     │
│ │ [Apply] │ │ [Apply] │ │ [Apply] │                     │
│ └─────────┘ └─────────┘ └─────────┘                     │
│ Import a theme…        [drop file] or [path]            │
└──────────────────────────────────────────────────────────┘
```

### Component hierarchy

```
StudioTab
├── StudioHeader (title, state badges)
├── StudioNav (Overview, Appearance, Themes, Advanced)
├── StudioBanner (read-only, interrupted transaction)
├── PageStack
│   ├── OverviewPage
│   ├── AppearancePage
│   │   ├── GlobalEditor
│   │   └── ModuleWorkspace
│   │       ├── ModuleList (search, groups, status dots)
│   │       ├── ModuleDetail (variant chips, RoleGroups)
│   │       └── PreviewPanel (face, badges, scenarios)
│   ├── ThemesPage
│   │   ├── ThemeGrid / ThemeCard
│   │   └── ImportExportPanel
│   └── AdvancedPage (compat report, capability table, transactions)
└── StudioFooter (version, environment)
```

## 12. Visual acceptance checklist (release gate)

- [ ] Overview, module detail and theme library match the layouts above at ≥ 1100 px.
- [ ] No more than two levels of nesting visible at once.
- [ ] Apply is the only accent-filled button on the module screen.
- [ ] Preview ≥ 320 px wide and never narrower than the detail column.
- [ ] All eight state badges render with text plus colour.
- [ ] Empty, loading, error and read-only states captured.
- [ ] No clipped text at 1.0, 1.25, 1.5 scale for the 14 screenshot scenarios.
- [ ] Keyboard-only walkthrough reaches every action with a visible focus ring.
- [ ] Contrast thresholds met on the two default palettes.

The existing form-first layout is explicitly **not** acceptable as the release design.
