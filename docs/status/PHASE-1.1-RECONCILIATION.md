# Phase 1.1 — Product Direction Reconciliation

Date: 2026-11-30 · Status: final specification input · No product code changed

## 1. Integration decision

**Target experience:** Settings → Bar → **Appearance** (Serpantinum Studio).

The current top-level `Studio` entry is rejected as the final placement. It is a page inside Settings,
but it does not match the owner's hierarchy and it competes with the existing Bar group for attention.

### Recommendation: extend the provider contract with a `parent` key

PR-1 already adds a validated provider file. Add one optional field:

```json
{
  "version": 1,
  "tabs": [
    {
      "id": "StudioAppearance",
      "key": "studio_appearance",
      "name": "Appearance",
      "icon": "󰏘",
      "parent": "bar",
      "file": "file:///home/user/.local/share/serpantinum-studio/qml/StudioFallback.qml"
    }
  ]
}
```

Guide resolves `parent` against the existing tab keys and appends the entry to that tab's `subtabs`.
Resulting path: **Settings → Bar → Appearance**, next to "General" and "Modules".

### Why this beats the alternatives

| Option | Click path | Source change | UX | Risk |
|---|---|---|---|---|
| A. Top-level `Studio` (current) | Settings → Studio | Provider append only | Detached from bar context | Low |
| **B. Bar → Appearance (provider `parent`)** | Settings → Bar → Appearance | +15 lines provider validation/insertion | Matches the mental model | Low–medium |
| C. Static subtab in `tabsModel` | Settings → Bar → Appearance | Hardcodes Studio path in upstream | Same as B | Higher rejection risk |
| D. Button inside Bar tab opening a page | Settings → Bar → "Customize…" → page | New route mechanism | Extra click, unusual | Medium |
| E. Standalone window | Outside Settings | None | Not native | Rejected by product |

B preserves the generic provider (no vendor code in upstream), survives updates once merged, and gives
the required hierarchy. C is the fallback if `parent` is rejected. A remains the degraded fallback if
both fail.

### Implementation notes

- `parent` is validated against built-in tab keys only; unknown parents are skipped, not created.
- Duplicate keys are checked globally, including subtabs.
- Search indexing must include subtab entries; measure it.
- If the parent has no `subtabs`, the entry is skipped (Guide's Bar group already has two).
- The page keeps its own internal navigation; the Guide sidebar shows one "Appearance" item.

## 2. Variant reconciliation

The historical "53 variants" figure was wrong. It conflated registry keys, variant blocks and face
files.

| Source | Modules | Variant blocks |
|---|---:|---:|
| `v2.6.0` registry (audited baseline) | 15 | **42** |
| Current upstream `141d791` | 15 | **43** |
| Difference | — | `tray` gained `halloween` |

"User-accessible variants" are the variant blocks exposed by `BarModuleRegistry` and selected through
each module's `styleKey`. Modules with zero variant blocks (`focus`, `vis`, `info`) have one implicit
rendering and no style picker.

The canonical per-module inventory is `docs/product/MODULE-INVENTORY.md`. `share/capabilities.json` was
updated to include the current `tray` variants.

## 3. Ambiguities resolved

| Ambiguity | Resolution |
|---|---|
| Where does Studio live? | Settings → Bar → Appearance, via provider `parent` |
| Is Guide acceptable? | Yes: Guide is Serpantinum's Settings surface; no separate Settings application exists |
| How many variants? | 42 at v2.6.0, 43 at current HEAD; 15 modules in both |
| Are all variants styleable? | No; roles are capability-gated per face and per variant |
| Global vs module editor | Two distinct editors with separate specs; global never writes module paths |
| Preview vs application | Preview uses overrides only; apply is the only write path |
| Outcome honesty | `written`/`verified` only; `applied`/`reloaded` require a shell status contract |

## 4. External blockers

1. PR #642 needs the `parent` amendment and upstream review.
2. PR-2 (resolver) must land before per-module colours are real.
3. PR-3 (preview states) must land before synthetic scenarios.
4. Desktop visual sign-off remains postponed by the owner.
5. AUR package still needs a clean-environment build.
