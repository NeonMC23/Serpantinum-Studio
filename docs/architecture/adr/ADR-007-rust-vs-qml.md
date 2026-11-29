# ADR-007 — Runtime Technology: Rust vs QML

| Field | Value |
|---|---|
| Status | Accepted |
| Approved | 2026-11-30 — G2 finalization — architecture package |
| Date | 2026-11-30 |
| Deciders | Project owner |
| Related | G1 `06-config-theme-runtime.md`, `ADR-005`, `ADR-008` |

## Context

Studio must validate theme documents, manage snapshots, perform atomic writes with conflict detection,
and expose a Guide page. Serpantinum itself is QML on Quickshell; its configuration writer is a shell
script invoked from QML; its theme sorter is a Python script. There is no existing Rust component and
no IPC service dedicated to settings.

The product spec forbids adding dependencies without justification, requires no unnecessary daemon,
and prefers the simplest architecture that meets reliability and security needs.

## Problem

Does Studio need a native component (Rust) for correctness, or can QML plus the shell's existing
mechanisms provide the same guarantees?

## Requirements

1. Strict JSON validation (schema + semantic).
2. Atomic, compare-and-swap file writes with `flock`.
3. Snapshot ring, journal, crash recovery.
4. No daemon; low startup cost.
5. Packaging on Arch/Fedora/Void/Gentoo, x86_64 and aarch64.
6. Testability of validation and transaction logic.
7. Minimal operational surface for an extension that runs inside someone else's shell.

## Alternatives

| # | Option | Assessment |
|---|---|---|
| A | QML only + one shipped POSIX shell helper (`studio-fileio`) | Chosen |
| B | QML + Rust helper binary invoked per operation (no daemon) | Viable, but adds a build/ABI matrix for functionality already available |
| C | Rust daemon with a socket | Rejected: daemon, lifecycle, IPC, permissions, failure modes |
| D | QML + Python helper | Python is already used upstream, but adds a runtime dependency not guaranteed on minimal installs |

## Decision

Adopt **A**: all logic in QML/JS, with one small POSIX `sh` helper for operations QML cannot make
atomic (hash, `flock`, fsync, rename, snapshot copy). The helper interprets no configuration and
performs fixed operations on validated arguments.

## Evidence

| Need | QML/JS capability | Verdict |
|---|---|---|
| JSON parse | Native `JSON.parse` | Sufficient (< 256 KiB cap) |
| Schema validation | Hand-written validator (~300 lines) + CI cross-check against the schema | Sufficient; deterministic, testable |
| Atomic write | `mv` within the same directory | Already the upstream pattern |
| Compare-and-swap | `sha256sum` + `flock` + `mv` in helper | Sufficient |
| Snapshot copy | `cp` + fsync + rename | Sufficient |
| Journal | Small JSON file via the same helper | Sufficient |
| UI | QML | Native |
| Preview | Existing QML faces | Native |

Performance: a 256 KiB JSON document validates in single-digit milliseconds in QML's JS engine; the
snapshot ring is bounded at 10 files; no operation is on a frame-critical path.

## Why not Rust

- The heavy parts (atomicity, locking) are filesystem primitives, not computation; a shell helper
  expresses them with less surface than a binary.
- A Rust binary means per-architecture builds, static linking decisions, packaging in four distro
  families, a second toolchain in CI, and an upgrade path coordinated with Studio releases.
- It would duplicate the upstream writer pattern, creating two different write mechanisms for the same
  file.
- The threat model does not require memory safety against untrusted native input: input is JSON,
  parsed in a sandboxed JS engine, and the helper receives validated paths and content.

## When Rust would become justified

Any of the following would reopen this ADR:

1. Theme bundles exceeding ~1 MiB, where JS validation latency becomes visible.
2. Cryptographic signing/verification of themes with a maintained keyring.
3. A community catalogue client with networking, caching, and concurrency.
4. Three-way merges of large configuration documents with structural diffs.
5. A measured reliability problem in the QML transaction layer that cannot be fixed in JS.
6. Upstream adopting a settings service with a native client contract.

## Consequences

### Positive

- No new runtime dependency, no daemon, no IPC surface.
- Packaging is a QML tree + one script; uninstall is a directory removal.
- The write path matches how Serpantinum already writes settings.
- Tests can run the validator and transaction logic headlessly.

### Negative / costs

- The validator is hand-written and must be kept in sync with the published JSON Schema (CI check).
- Shell helper portability must be verified (`flock`, `sha256sum`, `mv`, `fsync` semantics).
- Error handling across the process boundary must map exit codes carefully.

## Security and reliability implications

- The helper is fixed-purpose; arguments are passed as `argv`, never interpolated into a shell string.
- Paths are validated to live under the config/state roots before any helper call.
- Content is passed via a temporary file with `0600`, not via argv (avoids length and quoting issues).
- `set -eu`, explicit exit codes, no `eval`, no globbing.
- A helper failure is treated as a transaction failure, never as success.

## Rejected alternatives

B and C add distribution and lifecycle cost without new guarantees; D adds a dependency that is not
guaranteed across the supported distributions.

## Open questions

- Should the helper be POSIX `sh` or `bash`? V1 targets `sh` for portability; if `flock` semantics
  differ, document the util-linux requirement.
- Should the helper be checksum-verified at load? Yes — part of the install manifest.

## Implementation implications

- `bin/studio-fileio` (~150 lines) with subcommands and documented exit codes.
- JS modules: `Validator.js`, `Transaction.js`, `Snapshots.js`, `Capabilities.js`.
- CI: shellcheck, `sh -n`, helper integration tests on a temp directory, validator fixtures.
- No Rust toolchain in CI.
