# 07 — Upstream Integration Proposal

## 1. The blocker

V1 as approved requires per-module visual customization of every registered bar module (background,
accent, text, hover, active, per-module radius/spacing where meaningful). Upstream v2.6.0 provides
**none** of that; it provides style variants, visibility flags and global bar/palette properties
(`04-capability-matrix.md`).

Two upstream capabilities are therefore prerequisites, not nice-to-haves:

| Prerequisite | Needed by | Current state |
|---|---|---|
| Guide page registration hook | INT-1 | Missing (`tabsModel` is static) |
| Per-module palette resolution (roles + precedence) | MOD-1/3/4, THM-7 | Missing |
| Preview state override contract | PRV-3 | Missing (`isPreview` is a boolean with hardcoded values) |

D2 assumed "one small reviewed patch". The evidence says the second and third items are **medium**
changes. This document asks for an explicit decision rather than silently reinterpreting D2.

## 2. Recommended package: "Appearance extension points"

Three independent, individually reviewable upstream pull requests. All are additive and inert when
Studio is absent.

### PR-1 — Guide tab provider (small, ~30 lines)

- Guide reads optional `~/.config/serpantinum/guide-tabs.json` (validated: `id`, `key`, `name`, `icon`,
  absolute `file` URL) and appends entries to `tabsModel`.
- Reject non-local schemes; ignore malformed entries; never execute anything.
- Documentation in `docs/configure/`.
- Benefit to upstream: a documented extension point for any companion project, not a vendor hook.

### PR-2 — Bar palette resolver (medium, ~200–300 lines, mostly mechanical)

- `BarFaceBase`: resolve `background`, `text`, `accent`, `hover`, `active`, `border` from
  `bar.moduleColors[moduleId]`, then `bar.groupColors[groupId]`, then the global palette.
- Derive hover/active by luminance rather than ad-hoc `Qt.lighter/darker` where a role is provided;
  keep the existing expression as fallback.
- Route the 29 `accentColor` and 18 `textColor` sites (and their literals) through the resolver.
- Make `groupColors` effective in the live bar (today it is dead outside the Guide drag box).
- Default: `moduleColors`/`groupColors` absent → byte-identical behaviour. Regression risk is
  therefore bounded to refactoring errors, which golden-image tests can catch.

### PR-3 — Preview state contract (small–medium, ~60–100 lines)

- `BarFaceBase`: `property var previewState: null`.
- Faces read `previewState?.x ?? currentValue` for documented state fields (wifi, bt, vol, bat, kb,
  sysmon, media, workspaces).
- Replace the hardcoded `isPreview ? "Home-WiFi" : …` values with defaults supplied by the contract.
- Powers Guide's own module previews as much as Studio's.

**Estimated total:** ~300–450 changed lines across ~35 files, split into 3 PRs.
**Reviewability:** PR-1 and PR-3 are small and self-contained; PR-2 is mechanical but broad and should
be split into "resolver + fallback" and "per-module routing" commits.

## 3. Alternatives and their product consequences

| Path | Product consequence | Risk |
|---|---|---|
| A. Full package above | V1 as approved | Depends on upstream review; timeline outside Studio's control |
| B. PR-1 only + V1-lite UI | Ships bar-level styling, style variants, palette bundles, preview with live data; **no per-module colours, no state previews** | Honest, fast, but the brief's differentiator is absent |
| C. Studio-owned face fork | All features without upstream | Violates PRV-2/MOD-2, permanent drift, 38 files to maintain — **not recommended** |
| D. Install-time patching of the shell | All features locally | Contradicts spec §10; destroyed by every upgrade; support burden |

## 4. The installed-tree prototype

The installed environment already contains the seed of PR-2 (`BarFaceBase.moduleColor` + `KbFace`),
uncommitted and unmanaged. Options:

1. Upstream it properly as part of PR-2 (recommended if you authored it).
2. Revert it and rely on a clean install (recommended if it was an experiment by a previous session).
3. Keep it locally and treat the environment as "contaminated" for all further testing.

Leaving it in place while developing Studio would make every test result ambiguous.

## 5. Decision requested

| ID | Question | Recommendation |
|---|---|---|
| G1-D1 | Accept a **medium** upstream feature (3 PRs, ~300–450 lines) instead of D2's "one small patch"? | **Yes**, scoped and split as above |
| G1-D2 | If upstream declines or stalls, ship V1-lite (option B) or delay V1 until the feature lands? | Ship V1-lite + keep per-module styling as V1.1; do not fork faces |
| G1-D3 | Fate of the installed prototype (`moduleColor` + `KbFace`) | Decide before G2; document the installed environment state |
| G1-D4 | Is the Guide tab provider (PR-1) acceptable as a generic upstream feature, or should Studio carry an installer-managed patch until merged? | Prefer upstream PR; installer patch only with explicit consent and uninstall support |

Until these are answered, G2 can design the **Studio-side** architecture (ownership, schema, snapshots,
capability model), but cannot freeze the styling or preview design.
