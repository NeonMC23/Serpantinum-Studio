# Upstream Integration Decision

Date: 2026-11-30 · Evidence: GitHub PR comments.

## Decision

The Serpantinum maintainer closed PR #645 (module style resolver) and PR #646 (preview states) with the
same message:

> "Thanks for the work on this. I'm closing it because I don't plan to support an external Studio
> integration in the shell, so I'd rather not take on this contract."

PR #642 (Guide provider) remains open, but the stated position applies to the integration model as a
whole.

## Implications

1. **Upstream will not carry the module-style or preview-state contracts.**
2. **Native Settings placement is not approved**, even though the provider mechanism works in a
   patched checkout.
3. Studio cannot become a supported addition to stock Serpantinum without either:
   - a change of upstream policy;
   - a different product model explicitly approved by the owner;
   - a distribution that carries the integration itself, which the project previously rejected as a
     public policy because updates erase it.
4. The runtime styling and preview-state work remains valid as a fork/experimental implementation, but
   it is not a supported product path.

## Current PR state (verified)

| PR | State | Head |
|---|---|---|
| #642 Guide provider | OPEN | `d61d651` |
| #645 Module styles | CLOSED (not merged) | `3758470` |
| #646 Preview states | CLOSED (not merged) | `71342a5` |

No Studio action closed or merged these PRs.

## Product consequence

The project's central differentiator is blocked by an external policy decision, not by engineering.
A release cannot be labelled Stable or upstream-ready. The honest classification is **Developer
Preview / fork-only experiment** until the owner chooses a new direction.

## Options requiring owner approval

| Option | Trade-off |
|---|---|
| Approach upstream with a narrower proposal | Slow; policy explicitly negative |
| Remain a fork-only extension | Requires maintaining a shell fork; contradicts earlier policy |
| Independent companion app | Rejected by the product decision for native integration |
| Pause the product | Preserves integrity but no user-facing product |

No option is implemented here. This requires an explicit product decision.
