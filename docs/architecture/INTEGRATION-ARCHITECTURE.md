# Integration Architecture

## 1. Decision

**Primary:** Studio is the **Appearance** subtab of Guide's existing **Bar** group
(Settings → Bar → Appearance), loaded through the validated provider contract with an optional
`parent: "bar"` field (PR #642 amendment).
**Fallbacks, in order:** (1) top-level provider entry named Studio; (2) one static `tabsModel` subtab
entry with the same page component.

The provider schema gains one bounded field: `parent`, resolved only against existing built-in tab
keys. Unknown parents are skipped, never created. The page component is unchanged by placement.

The page is not a standalone window and does not patch the shell at runtime.

## 2. Component boundaries

```mermaid
flowchart LR
    subgraph Shell["Serpantinum"]
        G[Guide] -->|provider entry| L[TabSlotLoader]
        C[Config] --> S[settings.json]
        F[BarFaceBase] --> B[Bar faces]
    end
    subgraph Studio["Serpantinum Studio"]
        P[StudioFallback] --> T[StudioTab]
        T --> V[Views]
        T --> Q[Backend services]
        Q --> H[studio-fileio]
        T --> R[PreviewHost]
    end
    L --> P
    H --> S
    R -->|absolute URL| B
    Q -->|paletteOverride / previewState| B
```

- **Navigation boundary:** Guide owns the Bar group; Studio contributes one subtab.
- **Loader boundary:** Guide owns the page slot, lifecycle and scaling.
- **Config boundary:** Studio reads `settings.json` directly because it cannot import shell singletons
  from outside the tree; writes go through the helper.
- **Render boundary:** preview instantiates real faces by absolute URL with a stub widget.
- **Contract boundary:** `paletteOverride` and `previewState` are the only data injected into faces.

## 3. Why not import shell singletons

QML directory imports resolve relative to the file. A Studio page installed under
`~/.local/share/serpantinum-studio` cannot import `ThemeBackend` or `Config`. Three options were
evaluated: install into the shell tree (forbidden), copy shell modules (drift), or access files and
faces directly (chosen). The chosen path duplicates palette knowledge, so the 22-name contract is
frozen and tested.

## 4. Upstream interfaces required

| Interface | Owner | Consumers |
|---|---|---|
| `guide-tabs.json` schema + validation | Serpantinum (PR-1) | Guide, Studio installer |
| `BarStyleResolver` / `bar.moduleStyles` | Serpantinum (PR-2) | faces, Studio |
| `bar.groupColors` effective | Serpantinum (PR-2) | faces, Studio |
| `previewState` / `presentation` | Serpantinum (PR-3) | faces, Studio preview |
| Optional reload status | Serpantinum (PR-2 extension) | Studio outcome verification |

## 5. Update lifecycle

1. Studio installs to a user directory and merges one provider entry.
2. A shell update overwrites `src/` but not the provider file.
3. If PR-1 is merged, the page survives; if not, the entry is ignored and `studio-doctor` reports it.
4. Studio never re-patches the shell automatically.
5. Provider path is stable across Studio versions; page file is loaded by URL.

## 6. Configuration ownership

Studio writes only the paths in `docs/architecture/CONFIGURATION-OWNERSHIP.md`: global bar scalars,
`bar.moduleStyles`, `bar.groupColors` (optional), theme scalars, palette only on explicit request.
`theme.activePreset` and `theme.matugen` are never written.

## 7. Compatibility model

- Version from `version.txt`; supported minor declared in `capabilities.json`.
- Feature probes: `BarStyleResolver`/`moduleStyle(` in `BarFaceBase.qml`, `previewState` presence.
- Registry parsed from `BarModuleRegistry.qml` at runtime.
- Unknown version → read-only.
- Missing resolver → colour roles hidden, other features remain.
- Missing preview contract → base-state preview with live/demo labels.

## 8. Failure containment

- Provider rejected → page absent; doctor explains.
- Page QML error → `StudioFallback` card; Settings unaffected.
- Face error → card inside preview; other modules unaffected.
- Transaction failure → snapshot preserved; no partial write.
- Corrupt settings → read-only with parse error.

## 9. Repository separation

| Repository | Contains | Never contains |
|---|---|---|
| `NeonMC23/Serpantinum-Studio` | QML page, helper, docs, tests, packaging | Shell source patches |
| `NeonMC23/serpantinum` fork | Upstream contribution branches | Studio product code |
| `ilyamiro/serpantinum` | Official shell | Studio files |

The Studio installer ships only its own files. Upstream patches live as PR branches in the fork and
are never applied by Studio.
