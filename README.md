# Serpantinum Studio

An independent, AGPL-3.0 appearance customization application for the Serpantinum bar. It can run
standalone against Serpantinum configuration; a patched-Guide integration remains experimental.

> **Status: TEMPORARILY PAUSED.** Development is on hold at the owner's request. The owner is managing
> colours manually for now. There is no active campaign, no release commitment, and no authorization to
> continue implementation. The product is **not complete or release-ready**.
>
> Resumption handover: [`docs/PROJECT-STATUS.md`](docs/PROJECT-STATUS.md).

## What it does

- Registry-complete module coverage (15 modules, capability-gated).
- Per-module visual roles where the host supports them; unsupported roles are hidden.
- Preview-first workflow using Serpantinum's real module faces.
- Versioned `.sstudio.json` themes with strict validation.
- Snapshot / apply / verify / rollback with a ten-snapshot ring and crash recovery.
- `studio-doctor` diagnostics.

## Requirements

- Serpantinum 2.6.x (installed machine: `2.6.2`; audit baseline: `v2.6.0`).
- Quickshell as shipped by Serpantinum.
- POSIX shell, `coreutils`, `util-linux` (`flock`).
- No daemon, no Rust, no Python at runtime.

## Standalone development

> Development is paused. `run-dev.sh` remains functional but is not under active maintenance.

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
