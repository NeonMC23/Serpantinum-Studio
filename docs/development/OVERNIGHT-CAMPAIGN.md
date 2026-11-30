# Overnight Development Campaign — Log

> Phase 1 (2026-11-30) consolidated all work onto `main`, retired the integrated branches, fixed CI,
> and produced the product, UX, visual, roadmap and testing specifications. Authoritative status:
> `docs/status/PROJECT-STATUS.md`. The sections below are the historical G3 campaign record.

| Field | Value |
|---|---|
| Start | 2026-11-30 |
| Branch | `implementation/g3-v1` |
| Baseline | `architecture/g2-design` @ `f035752` |
| Upstream reference | Serpantinum `v2.6.0` (`2f62c88c`), read-only clone |
| Release target | Developer Preview unless PR-1/PR-2 are merged |

## Status board

| Milestone | Status | Note |
|---|---|---|
| M0 Bootstrap and CI | Complete | README, CI workflow, AGPL license, development layout |
| M1 QML package and Guide integration | Complete with limitations | Page, fallback, provider installer pending; live Guide load requires PR-1 |
| M2 Capability registry | Complete | Manifest + runtime probes + read-only rules |
| M3 Theme validation and library | Complete | Save, duplicate, rename, delete, import, export, apply; integration-tested |
| M4 Transactions and file I/O | Complete (core) | Helper + QML engine; apply/revert verified; crash recovery pending |
| M5 Palette and style editor | Complete with limitations | Colour roles + radius; invisible on vanilla 2.6.0 until PR-2 |
| M6 Preview host | Complete with limitations | Real faces via absolute URL; loads in Quickshell; visual capture not performed |
| M7 Synthetic states | Blocked | Requires PR-3 |
| M8 Compatibility and diagnostics | Complete | Capability report, read-only mode, `studio-doctor` with repair |
| M9 Packaging | Complete with limitations | Tarball built/installed/uninstalled; PKGBUILD metadata validates; package build not run |
| M10 Testing and documentation | Complete with limitations | 28 Qt tests, shell tests, two integration tests, packaging test, user docs |

## Decisions made during the campaign

| Date | Decision | Reason |
|---|---|---|
| 2026-11-30 | Studio reads `settings.json` directly through Quickshell `FileView` instead of importing `Config` | Studio QML lives outside the shell tree and cannot import its singletons; direct file access keeps it independent |
| 2026-11-30 | Preview loads faces by absolute URL and injects a stub widget | Faces resolve their own relative imports; no shell code is copied into Studio |
| 2026-11-30 | Length-prefixed stdin protocol for writes | Quickshell `Process` cannot close stdin; `cat` would block forever |
| 2026-11-30 | Transaction outcome is `written`/`verified`; `applied`/`reloaded` are not claimed | Studio can verify the file, not the shell's internal reload without an upstream status contract |
| 2026-11-30 | Journal written before every CAS write; cleared only after verification | Crash recovery is provable; the journal is also the recovery UI trigger |

## Test evidence

| Suite | Command | Result |
|---|---|---|
| Core JS/QML | `qmltestrunner -input tests/qml -platform offscreen` | 20 passed, 0 failed |
| File helper | `bash tests/shell/run.sh` | passed |
| Apply/revert | `bash tests/integration/run.sh` | passed, 2 snapshots, config restored |
| Crash recovery | `bash tests/integration/crash-recovery.sh` | passed, journal honoured and cleared |
| Packaging lifecycle | `bash tests/packaging/run.sh` | passed, source tree hash unchanged |

## Commits

| Hash | Subject |
|---|---|
| `0ba6bee` | feat: implement core validation, capabilities and transaction primitives |
| `13393b1` | feat: add Studio page, preview host and verified apply/revert flow |
| `d528572` | feat: add crash recovery, doctor, installer and packaging |
| `802984b` | docs: record upstream contribution status |
| `c80622c` | test: keep language check free of literal accented characters |
| pending | feat: complete theme library and release tarball |

## Blockers

| Blocker | Impact |
|---|---|
| Upstream fork/PR creation requires an authenticated GitHub API session (SSH key alone cannot create a fork) | PR-1/PR-2/PR-3 cannot be submitted yet; patches can be prepared locally |
| No headless compositor in the campaign environment | Visual regression capture must be run on a real session |
| Quickshell built against Qt 6.12.0 while the system has 6.12.1 | Runtime warnings during tests; not a Studio defect |
| No authenticated GitHub API session | Fork `NeonMC23/serpantinum` cannot be created; PR-1 patch prepared but not submitted |
| PR-2/PR-3 not implemented | Per-module colours are inert on vanilla shells; synthetic states unavailable |
| PR-1 submitted | https://github.com/ilyamiro/serpantinum/pull/642 (open, awaiting review) |
