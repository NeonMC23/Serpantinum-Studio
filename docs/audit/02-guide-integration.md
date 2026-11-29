# 02 — Guide Integration

## 1. Current structure

Guide is Serpantinum's Settings surface. Pages are declared as a **static array**:

```qml
// src/quickshell/guide/GuidePopup.qml:623
property var tabsModel: [
    { id: "Welcome", key: "welcome", name: "Welcome", icon: "…", file: "WelcomeTab.qml" },
    { id: "General", key: "general", name: "General", icon: "…", file: "general/GeneralTab.qml",
      subtabs: [ … ] },
    …
]
```

Each entry: `{ id, key, name, icon, file, subtabs?, separatorBefore? }` [V].

Pages are loaded lazily by `TabSlotLoader`:

```qml
// src/quickshell/guide/GuideContent.qml:41-56
component TabSlotLoader: Loader {
    property string slotFile: ""
    function ensureLoaded() {
        if (status === Loader.Null && slotFile !== "") {
            setSource(Qt.resolvedUrl(slotFile), { rootObj: popup, tabIndex: slotTabIndex });
        }
    }
}
```

Consequences [V]:

- `file` is resolved **relative to `guide/`**. A relative path may climb (`../../`), and an absolute
  path is accepted by `Qt.resolvedUrl`, so the page file does **not** have to live in the Guide tree.
- There is **no discovery, no manifest, no plugin loader**. Nothing outside `tabsModel` can create a page.
- Page contract: a QML component accepting `rootObj` and `tabIndex` (normally by extending
  `guide/GuideTab.qml`, which also provides `isCurrent`, `s()`-based scaling via `rootObj`, deferred build).
- Deep linking already exists: `scripts/settings.sh <tab>` → `quickshell ipc call main embeddedSettings open "<tab>"` → `ShellRouter` → `GuidePopup` (tab argument resolved against `tabsModel`).

## 2. Integration options

| Option | Description | Upstream change | Durability | Verdict |
|---|---|---|---|---|
| A | One static tab entry pointing at a Studio-owned file (`file: "studio/StudioTab.qml"` or absolute path) | 1 line in `GuidePopup.qml` | Lost on every Serpantinum reinstall/upgrade | Minimal but fragile |
| B | Guide reads an optional provider file (`~/.config/serpantinum/guide-tabs.json`, absolute `file://` URLs, validated) and appends entries | ~20–30 lines in `GuidePopup.qml` + docs | Lost on upgrade until merged upstream; useful to ecosystem once merged | **Recommended** |
| C | Studio runs its own Quickshell window styled like Guide | none | Stable | Rejected: violates the approved "integrated page" decision |
| D | Runtime source injection / monkey-patching Guide | none | Very fragile | Rejected: forbidden by the specification |

Option B is preferable because it (a) keeps Studio out of the upstream source tree, (b) gives a
documented extension point that survives Studio version changes, (c) can be proposed upstream as a
generic feature rather than a vendor-specific hook, and (d) removes the need to copy Studio QML into
`~/.local/share/serpantinum/src`.

## 3. Durability problem (must be accepted explicitly)

Installed Serpantinum has no package-managed file ownership and no upgrade-preserving overlay:
`install/modules/deploy.sh:563` copies `src/.` over the target on every (re)install. Therefore:

- Any upstream patch that is **not merged** is destroyed by the next install/update;
- A merged patch is durable only from the release that contains it;
- Studio cannot silently re-patch the user's shell at runtime (spec §10).

Mitigation to design in G2/G4: Studio's installer detects the hook, reports "integration present /
missing / version-incompatible", and only re-applies a **reviewed, checksum-pinned** patch with explicit
user consent during installation (never at runtime). Uninstall must revert it.

## 4. Compatibility detection inputs

| Signal | Source | Use |
|---|---|---|
| Shell version | `src/version.txt` (`2.6.0`), `version.txt` at repo root | Minimum-version gate |
| Hook presence | Tab key `studio` present in `tabsModel`; provider file parsed | Read-only vs full mode |
| Config keys | Presence/absence of `bar.moduleColors`, `theme.elementOpacity`, … | Capability detection per property |
| Module registry | `BarModuleRegistry.types` keys + `variants` | Capability matrix at runtime |

## 5. Open items for G2

- Whether `rebuildSearchIndex()` (`GuidePopup.qml:309`) indexes a page supplied by a provider file.
  A page that cannot be searched is acceptable but must be documented.
- Whether the Guide sidebar tolerates a late-appended entry without layout regressions.
- Exact tab `key` namespacing (`studio`) and icon selection (private-use Nerd Font codepoint).
- Localisation of the tab label: `name` is a literal upstream; Studio's own page strings can rely on
  `I18n.t(key, fallback)`, which falls back to the English literal when a key is absent.
