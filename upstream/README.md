# Upstream Contributions

Target: `ilyamiro/serpantinum` @ `v2.6.0` (`2f62c88c`).

## Status

| Contribution | State | Evidence |
|---|---|---|
| PR-1 Guide provider | Patch prepared, linted; **not submitted** | `pr-1-guide-provider.patch`; `qmllint` exits 0 |
| PR-2 Palette resolver | Not implemented in this campaign | See `docs/architecture/adr/ADR-002-palette-resolver.md` |
| PR-3 Preview state contract | Not implemented in this campaign | See `docs/architecture/adr/ADR-003-preview-isolation.md` |

## Submission blocker

Creating the fork `NeonMC23/serpantinum` requires an authenticated GitHub API session. The campaign
environment has an SSH key for Git operations but no API token and no `gh` session:

- `GET https://api.github.com/repos/NeonMC23/serpantinum` returns `404`.
- `git push` cannot create a repository or a fork.
- No credential may be requested or embedded.

Minimum action to unblock: create the fork on GitHub, then:

```sh
git clone https://github.com/NeonMC23/serpantinum.git
cd serpantinum
git checkout -b studio/pr-1-guide-provider v2.6.0
git apply /path/to/pr-1-guide-provider.patch
git push -u origin studio/pr-1-guide-provider
```

Then open a pull request against `ilyamiro/serpantinum`. The PR must not be merged by Studio.

## PR-1 description (ready to use)

**Title:** guide: add an optional, validated page provider

**Summary**

Adds a data-only provider file (`~/.config/serpantinum/guide-tabs.json`) that appends external pages
to `tabsModel`. Entries are validated: schema version, at most 16 entries, bounded file size, id/key
pattern, name length, absolute `file:///` URL only, duplicate keys rejected. Built-in tabs always
win. A missing, malformed or oversized file is ignored; Guide behaviour is unchanged.

**Motivation**

Companion projects currently cannot add a Settings page without patching `GuidePopup.qml`, which is
overwritten by every update. A provider file gives a stable, auditable extension point that benefits
any companion project, not one vendor.

**Risk**

Low. The code path is inert when the file is absent. It loads local QML only, at the same trust level
as the user's own configuration. No network access, no script content, no shell execution.

**Testing**

- `qmllint` on the modified file: no errors.
- Manual: remove the provider file, open Guide, confirm the sidebar is unchanged; add a valid entry,
  confirm one page appears; add an entry with `http://`, confirm it is skipped.

## PR-2 / PR-3

They are not submitted. PR-2 requires a mechanical migration of ~47 colour call sites across ~30 face
files and must be reviewed with golden-image fixtures; PR-3 depends on the resolver work. Shipping
partial patches would create inconsistent per-module behaviour, which the architecture explicitly
forbids. The designs and contracts are complete in `docs/architecture/`.
