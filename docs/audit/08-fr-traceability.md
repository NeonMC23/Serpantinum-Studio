# 08 — Requirement Traceability

Legend: **Supported** = upstream already provides it · **Studio-owned** = no upstream change needed,
Studio implements it · **Needs upstream** = requires a Serpantinum change · **Blocked** = needs a
product decision · **Process** = development/release practice.

| FR | Status | Evidence / constraint | Action for G2 |
|---|---|---|---|
| INT-1 Guide page | **Needs upstream** | `tabsModel` static (`GuidePopup.qml:623`); no plugin API | Specify provider contract (`07`, PR-1) |
| INT-2 Independent project | **Process** | Installer copies `src/.`; no package ownership | Define install layout, upgrade policy |
| INT-3 No runtime source modification | **Studio-owned** | N/A | Enforce in design + tests |
| MOD-1 Registry coverage | **Supported** (inventory) | 15 types; `focus`/`info` have no visual props | Capability manifest generated from registry + audit |
| MOD-2 Semantic preservation | **Supported** | Presentation is separate from state logic | State regression matrix per module |
| MOD-3 Capability accuracy | **Studio-owned** | Capability must be gated per property | Manifest-driven UI; hide unsupported |
| MOD-4 Styling precedence | **Needs upstream** | `groupColors` dead in live bar; no `moduleColors` | Fold into PR-2; document `module > group > theme` |
| MOD-5 Variant compatibility | **Studio-owned** | 38 faces, 42 variant blocks (v2.6.0; 43 at current HEAD) | Visual regression matrix |
| PRV-1 Preview isolation | **Supported** (structural) | Preview stub never writes config; input disabled | Add diff-based test on `settings.json` |
| PRV-2 Rendering fidelity | **Supported** | Reuse `BarModulePreview` + `BarPreviewWidget` | Reuse, do not reimplement |
| PRV-3 State simulation | **Needs upstream** | `isPreview` boolean; states hardcoded per face | PR-3 contract |
| PRV-4 State clarity | **Studio-owned** | — | UI labelling rules |
| THM-1 Local management | **Studio-owned** | — | Theme store design |
| THM-2 Import validation | **Studio-owned** | No validation upstream; `Nightfox.json` empty | JSON Schema + allowlist validator |
| THM-3 Portability | **Studio-owned** | Presets are loose `{name, colors}` | Self-contained envelope |
| THM-4 Snapshot first | **Studio-owned** | Writer has no backup (`Config.qml:29`) | Snapshot store + atomic apply |
| THM-5 Restore previous | **Studio-owned** | No rollback upstream | Restore engine + tests |
| THM-6 Reset defaults | **Supported** (source) | `config/serpantinum/settings.json` template | Versioned defaults profile from template |
| THM-7 Bundle contents | **Needs upstream** (bar styling keys) | No per-module styling keys exist | Define envelope after PR-2 shape is agreed |
| THM-8 Versioned format | **Studio-owned** | — | `schemaVersion` + docs |
| SAF-1 No code execution | **Studio-owned** | — | Allowlist schema, no URLs/paths/scripts |
| SAF-2 Preserve unrelated settings | **Studio-owned** | Merge semantics exist in installer, not runtime | Managed-key diff apply |
| SAF-3 Failure handling | **Studio-owned** | Atomic write only, no transaction | Validate → snapshot → write → verify → rollback |
| SAF-4 Compatibility | **Studio-owned** | Version in `version.txt`; no capability API | Detection heuristics + read-only mode |
| QLT-1 Automated tests | **Process** | `QS_SETTINGS` enables isolated e2e | Test strategy in G2 |
| QLT-2 Regression matrix | **Process** | — | Build matrix |
| QLT-3 Documentation | **Process** | — | Doc plan |
| QLT-4 Packaging | **Process** | `packaging/aur`, `flake.nix`, `install/` exist upstream | Package target decision |

## Summary

| Category | Count |
|---|---:|
| Supported by upstream as-is | 7 |
| Studio-owned (no upstream change) | 14 |
| Needs upstream change | 5 (INT-1, MOD-4, PRV-3, THM-7 + MOD-1/3 dependency) |
| Blocked on product decision | 1 cluster (`07`) |
| Process | 4 |

## Gate G1 exit criteria

| Criterion | State |
|---|---|
| Official repo and revision identified | Met (`v2.6.0`, `2f62c88c`) |
| Guide integration requirements documented | Met (`02`) |
| Every registered module enumerated | Met (`03`) |
| Actual styling capabilities mapped | Met (`04`) |
| Palette/theme/config mapped | Met (`06`) |
| Preview feasibility assessed | Met (`05`) |
| Installed-vs-upstream differences documented | Met (`01`) |
| Smallest viable upstream patch identified | Met, with the finding that it is **not small** (`07`) |
| Unsupported requirements identified | Met (5 upstream dependencies) |
| Source trees unmodified | Met |

**Verdict: G1 evidence complete. G2 cannot freeze styling/preview architecture until G1-D1…D4 are
answered.**
