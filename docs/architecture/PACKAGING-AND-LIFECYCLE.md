# Packaging and Lifecycle

Companion to `ADR-008`. Operational detail, not implementation.

**Approved distribution (Q4, 2026-11-30):** AUR package + release tarball; per-user registration is a
separate, explicit step. No automatic patching of Serpantinum (Q3).

## 1. Supported environment

| Item | Requirement |
|---|---|
| Serpantinum | ≥ minimum declared in `capabilities.json` (V1 target: 2.6.x with PR-1 + PR-2) |
| Quickshell | version required by that Serpantinum release |
| OS | Any Linux distribution supported by Serpantinum (Arch, Fedora, Void, Gentoo families) |
| Arch | x86_64, aarch64 |
| Runtime deps | `coreutils`, `util-linux` (`flock`), `bash`/`sh`; no Python, no Rust, no network |
| Privileges | None (user-local install) |

## 2. Install layout and ownership

| Path | Owner | Removed on uninstall |
|---|---|---|
| `~/.local/share/serpantinum-studio/qml/` | Studio | yes |
| `~/.local/share/serpantinum-studio/bin/studio-fileio` | Studio | yes |
| `~/.local/share/serpantinum-studio/share/capabilities.json` | Studio | yes |
| `~/.local/share/serpantinum-studio/share/manifest.json` | Studio | yes |
| `~/.config/serpantinum/guide-tabs.json` | Shared | only the Studio entry |
| `~/.config/serpantinum-studio/prefs.json` | Studio | ask |
| `~/.local/state/serpantinum-studio/` | Studio | ask (default keep) |
| `~/.config/serpantinum/settings.json` | Serpantinum | **never** |

## 3. Ownership manifest

`share/manifest.json`:

```json
{
  "manifestVersion": 1,
  "studioVersion": "0.1.0",
  "installedAt": "2026-11-30T12:00:00Z",
  "files": [
    { "path": "qml/StudioTab.qml", "sha256": "…" },
    { "path": "bin/studio-fileio", "sha256": "…", "mode": "0755" }
  ],
  "providedTabs": ["studio"]
}
```

Used by upgrade (detect modified files), uninstall (exact removal), and doctor (integrity check).
Locally modified files are reported, not silently overwritten.

## 4. Doctor

`studio-doctor [--json] [--repair] [--rollback] [--post-install]`

| Check | Output |
|---|---|
| Shell present, version parsed | `shell: 2.6.0 (ok/min/too-old/untested)` |
| Provider file valid | `provider: ok / missing / invalid: <reason>` |
| Studio tab reachable | `tab: present / missing` (inspects Guide hook availability) |
| Feature probes | `features: resolver=1 preview=1` |
| Config readable | `config: ok / parse-error` |
| Studio files intact | `files: 12/12 ok` |
| Journal pending | `transaction: none / pending:<stage>` |
| Suggested action | human-readable |

`--repair` rewrites the provider entry (printing a diff) and never touches `settings.json`.
`--rollback` switches `current` to `previous/` after verification.

## 5. Lifecycle flows

### 5.1 First install

```text
check shell → stage files → switch current → merge provider → hash manifest → doctor
```

Any failure after staging removes the staged directory and leaves the provider untouched.

### 5.2 Studio upgrade

```text
download → verify → stage vN+1 → doctor on staged tree → switch current → keep previous → doctor
```

If the staged doctor fails, the switch does not happen.

### 5.3 Serpantinum update

| Integration state | Effect | Studio reaction |
|---|---|---|
| Provider merged upstream | Provider file and hook survive | Normal; doctor reports shell version |
| Provider patch (unmerged) | `GuidePopup.qml` overwritten | Tab disappears; doctor reports "integration missing" |
| Feature singletons removed | Page loads, features absent | Degraded: no module colours/states; report in Advanced |
| Config schema changed | Verification/parse anomalies | Read-only mode with version warning |

The doctor is the only recovery entry point when the page is unreachable; it must be documented in
the README and in the release notes.

### 5.4 Uninstall

1. Refuse if a transaction journal is pending (ask to finish/abort first).
2. Remove the Studio entry from the provider; delete the file only if it becomes empty.
3. Remove owned files listed in the manifest; report files modified by the user and skip them unless
   `--force`.
4. Ask about snapshots and preferences; default keep.
5. Never modify `settings.json`; print how to reset managed paths if desired.

## 6. Release artefacts

| Artefact | Content |
|---|---|
| `serpantinum-studio-<ver>.tar.zst` | `qml/`, `bin/`, `share/`, `install.sh`, `uninstall.sh`, `doctor`, `LICENSE`, `README` |
| `sha256sums` | Checksums of all artefacts |
| AUR `PKGBUILD` | Installs to `/usr/share/serpantinum-studio`? No — user-local remains the model; AUR package installs to `/usr/lib/serpantinum-studio` and a user service? |
| Release notes | Compatibility matrix, migration notes, known limitations |

AUR note: a system-wide package cannot write a user's `~/.config`. Two acceptable models:

1. **Package installs read-only files** under `/usr/share/serpantinum-studio`; a per-user
   `studio-install --user` step writes the provider and links the QML path.
2. **Package is a meta-package** that runs the user-local installer on first launch.

V1 chooses model 1: package provides files, a documented `studio-install --user` performs per-user
registration. This keeps privilege boundaries clean and makes the provider file auditable.

## 7. Versioning and compatibility

- Studio follows SemVer; the theme schema has its own integer version.
- `capabilities.json` declares the supported shell range; raising it is a minor release with a
  compatibility note.
- A Studio release that requires a newer shell must refuse to install on older shells rather than
  install and fail later.

## 8. Distribution risks

| Risk | Mitigation |
|---|---|
| Upstream changes break the page | Fallback page + doctor + read-only capability mode |
| Patch lost on shell update | Merged integration; doctor detection; documented manual repair |
| Package manager file conflicts | User-local install; AUR ships read-only files only |
| User edits installed QML | Manifest hash detects; upgrade refuses to overwrite silently |
| Snapshot growth | Bounded ring of 10, fixed location |

## 9. Recovery playbook (documented for users)

1. Studio missing from Settings → run `studio-doctor`.
2. Doctor says provider invalid → `studio-doctor --repair`.
3. Doctor says integration missing → reinstall Serpantinum Studio (or apply the documented manual
   patch for the matching shell version).
4. Page loads read-only → read the Advanced report; update Studio or the shell.
5. Broken appearance after apply → Theme → Revert last apply; or restore a snapshot.
6. Shell will not start → Studio never modifies shell source; check shell logs; restore
   `settings.json` from the latest snapshot if required.
