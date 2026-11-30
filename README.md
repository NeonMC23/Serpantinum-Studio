# Serpantinum Studio

An independent, AGPL-3.0 appearance customization extension for the Serpantinum bar, integrated as a
page inside Serpantinum Guide.

> **Status: Developer Preview.** Studio is functional against a development integration, but a public
> stable release requires the upstream integration contributions (Guide provider, palette resolver,
> preview state contract) to be merged into Serpantinum. See `docs/development/OVERNIGHT-CAMPAIGN.md`
> for the exact state.

## What it does

- Registry-complete module coverage (15 modules, capability-gated).
- Per-module visual roles: background, foreground, accent, border, hover, active, radius where the
  renderer supports them.
- Preview-first workflow using Serpantinum's real module faces.
- Versioned `.sstudio.json` themes with strict validation.
- Snapshot / apply / verify / rollback with a ten-snapshot ring and crash recovery.
- `studio-doctor` diagnostics.

## Requirements

- Serpantinum 2.6.x (tested against `v2.6.0`, commit `2f62c88c`).
- Quickshell as shipped by Serpantinum.
- POSIX shell, `coreutils`, `util-linux` (`flock`).
- No daemon, no Rust, no Python at runtime.

## Standalone development

```sh
./run-dev.sh
```

Opens Studio as an independent window against a safe copy of the installed settings. See
`docs/user/standalone.md`. `--live` targets the real configuration explicitly.

## Installation (development)

```sh
./install.sh --user
```

This installs into `~/.local/share/serpantinum-studio`, registers the Guide page through the provider
file, and runs `studio-doctor`. It never writes to `~/.local/share/serpantinum/src`.

A stable installation requires the upstream Guide provider (PR-1). Without it, the page cannot appear
in Settings; see `docs/user/installation.md`.

## Documentation

| Document | Content |
|---|---|
| `docs/status/PROJECT-STATUS.md` | Authoritative current state and release classification |
| `docs/status/PHASE-1.1-RECONCILIATION.md` | Final integration and variant reconciliation |
| `docs/status/INDEPENDENT-PRODUCT.md` | Standalone architecture and compatibility matrix |
| `docs/status/UPSTREAM-INTEGRATION-DECISION.md` | Upstream declined the integration contracts |
| `docs/user/standalone.md` | Launch, isolate, test and stop the standalone app |
| `docs/product/MODULE-INVENTORY.md` | Canonical module, variant and capability inventory |
| `docs/product/PRODUCT-REQUIREMENTS.md` | V1 feature specification and acceptance criteria |
| `docs/product/USER-EXPERIENCE-SPECIFICATION.md` | Screens and flows |
| `docs/product/VISUAL-DESIGN-SPECIFICATION.md` | Design tokens and components |
| `docs/architecture/INTEGRATION-ARCHITECTURE.md` | Settings integration decision |
| `docs/architecture/UPSTREAM-CONTRIBUTION-PLAN.md` | PR sequence for the shell |
| `docs/roadmap/IMPLEMENTATION-ROADMAP.md` | Product phases and gates |
| `docs/roadmap/OVERNIGHT-CAMPAIGN-SPECIFICATION.md` | Next campaign brief |
| `docs/testing/QUALITY-AND-ACCEPTANCE-PLAN.md` | Tests, screenshot matrix, gates |
| `docs/audit/` | Upstream, implementation and repository audits |
| `docs/architecture/` | Accepted architecture and ADRs |
| `docs/user/` | User and installation guides |
| `AGENTS.md` | Mandatory project instructions (English only) |

## License

AGPL-3.0. See `LICENSE`.
