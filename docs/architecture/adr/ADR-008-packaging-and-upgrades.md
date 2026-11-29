# ADR-008 — Packaging, Installation, Upgrade and Integration Durability

| Field | Value |
|---|---|
| Status | Accepted |
| Approved | 2026-11-30 — Q3 + Q4 — no public installer patching; AUR + tarball |
| Date | 2026-11-30 |
| Deciders | Project owner |
| Related | `../PACKAGING-AND-LIFECYCLE.md`, `../V1-LITE-FALLBACK.md`, `ADR-001`, G1 `02-guide-integration.md` |

## Context

Serpantinum is installed by copying `src/` into `~/.local/share/serpantinum/src` and is updated by
repeating that copy. Nothing in the shell is package-managed; an unmerged patch to a shell file is
lost on the next update. Studio must survive this, keep user configuration, and never silently modify
the shell.

## Problem

How is Studio installed, upgraded, and removed so that (a) it stays independent, (b) its Guide entry
survives shell updates when the integration is merged, (c) it fails visibly and safely when the
integration disappears, and (d) uninstall leaves no residue?

## Requirements

1. No root, no system-wide files.
2. No modification of upstream source at runtime.
3. Deterministic install/uninstall with an ownership manifest.
4. Provider file written atomically; removed on uninstall only if Studio owns it.
5. Upgrade that can be rolled back to the previous Studio version.
6. Detection and clear reporting when the integration is missing or changed.
7. Packaging for at least one Linux format (AUR) plus a release tarball.
8. No automatic installer-managed patching of Serpantinum in public releases.

## Alternatives

| # | Option | Assessment |
|---|---|---|
| A | User-local install + provider file (merged upstream) + AUR/tarball | Chosen |
| B | Installer patches `GuidePopup.qml` automatically | Rejected as public policy: overwritten by updates, support burden, modifies user's shell |
| C | Standalone app | Rejected by product |
| D | Distro-level patched Serpantinum package | Possible but external; not a Studio policy |
| E | Nix-only | Too narrow for V1 |

## Decision

Adopt **A**.

### 3.1 Install layout

```text
~/.local/share/serpantinum-studio/
  qml/                     Studio page, components, JS
  bin/studio-fileio        POSIX helper
  share/capabilities.json  manifest
  share/manifest.json      installed files + sha256 (ownership)
  VERSION

~/.config/serpantinum/guide-tabs.json     provider (shared file, one entry)
~/.config/serpantinum-studio/prefs.json   UI preferences (last tab, etc.)
~/.local/state/serpantinum-studio/        snapshots, journal, logs
```

No file is written under `~/.local/share/serpantinum/src`.

### 3.2 Install

1. Refuse if Serpantinum is missing or below the minimum version.
2. Verify the package checksum/signature (tarball) or package manager signature (AUR).
3. Stage files under a versioned directory, then atomically switch a `current` symlink.
4. Merge the Studio entry into `guide-tabs.json` (preserve other entries; reject duplicate key).
5. Record `manifest.json` with hashes.
6. Run `studio-doctor --post-install` and print a precise status.

### 3.3 Upgrade

- New version staged, `current` switched only after `studio-doctor` passes on the staged tree.
- Previous version retained as `previous/` for one-step rollback (`studio-doctor --rollback`).
- Provider file is rewritten only if its schema or path changed; otherwise untouched.
- User configuration and snapshots are never migrated implicitly; migrations are explicit and
  versioned (none in v1).

### 3.4 Uninstall

- Remove the Studio entry from `guide-tabs.json` only if it matches Studio's `id`/`key`; if the file
  contains only Studio's entry, remove the file.
- Remove `qml/`, `bin/`, `share/`, `VERSION`, `current`, `previous/`.
- Ask before deleting snapshots or `prefs.json`; default is to keep them.
- Never touch `settings.json`.

### 3.5 Serpantinum update lifecycle

