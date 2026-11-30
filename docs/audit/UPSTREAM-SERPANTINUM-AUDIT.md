# Upstream Serpantinum Audit

Date: 2026-11-30 · Current upstream HEAD: `141d791` (`style(wallpaper): …`) · Latest release: `v2.6.0`
(`2f62c88c`) · Audited baseline remains valid: no relevant architecture change since the release.

## 1. Application map

| Area | Location | Finding |
|---|---|---|
| Entry | `src/quickshell/Main.qml`, `Shell.qml` | Quickshell config; `IpcHandler` exposes `forceReload`, `embeddedSettings` |
| Settings | `src/quickshell/guide/GuidePopup.qml` | Full-window popup; static `tabsModel` at line 623 |
| Page loader | `guide/GuideContent.qml` | `Loader.setSource(Qt.resolvedUrl(file))`, props `rootObj`, `tabIndex` |
| Bar | `bar/Bar.qml`, `bar/BarModule.qml` | Window composition, groups, variants |
| Registry | `bar/BarModuleRegistry.qml` | **15 modules, 42 variant blocks, 38 face files** |
| Themes | `singletons/theme/ThemeBackend.qml` | 22 palette names actually applied |
| Palette editor | `guide/theme/ThemeEditor.qml` | 26 names; 4 are editor-only |
| Config | `singletons/system/Config.qml` | `settings.json`, atomic shell writer, `FileView` watcher |
| Preview | `guide/bar/modules/BarModulePreview.qml`, `BarPreviewWidget.qml` | Real faces; boolean `isPreview`, hardcoded demo values |
| Packaging | `install/`, `nix/`, `packaging/aur` | Copy deploy of `src/`; no plugin system |

Correction to the historical inventory: the earlier "53 variants" figure was wrong. The registry
contains **42 variant blocks** at v2.6.0 and **43** at current HEAD (tray gained `halloween`). The
historical "53" figure was wrong; the canonical inventory is `docs/product/MODULE-INVENTORY.md`.

## 2. What upstream still does not have

- No provider or plugin file for Guide tabs (grep for `guide-tabs`: 0).
- No `moduleStyles` / `BarStyleResolver` in `BarFaceBase.qml` (0 matches).
- No `previewState` in `BarFaceBase.qml` (0 matches).
- No per-module colour system; colours are literals over `ThemeBackend`.

## 3. Settings integration options

| Option | UX | Upstream consistency | Acceptance likelihood | Upgrade safety | Verdict |
|---|---|---|---|---|---|
| A. Static top-level tab in `tabsModel` | Native, searchable | High | Medium (vendor-specific) | Lost on update until merged | Rejected as final placement |
| B. Provider entry with `parent: "bar"` | Settings → Bar → Appearance | Medium-high, generic | Higher with one extra field | Survives updates once merged | **Primary** |
| B2. Top-level provider entry | Settings → Studio | Medium | Higher | Survives updates | Fallback |
| C. Static subtab in `tabsModel` | Settings → Bar → Appearance | Highest | Low (vendor-specific) | Same as A | Second fallback |
| D. Standalone window | Not native | Low | N/A | High | Rejected |

**Recommendation:** extend the provider contract (PR #642) with an optional `parent` field so the
entry is **Settings → Bar → Appearance**. Unknown parents are skipped. If upstream rejects `parent`,
fall back to a top-level Studio entry, then to a static subtab. The page component is unchanged by
placement. Rationale and alternatives: `docs/status/PHASE-1.1-RECONCILIATION.md`.

## 4. Required upstream changes for the product

| Capability | Change | Files |
|---|---|---|
| Guide entry | Provider read/validate/append | `guide/GuidePopup.qml` (+ docs) |
| Per-module colours | `BarFaceBase` resolver + `ModuleStyle.js`; route faces | `bar/BarFaceBase.qml`, ~30 face files |
| Group colours | Make `bar.groupColors` effective | `bar/BarModule.qml`, resolver |
| Preview states | `previewState` + `presentation` on faces | `bar/BarFaceBase.qml`, stateful faces |

## 5. Integration contract risks

- `BarFaceBase` is shared by all faces; a resolver regression affects the whole bar.
- The 22-name palette contract must not gain the four editor-only names.
- `Config` has no schema validation; Studio must keep validating before writing.
- No IPC exposes "configuration reloaded"; Studio cannot claim `applied`/`reloaded` without a new
  signal or a shell-side status bridge.
- Upstream install overwrites `src/`; unmerged integration patches are not durable.

## 6. PR #642

Open, mergeable, one commit `c723512`, two files (+98/−0), no CI checks and no review yet. Its scope is
still correct for the product. It should be retained; documentation can be improved and the PR body
kept current, but it does not need to be superseded.
