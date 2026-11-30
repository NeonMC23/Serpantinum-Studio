# Serpantinum Studio — Project Status and Resumption Handover

| Field | Value |
|---|---|
| Status | **TEMPORARILY PAUSED** |
| Paused on | 2026-11-30 |
| Reason | Project owner decided to pause Studio development and manage Serpantinum colours manually for now |
| Repository | `NeonMC23/Serpantinum-Studio` |
| Branch | `main` |
| Last code commit | `8b3275a` |
| Pause documentation | commit after `8b3275a`; see `git log -1` |
| License | AGPL-3.0 |
| Working tree | clean at pause |

## 1. What the pause means

- There is **no active feature-development campaign**.
- There is **no committed development or release date**.
- There is **no authorization to continue implementation autonomously**.
- The product is **not complete and not release-ready**.
- All source code, commits, branches, pull requests, tests, screenshots and technical documents are
  preserved.
- The project may resume later from this exact state.
- Development must resume only after an explicit request from the project owner.

The owner will manage appearance colours manually through their existing Serpantinum setup in the
meantime.

## 2. Current repository state

| Item | Value |
|---|---|
| Local path | `~/Documents/CODE LOCAL/Serpantinum-Studio` |
| Remote | `git@github.com:NeonMC23/Serpantinum-Studio.git` |
| Branch | `main` |
| HEAD | `8b3275a` (`feat: warn on live standalone target`) |
| CI | success on `8b3275a` |
| Tags / releases | none |
| Installed Serpantinum | untouched (`2.6.2`) |

## 3. Implementation overview

Studio is a QML/Quickshell application with a POSIX file helper. It has two runtime modes:

1. **Standalone** (`./run-dev.sh`) — the current product direction. It opens a window and works on a
   safe copy of the installed settings by default. `--live` targets the real configuration explicitly.
2. **Legacy patched-Guide harness** — proof that a provider-based Guide page works in a patched
   checkout. It is retained for compatibility tests, not as a supported upstream feature.

Main components:

| Component | Location |
|---|---|
| QML page and navigation | `qml/StudioTab.qml`, `qml/StudioFallback.qml`, `qml/views/` |
| Backend, probes, apply flow | `qml/StudioBackend.qml` |
| Validation, capability, transaction, library logic | `qml/core/*.js` |
| Atomic file operations | `bin/studio-fileio` |
| Capability manifest | `share/capabilities.json` |
| Diagnostics | `bin/studio-doctor` |
| Standalone host | `standalone/shell.qml`, `run-dev.sh` |
| Transaction/snapshot engine | `qml/core/Transaction.js`, `bin/studio-fileio` |

## 4. Actual state of the upstream pull requests

Verified 2026-11-30:

| PR | Purpose | State | Head |
|---|---|---|---|
| [#642](https://github.com/ilyamiro/serpantinum/pull/642) | Guide provider with optional `parent` | **OPEN**, mergeable; includes an upstream `master` merge commit | `d61d651` |
| [#645](https://github.com/ilyamiro/serpantinum/pull/645) | `bar.moduleStyles` resolver and face adoption | **CLOSED** by the maintainer, not merged | `3758470` |
| [#646](https://github.com/ilyamiro/serpantinum/pull/646) | Preview-state contract | **CLOSED** by the maintainer, not merged | `71342a5` |

The maintainer's closing comment on #645/#646 states that external Studio integration will not be
supported in the shell. Details: `docs/status/UPSTREAM-INTEGRATION-DECISION.md`.

No PR was merged, closed or modified by Studio during the pause. Do not reopen them without an owner
decision.

## 5. Integration limitations and unverified behavior

| Area | State |
|---|---|
| Stock Serpantinum 2.6.2 | No resolver and no preview contract |
| Per-module colours | Unsupported on stock; UI hides roles |
| Synthetic preview states | Unsupported on stock; scenario controls stay hidden |
| Native Bar → Appearance | Proven only in a patched Guide checkout, not supported upstream |
| Installed machine drift | Installed `KbFace.qml` calls `moduleColor`, but its `BarFaceBase.qml` lacks it; keyboard preview may fail on this machine |
| Reload confirmation | No supported query interface; `applied`/`reloaded` are never claimed |
| Full-bar preview | Uses installed faces; some right-zone faces did not appear in the last capture |
| Desktop visual review | Not completed |
| AUR package | Metadata validates; package never built |

## 6. Tests and packaging (last verified)

```text
Qt Quick Test:        31 passed / 0 failed
Shell helper:         passed
Apply/revert:         passed, verified
Crash recovery:       passed
Theme library:        passed
Guide harness:        passed (patched checkout)
Packaging lifecycle:  passed (isolated HOME)
qmllint:              0 errors
CI:                   success on 8b3275a
```

Not verified: clean `makepkg` build, real desktop visual review, runtime with PR-2/PR-3 applied on a
running shell, 1.25/1.5 scale and light palette.

Screenshots are in `docs/screenshots/` and `docs/screenshots/pr2/`; the visual review is
`docs/development/VISUAL-REVIEW.md`.

## 7. Architecture decisions and safety guarantees

- Independent application; no dependency on a patched Guide.
- Configuration is read/written through `settings.json` with an explicit managed-path list.
- 22-name palette contract; four editor-only names are rejected.
- Themes use the versioned `.sstudio.json` schema, 256 KiB cap, strict unknown-key rejection, no code
  or external resources.
- Apply flow: preflight, snapshot, journal, compare-and-swap, verification, ten-snapshot retention,
  three-way rollback, crash recovery.
- Unknown shell versions become read-only.
- Matugen is never toggled or overwritten silently.
- Development mode writes only under `~/.local/state/serpantinum-studio/dev/`; `--live` is explicit.
- The installed Serpantinum tree is never modified.

## 8. Outstanding work, in priority order

1. **Product decision** — choose between a maintained fork, a different integration proposal, a
   standalone-only product, or leaving the project paused.
2. **Stock compatibility depth** — per-module colours and preview states cannot exist without a host
   contract that upstream declined.
3. **Preview reliability** — guard against host-side face drift; restore the missing right-zone modules
   in the full-bar preview.
4. **Visual completion** — colour picker, invalid hex, hover/active, read-only/error, narrow layout,
   1.25/1.5 scale, light palette, Guide screenshot refresh.
5. **Variant interaction** — currently applies immediately through a transaction rather than preview
   first.
6. **Packaging** — clean AUR build and lifecycle validation.
7. **Accessibility** — reduced-motion handling, keyboard walkthrough, contrast audit.
8. **Documentation** — update statements when work resumes.

## 9. Resume locations

| Resource | Location |
|---|---|
| Studio repo | `~/Documents/CODE LOCAL/Serpantinum-Studio`, branch `main` at `8b3275a` |
| Studio remote | `git@github.com:NeonMC23/Serpantinum-Studio.git` |
| Serpantinum fork | `git@github.com:NeonMC23/serpantinum.git` |
| Fork branches | `studio/pr-1-guide-provider`, `studio/pr-2-module-styles`, `studio/pr-3-preview-states` |
| Product direction | `docs/status/INDEPENDENT-PRODUCT.md` |
| Architecture | `docs/architecture/` |
| Roadmap (paused) | `docs/roadmap/IMPLEMENTATION-ROADMAP.md` |
| Next-campaign brief (paused) | `docs/roadmap/OVERNIGHT-CAMPAIGN-SPECIFICATION.md` |
| Tests | `tests/qml`, `tests/shell`, `tests/integration`, `tests/packaging` |
| Launcher | `./run-dev.sh` |

## 10. Resume instruction

**Do not resume development until the project owner explicitly requests it.** On resumption:

1. Re-audit the installed Serpantinum version and configuration.
2. Re-check the open/closed state of PR #642/#645/#646.
3. Re-run the full test suite before changing code.
4. Start from the priority list above and confirm the product direction first.

This document records facts as of 2026-11-30. Historical campaign reports remain in
`docs/development/` and `docs/audit/` and may describe states that no longer apply.