```mermaid
sequenceDiagram
    participant U as User
    participant I as Serpantinum installer
    participant S as Studio
    participant D as studio-doctor
    I->>I: cp -r src/. over install tree
    Note over I: provider file (outside src) survives<br/>merged Guide hook survives<br/>unmerged patch is lost
    U->>S: open Guide
    alt hook present
        S->>S: page loads, capability probe
    else hook lost (unmerged patch)
        S--xS: page unreachable
        U->>D: run studio-doctor
        D-->>U: "integration missing: patch was overwritten by update"
    end
    S->>S: feature probes (resolver/preview)
    S-->>U: full / read-only / degraded
```

Key property: **when the integration is merged, the Studio entry survives shell updates** because the
provider file lives outside the install tree and the hook lives in the shell release. When it is not
merged, Studio cannot promise durability and says so.

### 3.6 Integration disappearance handling

| Scenario | Studio response |
|---|---|
| Page unreachable | `studio-doctor` is a standalone CLI; it inspects version, provider file, hook presence in `GuidePopup.qml`, and prints remediation |
| Hook present, feature singletons absent | Page loads; capability model downgrades to feature-free properties; Advanced explains |
| Provider rejected by newer Guide | Doctor reports schema version mismatch; update Studio |
| Provider file deleted | Doctor rewrites it (never silently: requires `--repair`) |

### 3.7 Installer-managed patch policy

**Not adopted for public releases.** ADR-008 rejects automatic patching of Serpantinum because:

- every shell update overwrites it, producing silent regression;
- it modifies files the user's package manager or installer owns;
- it makes bug reports ambiguous ("which patched shell is this?");
- it creates a support obligation Studio cannot meet across four distro families.

Permitted alternatives, in order:

1. **Merged upstream integration** (public V1 requirement).
2. **Documented manual patch** for testers, applied by the user, with a pinned diff and revert
   instructions (no automation).
3. **Distribution-maintained patch**, chosen by an independent packager with explicit disclosure —
   outside Studio's release.

### Approved policies

- **Q3 (2026-11-30):** no automatic installer-managed patches in public distributions.
- **Q4 (2026-11-30):** V1 distribution is AUR + tarball, with per-user registration as a separate,
  explicit installation step.

## Rationale

The provider design moves the fragile part (one hook) into a release artefact once, instead of
re-applying it forever. The ownership manifest makes install and removal exact. Keeping snapshots
outside the install tree protects user data across upgrades.

## Consequences

### Positive

- Studio upgrades independently; no shell rebuild.
- Uninstall is complete and auditable.
- Integration loss is detectable and explained.

### Negative / costs

- Until PR-1 is merged, no stable distribution story; only developer/manual installs.
- `studio-doctor` becomes a first-class component with its own tests.
- AUR packaging must track both Studio and the minimum shell version.

## Security and reliability implications

- Installed files are hashed and verified at install/upgrade.
- Provider merge is validated; no arbitrary entries are added.
- No root, no setuid, no systemd units.
- Doctor is read-only unless an explicit `--repair` is requested.

## Rejected alternatives

B trades a one-time upstream change for permanent fragility; C violates the product; D is outside the
project's control; E narrows the audience without simplifying the architecture.

## Open questions

- Does the project ship a `.deb`/`.rpm` in V1 or only AUR + tarball? V1: AUR + tarball; more formats if
  maintainers volunteer.
- Should `studio-doctor --repair` rewrite the provider automatically? Only with explicit flag and a
  printed diff.
- Is a Flatpak conceivable? No — it cannot integrate with a host Quickshell page.

## Evidence

- G1 `02-guide-integration.md` §3 (reinstall overwrites `src/`).
- G1 `01-upstream-reference.md` §1 (install layout, copy deploy).
- G1 `DECISIONS.md` D-001 (three-PR package).

## Implementation implications

- Installer script (POSIX sh) + `studio-doctor` CLI + `manifest.json` schema.
- Tests: install → uninstall → no residue; upgrade → rollback; delete hook → doctor detects.
- Release artefacts: `studio-<version>.tar.zst`, AUR `PKGBUILD`, checksums, SBOM-lite file list.
