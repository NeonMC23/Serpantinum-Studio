# Independent Product Direction

## Status

> **Project paused (2026-11-30).** This document describes the architecture at pause. See
> [`docs/PROJECT-STATUS.md`](../PROJECT-STATUS.md) for the handover.

Studio is now an **independent companion application**. It no longer requires a patched Guide or a
modified Serpantinum source tree to launch.

Upstream declined the proposed contracts (PR #645 and #646 closed; see
`UPSTREAM-INTEGRATION-DECISION.md`). Studio therefore reads and writes Serpantinum's documented
configuration files and performs no source-tree integration.

## Installed environment (verified 2026-11-30)

| Item | Value |
|---|---|
| Serpantinum version | `2.6.2` |
| Source root | `~/.local/share/serpantinum/src` |
| Configuration | `~/.config/serpantinum/settings.json` |
| Guide provider | **absent** (stock) |
| `bar.moduleStyles` reader | **absent** (stock) |
| Active session | untouched |

The installed tree contains a locally drifted `KbFace.qml` that calls `moduleColor`, while its
`BarFaceBase.qml` does not define it. Studio does not repair or modify this. Consequence: the keyboard
face can fail in previews on this particular machine. Stock 2.6.2 does not have this inconsistency.

## Integration boundary

| Interface | Stability | Use |
|---|---|---|
| `settings.json` schema | Stable for supported keys | Read, validate, apply through transactions |
| `version.txt` | Stable | Compatibility detection |
| `theme.colors` (22 names) | Stable | Palette read/apply |
| `bar.*` scalar keys | Stable | Global appearance |
| `theme.borderRadius`, `elementOpacity`, `blur*` | Stable | Global appearance |
| `bar.moduleStyles` | **not supported upstream** | Read only if a future version supplies it; hidden otherwise |
| IPC `quickshell ipc call main forceReload` | Undocumented but existing | Optional reload; never claimed as verified |
| Guide provider | not supported upstream | Legacy fork test only |

## Adapter model

- `StudioBackend` is the single place that knows paths and probes.
- Capability manifest declares supported roles; unsupported roles are removed before the UI is built.
- Unknown host versions are read-only.
- Unknown configuration keys are preserved; Studio writes only declared paths.
- No source patching, no provider dependency, no installer into `src/`.

## Safety

Default development mode writes to a copied settings file under
`~/.local/state/serpantinum-studio/dev/`. `--live` is explicit. Snapshots, journal, CAS and three-way
rollback remain active in both modes.

## Limitations

- Module-level colours cannot affect stock 2.6.2 because the resolver is absent.
- Preview states are unavailable on stock 2.6.2.
- Full-bar preview uses installed faces and can expose host-side inconsistencies; it is labelled as a
  preview, not live output.
- No reload confirmation; `applied`/`reloaded` are never claimed.
