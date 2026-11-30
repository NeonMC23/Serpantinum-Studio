# Integration Model

> **Phase 1.1 amendment:** placement is now **Settings → Bar → Appearance**, using an optional
> `parent: "bar"` field in the provider. See `docs/status/PHASE-1.1-RECONCILIATION.md`.

## 1. Current constraint (G1)

Guide pages are a static array in `GuidePopup.qml`, loaded by `Loader.setSource(Qt.resolvedUrl(file))`.
There is no plugin registry, no manifest discovery, no extension lifecycle. Any page that is not in
that array does not exist (`docs/audit/02-guide-integration.md`).

## 2. Provider contract (PR-1, upstream contribution)

Guide reads one optional provider file at startup and appends valid entries to `tabsModel`:

```json
{
  "version": 1,
  "tabs": [
    {
      "id": "Studio",
      "key": "studio",
      "name": "Studio",
      "icon": "󰏘",
      "file": "file:///home/user/.local/share/serpantinum-studio/qml/StudioFallback.qml"
    }
  ]
}
```

Path: `$XDG_CONFIG_HOME/serpantinum/guide-tabs.json` (fallback `~/.config/serpantinum/guide-tabs.json`).

### 2.1 Upstream validation rules (normative for the PR)

| Rule | Behaviour on violation |
|---|---|
| File missing | No-op |
| File > 32 KiB | Ignore file, log warning |
| `version` ≠ 1 | Ignore file, log warning |
| `tabs` not an array, or length > 16 | Ignore file, log warning |
| `id`/`key` not `^[A-Za-z][A-Za-z0-9_-]{0,31}$` | Skip entry |
| Empty `name` or `name` > 64 chars | Skip entry |
| `file` not an absolute `file://` URL | Skip entry |
| File does not exist / not readable | Skip entry |
| Duplicate `key` with a built-in or earlier entry | Skip entry, built-ins always win |
| Any other unknown top-level key | Ignored (forward compatibility) |

The provider is data only. It cannot execute code beyond loading the QML file it names — the same
trust level as the user's own shell configuration.

### 2.2 Merge and loading behaviour

- Provider entries are appended after built-ins (Studio appears at the end of the sidebar).
- No subtabs are declared; Studio owns its own internal navigation.
- The page participates in the existing lazy `Loader`, scaling, fade, and deferred build.
- Deep link: `settings.sh studio` / `ipc call main embeddedSettings open studio` works because the tab
  is a normal `tabsModel` entry.
- Search indexing: `rebuildSearchIndex()` must be re-run after appending. Whether provider pages are
  indexed is an open item (Q6); Studio must be usable without search.

## 3. Page contract (Studio side)

`StudioTab.qml`:

- Extends `GuideTab` and accepts `rootObj` + `tabIndex` (Guide's contract).
- Uses `rootObj.s()` for scaling, `rootObj.currentTab` for visibility.
- Owns its internal navigation: **Bar**, **Theme**, **Advanced**.
- Does not assume it was opened via a specific route; state is restored from Studio preferences.
- On unload (`Loader` release), releases preview instances and cancels pending edits after confirmation.

## 4. Lifecycle

```mermaid
sequenceDiagram
    participant G as Guide
    participant P as Provider file
    participant L as TabSlotLoader
    participant S as StudioTab
    G->>P: read once at startup
    P-->>G: validated entries
    G->>G: append to tabsModel
    G->>L: ensureLoaded() when selected
    L->>S: setSource(url, {rootObj, tabIndex})
    S->>S: capability probe + state restore
    S-->>L: page ready
    L->>S: visible (opacity animation)
    Note over S: preview instances are created on demand
    L->>S: release() on eviction
    S->>S: dispose previews, persist UI prefs
```

## 5. Failure and compatibility behaviour

| Situation | Studio behaviour |
|---|---|
| Provider absent / rejected | Studio is unreachable from Guide; `studio-doctor` explains why |
| Page file missing or QML error | Loader error; Guide shows its standard empty slot. Studio ships a `StudioFallback.qml` that never fails to load and renders diagnostics — the provider should point at the fallback, which loads the real page defensively |
| Shell older than minimum | Page loads in **read-only** mode with a clear compatibility card |
| Shell newer than known range | Read-only mode, "untested version" warning, no writes |
| Provider version unknown | Entry ignored by Guide; `studio-doctor` reports the mismatch |
| Studio upgraded, page cached | Restart Guide or use the existing `forceReload`; provider path is version-independent |

The fallback-first loading pattern is deliberate: a broken Studio must never take down Settings.

## 6. Ownership matrix

| Artefact | Owner | Written at |
|---|---|---|
| `guide-tabs.json` provider read logic | Upstream (PR-1) | Release |
| `guide-tabs.json` content | Studio installer | Install / uninstall |
| `StudioTab.qml` + Studio QML | Studio | Install |
| Guide page loader, sidebar, search | Upstream | Release |
| `settings.json` visual keys | Shared: Serpantinum owns the file, Studio writes a declared subset | Apply |
| Snapshots, journal, Studio prefs | Studio | Apply / runtime |

## 7. Why not the alternatives

| Alternative | Reason rejected |
|---|---|
| One static tab line patched into `GuidePopup.qml` | Destroyed by every upgrade; couples release cadence to upstream file contents |
| Standalone window | Violates the approved integrated-extension decision |
| Runtime source injection / monkey-patching | Fragile, unsupportable, forbidden by the specification |
| QML import-path trick without a Guide hook | Guide still has no entry; cannot appear in Settings |

## 8. Upstream patch size

- `GuidePopup.qml`: read + validate + append (~35–45 lines, isolated helper function).
- One documentation page under `docs/configure/`.
- No behavioural change when the provider file is absent.

This is the only upstream change that is genuinely small; it is a prerequisite for every other
feature because without it Studio has no UI.
