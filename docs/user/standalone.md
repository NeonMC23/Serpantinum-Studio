# Running Studio (standalone)

## Quick start

```sh
./run-dev.sh
```

A standalone window opens. By default Studio works on a **copy** of
`~/.config/serpantinum/settings.json` stored under
`~/.local/state/serpantinum-studio/dev/settings.json`. The installed shell and its configuration are
not modified.

## Options

```sh
./run-dev.sh --reset            # clear development state, re-copy installed settings
./run-dev.sh --live             # target the real settings.json (explicit)
./run-dev.sh --shot shot.png    # save a screenshot and exit
./run-dev.sh --auto-close 10    # close after 10 seconds
```

`--live` uses the transaction engine: snapshot, journal, compare-and-swap, verification, rollback.
Only apply if you intend to change the real shell.

## Requirements

- Quickshell (`QUICKSHELL=/path/to/quickshell` if not on `PATH`).
- Serpantinum source at `~/.local/share/serpantinum/src`, or `SERPANTINUM_DIR`.
- `jq` for install scripts; not required to launch.

Errors are printed and the launcher exits non-zero; no package is installed and no system setting is
changed.

## Isolation

| Variable | Development value |
|---|---|
| `QS_SETTINGS` | `…/dev/settings.json` (copy) |
| `XDG_CONFIG_HOME` | `…/dev/config` |
| `XDG_DATA_HOME` | `…/dev/data` |
| `XDG_STATE_HOME` | `…/dev/state` |
| `SERPANTINUM_DIR` | installed source, read-only |

The banner in the window states the active target.

## Stop

Close the window or press `Ctrl+C` in the terminal.

## Tests

```sh
QT_QPA_PLATFORM=offscreen QML_XHR_ALLOW_FILE_READ=1 \
  /usr/lib/qt6/bin/qmltestrunner -input tests/qml -platform offscreen
bash tests/shell/run.sh
SERPANTINUM_DIR=~/.local/share/serpantinum/src bash tests/integration/run.sh
```
