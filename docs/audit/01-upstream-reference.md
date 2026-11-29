# 01 — Upstream Reference and Drift

## 1. Official repository

| Item | Value |
|---|---|
| Remote | `https://github.com/ilyamiro/serpantinum.git` [V] |
| Default branch | `master` [V] |
| Audited tag | `v2.6.0` → commit `2f62c88c6ba217d11f3891b0246c9f0a1fe79d89` (2026-11-29) [V] |
| License | AGPL-3.0 (`LICENSE.md`) [V] |
| Shell runtime | Quickshell + QML (`src/quickshell`) [V] |
| Install target | `~/.local/share/serpantinum/{bin,src}` [V: `install/modules/deploy.sh:537,563`] |

The installer performs `cp -r "$REPO_ROOT/src/." "$TARGET_BASE/src/"` — a copy deploy, not a git
checkout. The installed tree therefore carries **no VCS history and no provenance metadata**.

## 2. How the reference was pinned

```
git ls-remote --tags https://github.com/ilyamiro/serpantinum.git   # v2.6.0^{} = 2f62c88c…
git clone --depth 1 --branch v2.6.0 … /tmp/opencode/serpantinum-upstream
```

The installer checkout in `~/.cache/serpantinum-installer` reports the same commit and a clean
worktree, so S1 and S2 agree. S1 is used for every normative claim in this audit.

## 3. Installed environment vs upstream

`diff -rq` between S2 and S3 over the deployed `src` tree:

```
Files …/src/quickshell/bar/BarFaceBase.qml differ
Files …/src/quickshell/bar/faces/kb/KbFace.qml differ
```

Exactly two files differ. Both differences implement a **budding per-module colour API**:

1. `BarFaceBase.qml` — new helper [O]:

```qml
function moduleColor(role, fallback, moduleKey) {
    const id = moduleKey || (activeTarget && activeTarget.moduleId ? activeTarget.moduleId : "");
    const colors = readSetting("moduleColors", "moduleColors", {});
    ...
    const value = moduleColors[role];
    if (value === undefined || value === null || value === "") return fallback;
    return value;
}
```

2. `KbFace.qml` — both keyboard pills now resolve their background through
   `root.moduleColor("background", <previous literal>, "kb")` [O].

No other face consumes `moduleColor`, and the helper does not exist upstream at all [V].
The installed `settings.json` additionally contains:

```json
{
  "moduleColors": { "kb": { "background": "#78966C" } },
  "groupColors": { "g_kb": "#78966C", "g_sysmon": "#73958D" }
}
```

`groupColors` is written by the Guide (`guide/bar/general/BarGeneralState.qml`) and is valid upstream
input; `moduleColors` is not read by any upstream code path.

**Interpretation.** The installed environment is a development experiment, not a shipped state.
It demonstrates the *shape* of the feature Studio needs (a role-based per-module override with
fallback), and it confirms the feature is absent upstream. It is not evidence that the capability
exists, and it must not be treated as a compatibility baseline.

**Action required from the project owner:** confirm whether this local patch is yours/approved.
It is uncommitted, untracked by any upstream branch, and would be overwritten by a reinstall.

## 4. Implications for the audit

- All capability claims in `04-capability-matrix.md` are based on S1 only.
- The drift is reported as a product risk (unmanaged local modification of the user's shell), not as
  a feature of Serpantinum.
- Studio must never depend on this patch being present; a compatible Studio build must detect and
  report its absence.
