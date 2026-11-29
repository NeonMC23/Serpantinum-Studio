# Security Threat Model

## 1. Scope and assets

| Asset | Sensitivity | Location |
|---|---|---|
| User configuration | High (location, paths, appearance) | `~/.config/serpantinum/settings.json` |
| Snapshots | High (full config copies) | `~/.local/state/serpantinum-studio/snapshots` |
| Installed QML | Medium (runs inside the shell) | `~/.local/share/serpantinum-studio` |
| Provider file | Medium (registers executable QML) | `~/.config/serpantinum/guide-tabs.json` |
| Theme documents | Untrusted input | User-chosen files |
| Journal / logs | Low–medium (paths, hashes) | State dir |

## 2. Trust boundaries

```mermaid
flowchart LR
    T[Theme file<br/>untrusted] -->|validate| V[Studio JS]
    V -->|plan only| P[Preview]
    V -->|validated values| X[Transaction]
    X -->|CAS write| C[settings.json]
    C -->|watch| S[Serpantinum]
    U[User] -->|consent| X
    D[studio-fileio<br/>trusted, fixed] --> C
```

Boundaries:

1. **Theme → Studio**: fully untrusted, data-only, schema-validated.
2. **Studio → settings.json**: writes only through the fixed helper, only validated values, only
   declared paths.
3. **Settings → shell**: the shell already trusts its own configuration; Studio's job is to keep the
   document well-formed.
4. **Local user → provider file**: the user can point Guide at arbitrary local QML. This is equivalent
   to existing config trust and is not mitigated by Studio beyond validation at install time.

## 3. STRIDE summary

| Category | Threat | Mitigation | Residual |
|---|---|---|---|
| Spoofing | Malicious theme impersonates a trusted author | Author is display-only; no signatures in V1 | Accepted; documented |
| Tampering | Theme modifies unrelated config keys | Managed-path allowlist; schema rejects unknown keys | Low |
| Tampering | Concurrent external edit overwritten | Compare-and-swap on file hash | Low |
| Repudiation | Apply cannot be attributed | Snapshot manifest records time, version, paths | Low |
| Information disclosure | Snapshots readable by other users | `0700` dir, `0600` files | Low |
| Information disclosure | Logs leak location/wallpaper paths | Log hashes and paths only, never values | Low |
| Denial of service | Huge theme file | 256 KiB cap before parse | Low |
| Denial of service | Deeply nested JSON | Schema depth is fixed; parser depth guard | Low |
| Elevation of privilege | Theme executes code | No code fields; strings inert; no URLs/paths | Low |
| Elevation of privilege | Path traversal in export/import | Filenames derived from a sanitized slug; no user path used for writes | Low |
| Elevation of privilege | Helper argument injection | argv only; no shell interpolation; content via temp file | Low |
| Tampering | Symlink attack on state dir | Refuse symlinked state root; `O_NOFOLLOW` semantics in helper where available | Low–medium |

## 4. Threat catalogue

### T1 — Malicious theme document

*Vector.* A theme contains `script`, `url`, `path`, or unexpected nested objects, or uses duplicate
keys to confuse a parser.

*Impact.* Code execution or data exfiltration if naively handled.

*Mitigation.* Strict schema (`additionalProperties: false`), no field accepts a location, duplicate-key
scanner, metadata rendered as text only, no dynamic evaluation anywhere in Studio.

*Residual.* A future field could introduce risk; schema review is a release gate.

### T2 — Oversized or pathological input

*Vector.* 50 MB JSON, 10 000 modules, deeply nested arrays.

*Impact.* UI freeze, memory exhaustion.

*Mitigation.* 256 KiB pre-parse cap; ≤ 64 modules/groups; arrays ≤ 8; `levels` ≤ 64; parse errors
handled; no recursive rendering of theme data.

### T3 — Path traversal on export

*Vector.* Theme name `../../.bashrc`.

*Impact.* File overwrite outside the chosen directory.

*Mitigation.* Export name is a slug derived from `metadata.name` (`[a-z0-9-]`, ≤ 64), written only to
the directory the user picked via a file dialog; no path is ever taken from theme content.

### T4 — Configuration corruption

*Vector.* Power loss, crash, concurrent writer, disk full.

*Impact.* Shell fails to start or loses settings.

*Mitigation.* Atomic rename; snapshot before write; journal; verification; helper exits non-zero on
short write; fsync before rename.

*Residual.* Filesystem that lies about durability; accepted.

### T5 — Failed rollback

*Vector.* Rollback cannot write (permissions, disk full) or conflicts with a new user edit.

*Impact.* User stuck in an undesired state.

*Mitigation.* Rollback is itself snapshotted; conflicts are reported per path, never forced; full
document restore is available as a last resort; the shell's own file remains valid JSON throughout.

### T6 — Upstream drift

*Vector.* Shell update changes a key, a face path, or removes the hook.

*Impact.* Feature silently stops working; Studio writes a key the shell ignores.

*Mitigation.* Version gate + capability manifest + read-only on untested versions; verification after
write; doctor.

### T7 — Local tampering with installed QML

*Vector.* Another local process modifies Studio's QML.

*Impact.* Arbitrary code in the user's session.

*Mitigation.* Out of scope for a user-local install (same trust as the shell itself). The manifest
hash detects modifications and doctor reports them; upgrades refuse to overwrite silently.

### T8 — Snapshot privacy

*Vector.* Snapshots contain location and wallpaper paths; backups copied to a shared folder.

*Impact.* Privacy leak.

*Mitigation.* `0600`, documented, never exported, no cloud sync, no telemetry.

### T9 — Social engineering

*Vector.* A theme README instructs users to run a shell command.

*Impact.* User executes code outside Studio's control.

*Mitigation.* Studio never instructs users to run commands to install themes; import is in-UI only;
documentation warns that Studio themes never require shell commands.

## 5. Security requirements (normative)

1. No `eval`, no `Function`, no dynamic QML loading from theme content.
2. No network access in V1 (no HTTP client at all).
3. No file path from theme content is ever used for I/O.
4. All writes go through the fixed helper and the managed-path allowlist.
5. Snapshots and journal are `0600` in a `0700` directory.
6. Theme size is capped before parsing.
7. Unknown keys are rejected.
8. Logs never contain configuration values that are personal (location, wallpaper paths).
9. Export filenames are sanitized.
10. The provider file is written atomically and validated after writing.

## 6. Residual risks accepted in V1

| Risk | Why accepted |
|---|---|
| No theme signatures | Key distribution and UX cost outweigh V1 benefit; strict validation bounds impact |
| Local QML is trusted | Same trust model as the shell; cannot be solved from inside |
| No sandbox for preview | Preview runs in-process by design; isolation is by construction and tests |
| User can edit `settings.json` badly | The shell already owns that risk; Studio refuses to operate on invalid JSON |

## 7. Review triggers

Re-open this model if: theme bundles gain assets, networking, signing, a catalogue, per-monitor
profiles, or if Studio ever writes outside the declared paths.
