# Installation

## Requirements

- Serpantinum 2.6.x, tested against `v2.6.0`.
- Quickshell as shipped by Serpantinum.
- `jq` (installation only), `coreutils`, `util-linux` (`flock`).
- The Guide provider integration (upstream PR-1). Without it, the Studio page cannot appear in
  Settings; the files still install and `studio-doctor` explains the gap.

## Per-user installation

```sh
./install.sh --user
```

This performs four steps:

1. Copies `qml/`, `bin/`, `share/`, `LICENSE` and `VERSION` to
   `~/.local/share/serpantinum-studio/`.
2. Merges a single `studio` entry into `~/.config/serpantinum/guide-tabs.json` using `jq`.
3. Leaves every other provider entry untouched.
4. Runs `studio-doctor`.

It never writes to `~/.local/share/serpantinum/src` and never touches `settings.json`.

If Serpantinum is installed elsewhere:

```sh
SERPANTINUM_DIR=/path/to/serpantinum/src ./install.sh --user
```

## AUR package

`packaging/aur/PKGBUILD` installs read-only files under `/usr/share/serpantinum-studio` and provides
`serpantinum-studio-install`, which performs the per-user registration step. The package cannot write
to a user's home; registration is intentionally separate.

## Verification

```sh
~/.local/share/serpantinum-studio/bin/studio-doctor
```

Expected on a fully integrated installation: `provider: ok`, `resolver: present`, `preview: present`.
On vanilla 2.6.0: `resolver: absent`, `preview: absent`, and the page runs read-only for colour
editing.

## Uninstallation

```sh
./uninstall.sh          # keeps snapshots
./uninstall.sh --purge  # removes snapshots and preferences
```

The Studio provider entry is removed only if it belongs to Studio. `settings.json` is never modified.

## Recovery

If the page disappears after a Serpantinum update, run `studio-doctor`. When the provider was replaced
or removed:

```sh
studio-doctor --repair
```

Repair rewrites only the Studio entry. If the resolver is missing, Studio remains read-only; that is
an upstream integration issue, not an installation defect.
