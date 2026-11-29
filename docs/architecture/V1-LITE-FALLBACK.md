# V1-Lite Fallback — If Upstream Declines

The central V1 capability (per-module visual customization of every bar module) depends on upstream
acceptance of PR-1 (provider) and PR-2 (palette resolver). PR-3 (preview states) affects PRV-3 only.

This document evaluates what happens if that acceptance does not arrive, and recommends a position.
It does **not** reopen the approved product definition; it states honestly what is achievable without
it.

**Status (2026-11-30): Option B approved (Q2/F1).** Option A is not shipped as a product; Option C is
not a public policy.

## 1. What is possible with no upstream change

| Capability | Without PR-1 | Without PR-2 | Without PR-3 |
|---|---|---|---|
| Page inside Guide | impossible | — | — |
| Per-module colours | — | impossible | — |
| Group colours effective | — | impossible | — |
| Style variants, visibility flags | — | available | — |
| Bar height/style/pills, radius, opacity, blur | — | available | — |
| Palette bundles + local theme library | — | available | — |
| Faithful preview of real faces | — | available (live palette) | available |
| Synthetic states | — | — | impossible |
| Snapshot/rollback, import validation | — | available | available |

A V1-lite would therefore be: a well-built theme library and safety layer around properties
Serpantinum already exposes, with previews that cannot change state and cannot show candidate colours
per module. That overlaps substantially with the existing Bar and Theme tabs.

## 2. Option A — Reduced standalone capability

**Description.** Ship what works without upstream: page registration is still needed, so this option
presumes PR-1 only; no per-module colours, no state previews.

| Dimension | Assessment |
|---|---|
| Functional coverage | ~35 % of the approved V1 feature set; none of the differentiator |
| User experience | Polished, but users can already do most of it in Guide; risk of "why does this exist?" |
| Maintenance | Low (no resolver, no face changes), but the code must still be maintained through shell updates |
| Compatibility | Good; fewer assumptions |
| Security | Good |
| Distribution | Simple |
| Long-term viability | Weak: the product's identity is deferred indefinitely; competition with the host UI |

## 3. Option B — Wait for upstream integration

**Description.** Keep Studio in architecture/development status; publish design, previews, and a
developer build; do not publish a stable V1 until PR-1 and PR-2 are merged.

| Dimension | Assessment |
|---|---|
| Functional coverage | 100 % of the approved V1 when it ships |
| User experience | Coherent with the product promise |
| Maintenance | Focused; no compatibility debt from a half-product |
| Compatibility | Tied to the shell release that contains the patches |
| Security | Best: no patch distribution, no degraded modes in the wild |
| Distribution | Delayed; requires upstream collaboration |
| Long-term viability | Strong: builds on a real extension contract that benefits other projects |

## 4. Option C — Supported installer-managed integration

**Description.** Studio's installer applies a pinned patch to the user's `GuidePopup.qml` (and any
other required file), with checksums, backups, consent, and re-application after shell updates.

| Dimension | Assessment |
|---|---|
| Functional coverage | 100 % (equivalent to merged) |
| User experience | Works until the next shell update; then silently regresses unless the user re-runs the installer |
| Maintenance | Very high: patch must track every shell release; conflicts are frequent |
| Compatibility | Brittle across four distro families and local modifications |
| Security | Modifies files owned by the user's installer/package manager; difficult to audit |
| Distribution | Hostile to packaging; conflicts with AUR/Nix ownership |
| Long-term viability | Poor: permanent fork-by-patch, exactly what the product spec forbids |

### 4.1 Could it ever be "safe enough"?

Technically, a version-pinned, checksum-verified, consent-based, reversible patch is possible. It is
still operationally unsafe for a public release because:

- the shell's installer overwrites the patch on every update;
- support cannot know which shell state a user is in;
- the patch is applied to a file the user did not ask Studio to own;
- it converts an upstream design problem into a per-user maintenance problem.

## 5. Comparison

| Criterion | A (reduced) | B (wait) | C (patched) |
|---|---|---|---|
| Meets approved product | No | Yes, delayed | Technically yes, operationally no |
| User value today | Low | None until ship | High until first update |
| Maintenance burden | Low | Low | Very high |
| Upgrade durability | N/A | High | None |
| Security posture | Good | Good | Poor |
| Packaging friendliness | Good | Good | Hostile |
| Long-term viability | Weak | Strong | Very weak |

## 6. Recommendation

**Option B**, with two bounded qualifications:

1. **Option A is not shipped as a product.** A reduced build may be published as a *development
   preview* for testers, clearly labelled, never as V1. It is useful to validate the transaction and
   theme layers before upstream lands.
2. **Option C is not a public policy.** A documented manual patch may be offered to testers with
   pinned versions and revert instructions; Studio never applies it automatically.

**Decision rule.** If upstream declines or does not respond within the owner's chosen window, the
project remains at "architecture + developer preview" rather than shipping a degraded V1. The owner
may override this recommendation; the override must be recorded in `docs/audit/DECISIONS.md` with the
accepted user-facing limitation.

## 7. What this means for sequencing

- PR-1 and PR-2 are on the critical path; PR-3 can follow (V1 could ship with live-only previews if
  necessary, with PRV-3 marked unsupported).
- Studio can build and test the transaction, theme, and capability layers against the pinned v2.6.0
  clone plus a local developer patch, without publishing.
- No public release artefact is produced until the integration exists in a released shell version.

## 8. Owner decision required

| ID | Question | Recommendation |
|---|---|---|
| F1 | Accept Option B (wait, developer preview only) | Yes |
| F2 | If upstream is silent, how long before reconsidering? | Owner sets the window |
| F3 | Is a tester-only manual patch acceptable? | Yes, documented, no automation |
| F4 | Should a degraded developer preview be published at all? | Optional; label clearly |
