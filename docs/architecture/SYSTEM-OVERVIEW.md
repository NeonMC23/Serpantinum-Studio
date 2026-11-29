# System Overview

## 1. Component architecture

```mermaid
flowchart TB
    subgraph Guide["Serpantinum Guide (upstream)"]
        TABS["tabsModel<br/>(static + provider entries)"]
        LOADER["TabSlotLoader<br/>Loader.setSource()"]
        THEME["Theme / Appearance tab<br/>(upstream palette editor)"]
    end

    subgraph Studio["Serpantinum Studio (this project)"]
        PAGE["StudioTab.qml<br/>Appearance Studio"]
        NAV["Studio navigation<br/>Bar · Theme · Advanced"]
        EDIT["Module editor"]
        THEMES["Theme manager"]
        PREVIEW["Preview host<br/>(BarModulePreview reuse)"]
        CAPS["StudioCaps<br/>capability model"]
        CFG["StudioConfig<br/>plan · apply · verify"]
        SNAP["StudioSnapshots<br/>ring of 10 + journal"]
        LIB["StudioThemes<br/>library · import · export"]
        STATE["StudioState<br/>preview / applied / saved"]
    end

    subgraph Shell["Serpantinum runtime (upstream)"]
        CONFIG["Config singleton<br/>settings.json"]
        FACES["Real bar module faces"]
        RESOLVER["BarFaceBase style resolver<br/>(PR-2)"]
        TB["ThemeBackend palette"]
        MAT["Matugen"]
    end

    EXT["Provider file<br/>~/.config/serpantinum/guide-tabs.json"]
    STORE["Studio state dir<br/>snapshots · journal · logs"]
    SHELL["studio-fileio helper<br/>(POSIX sh)"]

    EXT --> TABS
    TABS --> LOADER --> PAGE
    PAGE --> NAV --> EDIT & THEMES
    EDIT --> PREVIEW
    PREVIEW --> FACES
    EDIT --> STATE
    THEMES --> LIB
    CFG --> CAPS
    EDIT --> CFG
    LIB --> CFG
    CFG --> SNAP
    CFG --> SHELL
    SHELL --> CONFIG
    CONFIG --> TB
    CONFIG --> RESOLVER
    RESOLVER --> FACES
    THEME --> CONFIG
    MAT --> TB
    SNAP --> STORE
    PREVIEW -.->|"paletteOverride / previewState"| FACES
```

Solid arrows are data flow; the dashed arrow is an injected contract (no service access).

## 2. Layers and responsibilities

| Layer | Components | Responsibility | Must not |
|---|---|---|---|
| Guide integration | provider file, `StudioTab.qml` | Register and render one page | Touch the shell tree |
| Presentation | navigation, editors, preview host | UX, three-state clarity | Write configuration while previewing |
| Domain | `StudioCaps`, `StudioThemes`, `StudioState` | Capability gating, theme documents, UI state | Perform raw file I/O |
| Transaction | `StudioConfig`, `StudioSnapshots` | Validate, plan, snapshot, write, verify, roll back | Claim success without verification |
| Platform | `studio-fileio` shell helper | Atomic write, hash check, fsync, copy | Interpret configuration |

## 3. Process model

Single process. Studio runs inside the Quickshell instance that hosts Guide.

- No daemon, no socket, no background service (`ADR-007`).
- File operations that QML cannot guarantee atomically are delegated to one shipped shell script,
  invoked through `Process`, mirroring the upstream `Config` writer pattern.
- The only IPC with the shell is the existing `scripts/settings.sh` navigation call, which Studio
  reuses rather than reinvents. The file-IO helper is a short-lived local child process, not a service.

## 4. Directory layout (runtime)

```text
~/.config/serpantinum/guide-tabs.json          provider registration (written by installer, PR-1)
~/.config/serpantinum/settings.json            shell configuration (owned by Serpantinum)
~/.config/serpantinum-studio/                  Studio preferences (non-visual: window, last tab)
~/.local/share/serpantinum-studio/             QML package + capability manifest + helpers
~/.local/state/serpantinum-studio/
    snapshots/0001-<utc>.json … 0010-<utc>.json
    journal.json                               in-flight transaction
    themes/                                    user library (optional; exports are user-chosen)
    logs/studio.log                            bounded, rotating, no secrets
```

The shell install tree (`~/.local/share/serpantinum/src`) is never written by Studio.

## 5. UI state model

Three states are first-class and never inferred implicitly:

```mermaid
stateDiagram-v2
    [*] --> Clean
    Clean --> Dirty: edit a supported property
    Dirty --> Dirty: adjust
    Dirty --> Clean: discard
    Dirty --> Applying: Apply (module or theme)
    Applying --> Applied: verify OK
    Applying --> Dirty: failure (rolled back)
    Applied --> Clean: values now match saved config
    Applied --> SnapshotRestored: revert
    SnapshotRestored --> Clean
    Clean --> Saved: save current values as theme
    Saved --> Clean: theme saved (no config change)
```

- **Preview** = `Dirty`: never written.
- **Applied** = values present in `settings.json` and observed by the shell.
- **Saved** = a `.sstudio.json` document exists; independent of what is applied.

The UI displays all three simultaneously (e.g. "Previewed on 3 modules · Applied 2 · Saved 1 theme").

## 6. Core flows

### 6.1 Edit and apply one module

```mermaid
sequenceDiagram
    participant U as User
    participant E as Editor
    participant P as Preview
    participant C as StudioConfig
    participant S as Snapshots
    participant H as studio-fileio
    participant K as Config (shell)

    U->>E: change background
    E->>P: paletteOverride
    P-->>U: real face, candidate colours
    U->>C: Apply module
    C->>C: capability + schema check
    C->>S: create snapshot (managed paths)
    S-->>C: snapshot id
    C->>H: compare-and-swap settings.json
    H-->>C: new hash
    K-->>C: settingsLoaded
    C->>C: verify managed paths
    C-->>U: applied & verified
```

### 6.2 Import a theme

`open file → size guard → JSON parse → schema validate → compatibility check → preview whole theme →
explicit apply`. Nothing is written before the final step, and palette data is applied only when the
user selects "Apply palette too".

## 7. Design principles enforced structurally

| Principle | Mechanism |
|---|---|
| Preview never mutates | Editor state is local; only `StudioConfig` writes, and only from an Apply action |
| Unsupported controls absent | UI generated from `StudioCaps`, not from a static form |
| Unrelated config preserved | Managed-path manifest; writes are path-scoped merges |
| Recoverability | Snapshot before write; journal; conflict detection |
| Fidelity | Real faces only; no Studio-side imitations |
| Simplicity | One process, one helper, no framework, no daemon |
