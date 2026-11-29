# 06 — Configuration, Themes and Runtime

## 1. Configuration file and API

| Item | Finding | Evidence |
|---|---|---|
| Path | `~/.config/serpantinum/settings.json`, override `QS_SETTINGS` | `singletons/system/Config.qml:11` |
| Default profile | shipped template `config/serpantinum/settings.json`; installer merges template ← user (user wins) | `install/modules/config.sh:1-40` |
| Read API | `getSetting`, `peekSetting`, `rawSettings` | `Config.qml:96-121` |
| Write API | `setSetting`, `updateJsonBulk`, `replaceSettings` → `dispatchWrite` | `Config.qml:122-170` |
| Write mechanics | shell writer: mkdir, temp file, `printf`, `mv` (atomic rename) | `Config.qml:29-42` |
| Validation | **none** — no schema, no type checks, no range checks, no key allowlist | [V] |
| Backup | **none** in the writer; the installer keeps one-shot config backups only | `Config.qml`, `install/modules/deploy.sh:592` |
| Concurrent writers | `isWriting` + `pendingPayload` coalescing in-process; no file lock for external processes | `Config.qml:17-19` |
| Live pickup | `FileView` watches the file, parses, emits `settingsLoaded` on change | `Config.qml:185-215` |

`QS_SETTINGS` support is useful for Studio: end-to-end tests can point the shell at a temporary
settings file without touching the user's real configuration.

## 2. Propagation after a write

| Consumer | Reaction | Evidence |
|---|---|---|
| `ThemeBackend` | `onSettingsLoaded → updateColors()` (palette, radius, opacity) | `ThemeBackend.qml:203-209` |
| `ThemeBackend` | `onRawSettingsChanged → syncElementOpacity()` | same |
| Bar faces | `configRevision++` on both signals; settings re-read on next evaluation | `BarFaceBase.qml:113-120` |
| Guide | reads `Config.rawSettings` reactively | `guide/**` |

Therefore a validated external write to `settings.json` is generally picked up **without a shell
restart**. This is an [A] that must be verified at runtime in G4 with a diff-based test; the fallback
is the IPC reload below.

## 3. Reload / IPC

| Command | Behaviour | Cost |
|---|---|---|
| `quickshell ipc call main forceReload` | `ShellRouter.reload()` → `Quickshell.reload(true)` | Full shell reload; visually disruptive |
| `quickshell ipc call main embeddedSettings <action> <tab>` | Opens/navigates Guide | Cheap |
| `quickshell ipc call main handleCommand …` | Generic command routing | Cheap |

There is **no** "reload configuration only" IPC command [V]. Studio should prefer writing the file and
letting the watcher propagate; `forceReload` must be a last resort and requires user-visible framing.

## 4. Palette and themes

| Item | Finding |
|---|---|
| Palette authority | `settings.json → theme.colors` (22 named colours), read by `ThemeBackend.updateColors` |
| Applied live | `ThemeBackend.applyColorObject` sets properties directly |
| Preset format | `{ "name": str, "colors": {…} }`, plus optional `isMatugen`, `isColorFocused` |
| System presets | `src/assets/themes/*.json` — 96 files, 95 parse, **`Nightfox.json` is 0 bytes** |
| User presets | `~/.local/state/serpantinum/themes/` |
| Indexing | external `python3 guide/theme/theme_sorter.py` produces the preset list consumed by `ThemeTabState` |
| Applying a preset | `ThemeTabState.applyPreset` writes `activePreset`, `matugen`, `colors` and calls `applyColorObject` / `Matugen.generate*` immediately |
| Validation | none on preset content; malformed entries are tolerated by the sorter, not rejected with a reason |

## 5. Matugen / dynamic palette

| Item | Finding |
|---|---|
| Activation | `theme.matugen` flag and/or `theme.activePreset === "Matugen"` (`Matugen.qml:66-77`) |
| State files | `qs_colors.json`, `qs_matugen_colors.json` in the shell state dir |
| Effect | palette is generated from the wallpaper; `ThemeBackend` renders matugen colours instead of `theme.colors` |
| Conflict with Studio | A Studio theme applied while matugen is active would be overwritten at the next generation. Studio must detect and require an explicit choice; never toggle `matugen` automatically (spec §9.3) |

## 6. What does not exist upstream (Studio must own it)

- Snapshot / rollback of `settings.json` (THM-4, THM-5).
- Validation of imported data (THM-2, SAF-1).
- Transactional apply across multiple keys (SAF-3).
- Capability/version metadata (SAF-4).
- A theme envelope with `schemaVersion` and bar styling (THM-7, THM-8).

The install-time default template is the only authoritative "defaults" artefact and is versioned with
the shell release; THM-6 should derive from it rather than from the user's current preset.
