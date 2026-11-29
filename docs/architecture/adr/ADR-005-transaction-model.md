# ADR-005 — Snapshot, Apply and Rollback Transaction Model

| Field | Value |
|---|---|
| Status | Accepted |
| Approved | 2026-11-30 — G2 finalization — architecture package |
| Date | 2026-11-30 |
| Deciders | Project owner |
| Related | `../TRANSACTION-MODEL.md`, `../CONFIGURATION-OWNERSHIP.md`, G1 `06-config-theme-runtime.md` |

## Context

`Config` writes `settings.json` atomically (temp file + `mv`) but performs no validation, no backup, and
no verification. There is no snapshot, no journal, and no conflict detection. A failed or partial
Studio operation would be unrecoverable by the shell itself.

The approved product requires per-module and whole-theme application, a bounded history of 10
snapshots, exact restoration, and no silent success.

## Problem

How can Studio change a file it does not own, while another process may also change it, and still
guarantee that every operation is either fully applied or fully recoverable — including after a crash?

## Requirements

1. Snapshot before every application; 10 bounded snapshots.
2. Apply scoped to managed paths only; unrelated keys preserved byte-for-byte in meaning.
3. Detect concurrent external edits; never clobber.
4. Recover from interruption at any stage.
5. Distinguish written / applied / reloaded / verified.
6. Rollback is itself reversible.
7. No background service.

## Alternatives

| # | Option | Assessment |
|---|---|---|
| A | Snapshot + compare-and-swap + journal + verification, executed by QML with a small helper | Chosen |
| B | Rely on `Config.setSetting` and hope | No rollback, no conflict detection, no verification |
| C | Full-copy restore only (no path scoping) | Would revert unrelated user changes made after the snapshot |
| D | Git-based versioning of `settings.json` | Heavy, surprising, adds a dependency and repository semantics to user config |
| E | Daemon with a write queue | Violates the no-daemon constraint; unnecessary for one writer |

## Decision

Adopt **A**. The transaction has explicit stages, a durable journal, and an on-disk snapshot ring.

### 3.1 Snapshot format

```json
{
  "schemaVersion": 1,
  "id": "0007-2026-11-30T12-04-11Z",
  "createdAt": "2026-11-30T12:04:11Z",
  "reason": "apply-module",
  "studioVersion": "0.1.0",
  "shellVersion": "2.6.0",
  "settingsHashBefore": "sha256:…",
  "settingsHashAfter": "sha256:…",
  "managedPaths": ["bar.moduleStyles.kb"],
  "before": { "bar.moduleStyles.kb": { "background": "#78966C" } },
  "after":  { "bar.moduleStyles.kb": { "background": "#5F7A55" } },
  "absentBefore": [],
  "settingsBefore": { "theme": { "borderRadius": 8 } }
}
```

- `before`/`after` are path-keyed maps; `{"__absent": true}` marks a path that did not exist.
- `settingsBefore` is the full document, used for forensic recovery and conflict explanation, not for
  default restore.
- Files are written to `~/.local/state/serpantinum-studio/snapshots/`, mode `0600`, atomic rename.

### 3.2 Stages

```mermaid
stateDiagram-v2
    [*] --> Preflight
    Preflight --> Prepared: plan valid
    Preflight --> Aborted: validation/capability error
    Prepared --> Snapshotted: snapshot durable
    Snapshotted --> Written: CAS write OK
    Snapshotted --> Aborted: CAS conflict
    Written --> Observed: shell signal / timeout
    Observed --> Verified: read-back matches
    Written --> Verified: shell absent, read-back matches
    Verified --> Committed
    Written --> RollingBack: write/verify failure
    RollingBack --> RolledBack: CAS restore OK
    RollingBack --> Conflict: CAS failed
    Committed --> [*]
    RolledBack --> [*]
    Conflict --> [*]
```

| Stage | Action | Durable record |
|---|---|---|
| Preflight | Read, parse, validate, capability-check, diff | none |
| Prepared | Re-hash file, acquire lock, write journal | `journal.stage=prepared` |
| Snapshotted | Write snapshot temp → fsync → rename → verify | `journal.stage=snapshotted` |
| Written | Helper CAS-writes file (expected hash checked under `flock`) | `journal.stage=written`, new hash |
| Observed | Wait for `Config.settingsLoaded` / raw change, ≤ 2 s | `journal.stage=observed` |
| Verified | Re-read, compare managed paths and hash | `journal.stage=verified` |
| Committed | Prune ring to 10 | journal removed |
| RollingBack | Restore `before` values with CAS against written hash | `journal.stage=rolling-back` |
| RolledBack | New snapshot records the rollback; journal removed | — |
| Conflict | External edit detected; nothing overwritten; report paths | `journal.stage=conflict` |

