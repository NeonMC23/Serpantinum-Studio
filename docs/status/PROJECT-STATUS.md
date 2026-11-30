# Project Status

Date: 2026-11-30 · Branch: `main` · Status: **Developer Preview**

## Authoritative state

| Item | Value |
|---|---|
| Repository | `NeonMC23/Serpantinum-Studio` |
| Default branch | `main` |
| Consolidated head | see `git log -1` on `main` |
| Upstream reference | `ilyamiro/serpantinum` @ `v2.6.0` (`2f62c88c`); current upstream `141d791` still lacks the extension points |
| Upstream policy | **Integration declined** — PR #645/#646 closed by maintainer; see `UPSTREAM-INTEGRATION-DECISION.md` |
| Open upstream PRs | [#642](https://github.com/ilyamiro/serpantinum/pull/642) Guide provider (parent amended); [#645](https://github.com/ilyamiro/serpantinum/pull/645) module style resolver; [#646](https://github.com/ilyamiro/serpantinum/pull/646) preview states |
| Release | None published |
| Installed environment | Never modified by Studio |

## Native integration and full-bar preview (verified)

The real patched Guide was launched with an isolated XDG configuration. Bar → Appearance resolves and
the Studio page loads inside the Guide host; screenshot at `docs/screenshots/guide-bar-appearance.png`.
The page no longer renders a second navigation rail beside Guide. A full-bar preview uses the real
module faces from `bar.modules`.

## Latest interface work (2026-11-30)

The Studio page was rebuilt: navigation rail (Overview, Appearance, Themes, Advanced), a global editor
with segmented controls and toggles, a master–detail module editor with search, variant chips,
inheritance and reset, a colour picker, a theme gallery with file dialogs, and a diagnostics page.
Five screens were captured and inspected (`docs/screenshots/`, `docs/development/VISUAL-REVIEW.md`).

The interface is now a credible developer preview, not a final visual sign-off. The colour picker and
theme-editor screens were not captured at 1.25/1.5 scale or in a light palette.

## What genuinely works

- Studio page loads inside a live Quickshell runtime; detects 15 modules from `BarModuleRegistry.qml`.
- Strict `.sstudio.json` validation: unknown keys, duplicate keys, 256 KiB cap, 22-colour palette, legacy conversion.
- Theme library: save, duplicate, rename, delete, import, export, apply, validated on every read.
- Transactions: snapshot, journal, compare-and-swap write, read-back verification, three-way restore, crash recovery, ten-snapshot retention.
- `studio-doctor` diagnostics and provider repair; per-user install/uninstall; deterministic tarball.

## Runtime integration status

- PR-2 (#645): resolver + adoption in kb, wifi, bt, vol, bat (background), sysmon, left, weather, tray,
  timedate (pill), media (button fill), workspaces (pills). Roles not consumed by a face are removed from
  Studio's manifest. A runtime test against a shell with PR-2 applied has **not** been performed.
- PR-3 (#646): `previewState` + `previewHovered`/`previewActive`; adopted in Wi-Fi, volume, battery and
  keyboard layout, with hover on Wi-Fi/keyboard. Studio scenario controls activate only when the probe
  finds the contract. Runtime verification is pending.
- Native Bar → Appearance navigation is implemented in PR #642 but not exercised in a live patched
  Guide.

## What does not work yet

- Per-module colours on vanilla Serpantinum: requires PR-2.
- Synthetic preview states: requires PR-3.
- Border/radius roles are not consumed by faces; Studio no longer offers them.
- Guide entry: requires PR-1 (open, unmerged).
- Runtime reload confirmation: no supported query interface; `applied`/`reloaded` are never claimed.
- Desktop visual validation: postponed by the owner.
- AUR package: PKGBUILD metadata validates; package never built.

## Test evidence

```
Qt Quick Test:        31 passed / 0 failed
Shell helper:         passed
Apply/revert:         passed (verified, 2 snapshots)
Crash recovery:       passed
Theme library:        passed
Packaging lifecycle:  passed
qmllint:              0 errors
```

## Release classification

**Developer Preview / fork-only experiment.** Upstream has declined the integration contracts; native placement is not approvable in stock Serpantinum. It is not a Release Candidate: PR-1/PR-2 are unmerged, PR-2/PR-3 are absent, no
desktop review, no AUR build. Stable V1 additionally requires merged integration and visual sign-off.

## Current blockers

| Blocker | Owner | Next action |
|---|---|---|
| PR-1 review/merge | Upstream maintainer | Await review; keep branch |
| PR-2 implementation | Studio project | Implement resolver migration with visual fixtures |
| PR-3 implementation | Studio project | Implement preview state contract after PR-2 |
| Desktop visual review | User | Deferred |
| AUR build validation | Studio project | Build in a clean Arch environment |

## Final product direction (Phase 1.1)

Integration target is **Settings → Bar → Appearance**, implemented by extending the provider with an
optional `parent` field. See `docs/status/PHASE-1.1-RECONCILIATION.md` and
`docs/product/MODULE-INVENTORY.md` (15 modules, 42 variant blocks at v2.6.0, 43 at current HEAD).

## Where to look

- Product next: `docs/product/PRODUCT-REQUIREMENTS.md`
- Next campaign: `docs/roadmap/OVERNIGHT-CAMPAIGN-SPECIFICATION.md`
- UI audit: `docs/audit/STUDIO-IMPLEMENTATION-AUDIT.md` §UI
- Integration decision: `docs/architecture/INTEGRATION-ARCHITECTURE.md`
- Upstream strategy: `docs/architecture/UPSTREAM-CONTRIBUTION-PLAN.md`
