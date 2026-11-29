# Transaction Model — Snapshot, Apply, Verify, Rollback

Companion to `ADR-005`. Defines the observable behaviour and on-disk artefacts.

## 1. Four verbs, never conflated

| Verb | Definition | Evidence required |
|---|---|---|
| **Written** | The new bytes are atomically in `settings.json` | File hash equals planned hash |
| **Applied** | The running shell observed the new file (Studio runs inside it) | `Config.settingsLoaded` or `rawSettings` change |
| **Reloaded** | The shell re-rendered the affected surfaces | Managed values present in `Config.rawSettings` after reload |
| **Verified** | Written + applied + managed paths read back equal the plan | File + shell state agree |

The UI shows the strongest achieved level, never a stronger one. "Applied and verified" is the only
label that implies the desktop visibly changed.

## 2. Disk layout

```text
~/.local/state/serpantinum-studio/          (0700)
  journal.json                              in-flight transaction (atomic)
  lock                                      flock target
  snapshots/
    0001-2026-11-30T12-04-11Z.json
    …
    0010-…                                  ring, newest last
  logs/studio.log                           bounded 256 KiB, rotated once
```

Snapshot JSON is defined in ADR-005 §3.1. No snapshot is ever written outside this directory.

## 3. Apply algorithm (normative)

```text
plan = preflight(scope)
  read settings.json            -> doc, hash0
  validate scope                -> capability, schema, ranges
  compute managed path diff     -> paths, before, after
  reject if nothing changes

ensure lock (flock, 5 s timeout)

snapshot = write_snapshot(before, after, paths, hash0)
journal(stage=snapshotted, snapshot=id, hash0)

result = fileio.cas_write(settings.json, expected=hash0, content=merge(doc, after))
  exit 3 -> conflict: abort, journal(stage=conflict), report changed paths
  exit 0 -> hash1

journal(stage=written, hash1)

observed = wait_for_shell_reload(2 s)
journal(stage=observed or written)

reread = read settings.json
if hash(reread) != hash1 or managed_paths(reread) != after:
    rollback(snapshot, expected=hash1)
    outcome = failed_rolled_back
else if observed:
    outcome = verified
else:
    outcome = written

journal(stage=committed)
prune_to_10()
release lock
```

## 4. Scope rules

| Scope | Managed paths in snapshot | Write set |
|---|---|---|
| Apply module | Only that module's subtree + explicitly changed globals | Subset |
| Apply whole theme | All paths present in the theme | Subset |
| Reset defaults | Managed paths being reset | Subset |
| Restore snapshot | Paths recorded in that snapshot | Subset |

A theme never implies "replace the whole `bar` object". Modules absent from the theme are untouched.

## 5. Conflict policy

Conflicts are reported per path:

```text
Not applied — settings.json changed elsewhere.
  bar.moduleStyles.kb.background   expected #78966C, found #7A976D
  theme.borderRadius               expected 8, found 10
Choose: re-plan with current values · discard
```

No automatic retry, no "merge anyway". A user-initiated re-plan creates a new transaction.

## 6. Rollback

1. Snapshot the current state (reason `rollback`).
2. For each path in the target snapshot:
   - current equals the applied value → write the before value (or delete if absent before);
   - otherwise → conflict for that path.
3. CAS-write the merged document.
4. Verify and report per path.

Rollback never restores unrelated keys. A separate "restore full document" action exists for disaster
recovery, requires confirmation, and is labelled as overwriting unrelated changes.

## 7. Crash and interruption matrix

| Crash point | File state | Recovery |
|---|---|---|
| Before snapshot | Unchanged | Journal absent/prepared → discard |
| After snapshot, before write | Unchanged | hash == before → discard, snapshot remains as history |
| During write | Temp file only | CAS rename is atomic; target is old or new |
| After write, before verify | New | hash == after → verify now, commit or roll back |
| During rollback | Old or new | hash decides; journal records intent |
| After verify, before prune | New | Journal committed → prune lazily on next launch |

Temp files use a `.studio-tmp-*` prefix inside the config directory and are removed on start.

## 8. Timing and limits

| Operation | Budget |
|---|---|
| Preflight | < 50 ms |
| Snapshot write | < 50 ms (file ~5–20 KiB) |
| CAS write | < 50 ms |
| Shell observation | 2 s default, 5 s max |
| Whole apply end-to-end | < 2.5 s typical |

If the shell is busy and no reload is observed within the window, Studio reports `written` rather than blocking the UI. Studio cannot run while the shell is stopped.

## 9. Permissions and privacy

- Snapshots contain the full configuration, which may include location and filesystem paths.
- Directory `0700`, files `0600`, no world-readable copies, never uploaded.
- Exported themes never include snapshots or unmanaged configuration.
- Logs record paths and hashes, never values that could be sensitive (location, wallpaper paths).

## 10. What Studio will never do

- Write without a snapshot.
- Restore a snapshot over concurrent edits without explicit confirmation.
- Delete the last 10th snapshot before a newer one is durable.
- Report success after a failed verification.
- Use `forceReload` automatically.