### 3.3 Outcome vocabulary (A6)

| Outcome | Meaning | UI |
|---|---|---|
| `written` | File contains the new values; no reload observed within the window | "Applied to file — the shell has not confirmed the change" |
| `applied` | Shell emitted a configuration reload after the write | "Applied" |
| `verified` | Applied + file read-back + shell state agree on managed paths | "Applied and verified" |
| `failed_rolled_back` | Write or verification failed; previous values restored | "Failed — previous state restored" |
| `failed_conflict` | File changed concurrently; nothing written | "Not applied — configuration changed elsewhere" |

`verified` requires an actual comparison. Studio never upgrades a weaker outcome to a stronger one by
assumption.

### 3.4 Conflict detection

- `settingsHashBefore` is captured during Preflight.
- The helper re-computes the hash under `flock` immediately before rename; mismatch → exit code 3,
  nothing written.
- A concurrent edit by the Guide is therefore detected, not overwritten.
- Studio re-reads and re-plans; it never retries silently.

### 3.5 Rollback semantics

- Default restore touches only `managedPaths` listed in the snapshot.
- Three-way rule per path: `current == snapshot.after` → write `snapshot.before`; otherwise **conflict**
  for that path, reported, not forced.
- "Restore anyway" is available with explicit confirmation, creates a new snapshot first, and is
  labelled destructive.
- Restoring unrelated keys from `settingsBefore` is a separate, clearly marked recovery action.

### 3.6 Crash recovery

On Studio start, if `journal.json` exists and is not `committed`:

1. Compute the current file hash.
2. Equals `before` → nothing happened; discard journal.
3. Equals `after` → write completed; run Observe/Verify now; commit or roll back.
4. Neither → external edit during/after crash; never auto-write; present both options (restore
   snapshot / adopt current) with hashes and timestamps.

### 3.7 Retention

- Ring of 10, ordered by creation.
- A new snapshot is written and verified **before** the oldest is pruned.
- The snapshot referenced by an active journal is never pruned.
- Rollbacks create their own snapshot and consume a slot.

### 3.8 Shell process failure

Studio runs inside the shell, so an apply cannot begin while Serpantinum is stopped. Two cases remain:

- **The shell stops after the write:** Studio dies with it. The file is either old or new, never
  partial; the journal records the stage and the next launch resolves it (recovery rules above).
- **The shell is alive but the watcher does not fire within the window:** outcome is `written`, and
  Studio keeps the transaction pending for later confirmation. It never claims `verified`.

There is no scenario in which Studio reports success for a shell that was not running.

## Rationale

- Compare-and-swap turns "last writer wins" into "detect and ask".
- Path-scoped restore preserves unrelated user changes, which full-file restore would destroy.
- The journal makes every intermediate state observable and recoverable.
- Four outcome levels prevent the most common lie in configuration tools: "saved" when nothing read it.

## Consequences

### Positive

- Every apply is reversible and auditable.
- External edits and Guide writes cannot be silently lost.
- Crash recovery is deterministic.

### Negative / costs

- More moving parts than a single `Config.set`; justified by the safety requirement.
- Snapshot files contain the full settings document (location, paths): `0600`, never exported.
- A failed verification with an unresponsive shell leaves an intermediate state; the UI must explain it.

## Security and reliability implications

- Snapshot/journal directories `0700`, files `0600`.
- Paths inside snapshots are data, never used as filesystem paths without validation.
- Restore never writes outside `settings.json`.
- `flock` prevents two Studio instances from interleaving writes.
- Helper exits non-zero on any anomaly; Studio treats an unknown exit as failure and does not assume
  success.

## Rejected alternatives

B fails the recoverability requirement; C destroys unrelated changes; D is disproportionate and
surprising; E violates the no-daemon decision.

## Open questions

- Should snapshots be pruned by age as well as count? V1: count only, 10.
- Do we expose a "download diagnostics bundle" action? V1: copy paths to clipboard only.
- Is a 2 s observation window sufficient on slow machines? Configurable, default 2 s, max 5 s.

## Evidence

- G1 `06-config-theme-runtime.md` §1–2 (writer script, no backup, watcher signals).
- `Config.qml` writer script, `FileView` reload, `settingsLoaded` signal.
- G1 `04-capability-matrix.md` (value ranges).

## Implementation implications

- `studio-fileio` helper (POSIX sh): `sha256`, `snapshot`, `cas-write`, `restore-paths`, `flock`.
- All helper calls go through one QML wrapper that maps exit codes to transaction outcomes.
- Tests: kill -9 between stages; concurrent writer; read-only filesystem; disk full.
