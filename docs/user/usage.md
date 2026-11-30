# Usage

## The three states

| State | Meaning | Where it lives |
|---|---|---|
| Preview | Temporary edits; nothing is written | Studio memory / `paletteOverride` |
| Applied | Values written to `settings.json` and read back | `settings.json` |
| Saved theme | A `.sstudio.json` document | Any path chosen by the user |

The header always shows whether preview changes exist and what the last apply outcome was.

## Editing a module

1. Select a module in the Bar tab.
2. Edit the roles the installed version supports. Unsupported roles are absent, never disabled
   placeholders.
3. Inspect the preview. It loads the real Serpantinum face for that module.
4. **Apply to module** writes only that module's managed paths.
5. **Discard preview** removes the draft and restores the preview to applied values.

## Apply outcomes

| Outcome | Meaning |
|---|---|
| `written` | The file contains the new values but verification did not complete |
| `verified` | File read-back matches the plan |
| `conflict` | `settings.json` changed elsewhere; nothing was written |
| `failed` | The operation stopped; the previous state is intact |
| `no-change` | The plan contained no effective difference |

Studio never reports `verified` without comparing the managed paths. It does not claim that the shell
re-rendered; that requires the upstream resolver status contract.

## Snapshots and recovery

- Every apply writes a full snapshot plus a managed-path manifest to
  `~/.local/state/serpantinum-studio/snapshots/`.
- Ten snapshots are retained.
- **Revert last apply** restores the newest snapshot using a three-way rule: a path is restored only if
  it still equals the applied value. Concurrent edits are reported, never overwritten.
- If Studio starts with a pending journal, a banner offers **Restore** or **Dismiss**.
- **Reset to defaults** restores Studio-managed properties to the built-in profile and creates a
  snapshot first.

## Limitations in the current integration

- Without PR-2 (palette resolver), per-module colour controls are hidden and Studio runs in a limited
  mode; bar-level and theme actions remain available.
- Without PR-3 (preview contract), previews render the base state with live or upstream demo data.
  Scenario selection is disabled and labelled. PRV-3 is not satisfied.
- Weather, tray and menu data remain live; they are labelled.
- Per-monitor styling is not part of V1.
- Matugen is never toggled. Palette application requires an explicit checkbox.
- Unknown Serpantinum versions above the tested minor switch Studio to read-only mode.
