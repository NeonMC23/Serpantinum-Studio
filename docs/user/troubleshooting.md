# Troubleshooting

Start with:

```sh
~/.local/share/serpantinum-studio/bin/studio-doctor
```

## Studio is missing from Settings

The Guide provider entry is missing or the shell does not read provider files.

1. `studio-doctor` reports `provider: entry-missing` or `missing`.
2. Run `studio-doctor --repair`.
3. If the entry is present but no page appears, the installed Serpantinum lacks the provider feature
   (PR-1). Studio cannot add a page to a shell that does not read the provider file.

Do not edit `GuidePopup.qml` by hand as a workaround. The next update will erase the change.

## The page is read-only

`studio-doctor` reports the reason. Common causes:

| Report | Meaning | Action |
|---|---|---|
| `resolver: absent` | Per-module colours are not available (PR-2) | Install an integrated Serpantinum build or wait for upstream |
| `preview: absent` | Synthetic states are unavailable (PR-3) | Base-state preview only |
| shell version above tested minor | Studio cannot guarantee safe writes | Update Studio; read-only is intentional |
| `config: invalid-json` | `settings.json` is not valid JSON | Repair the file before using Studio |

## Apply reports `conflict`

Another process changed `settings.json` between planning and writing. Nothing was written. Review the
current configuration and apply again. Studio never overwrites a concurrent edit.

## Apply reports `written` but not `verified`

The file was written but read-back did not complete or did not match. Open Advanced, inspect the path,
and use **Revert last apply** if needed. This is never reported as success.

## An interrupted transaction banner appears

Studio found a journal from a previous run.

- **Restore** applies the snapshot recorded in the journal, with the same three-way conflict rules.
- **Dismiss** removes the journal without changing configuration.

Inspect Advanced before dismissing if you are unsure.

## Snapshots are missing

Snapshots live in `~/.local/state/serpantinum-studio/snapshots/`. Ten are retained. Removing that
directory removes recovery history; Studio cannot reconstruct it.

## Theme import is rejected

The message names the JSON path and reason. Common causes: unknown key, colour not in `#RRGGBB` form,
palette name that Serpantinum does not apply, or a document larger than 256 KiB. Do not bypass
validation by editing `settings.json` by hand.

## Matugen palette overrides my colours

Studio never disables Matugen. Module styles still apply on top of the generated palette. If you apply
a theme palette while Matugen is active, the warning explains that the generated palette will win for
palette-derived values.
