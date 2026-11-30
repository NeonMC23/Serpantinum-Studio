# ADR-001 — Guide Integration and Provider Contract

| Field | Value |
|---|---|
| Status | Accepted |
| Approved | 2026-11-30 — Q1 — three-PR upstream integration strategy |
| Date | 2026-11-30 |
| Deciders | Project owner |
| Supersedes | — |
| Related | `../INTEGRATION-MODEL.md`, G1 `02-guide-integration.md`, `07-integration-proposal.md` |

## Context

Serpantinum Guide is the only sanctioned Settings surface. Its pages are declared in a static array
(`GuidePopup.qml:623`) and instantiated through `TabSlotLoader` with `Qt.resolvedUrl(file)`. There is
no extension API, no manifest discovery, and no lifecycle hook (G1, verified).

The approved product requires Studio to appear as one page inside Guide, to remain an independent
repository, and to avoid fragile runtime injection. The installed shell has already demonstrated how
quickly an unmanaged local patch is lost or forgotten (G1 F3).

## Problem

How can an independently released QML package register exactly one page in Guide, survive Serpantinum
upgrades, fail safely, and require the smallest defensible upstream change?

## Requirements

1. Page appears in the Guide sidebar as **Studio**, title **Appearance Studio**.
2. No fork of Serpantinum; no runtime modification of the installed tree.
3. No QML code supplied by a remote party and executed implicitly.
4. Missing or malformed integration must not break Guide.
5. Integration must be detectable and diagnosable by Studio.
6. The upstream change must be generic (not a Studio-specific vendor hook) and inert when unused.

## Alternatives

| # | Option | Assessment |
|---|---|---|
| A | One static tab entry pointing at Studio's file | 1 line upstream; destroyed by each reinstall; couples Studio to upstream file contents |
| B | Validated provider file read by Guide | ~40 lines upstream; generic; Studio stays outside the shell tree; durable once merged |
| C | Standalone Quickshell window | Rejected by product decision (integration) |
| D | Runtime patching / injection | Rejected: fragile, unsupportable, spec §10 |
| E | Distro patch of Serpantinum | Shifts the problem to packaging; splits the ecosystem; not a V1 policy |

## Decision

Adopt **Option B**: Guide reads one optional, strictly validated provider file and appends its entries
to `tabsModel`. Studio writes that provider at install time and removes it at uninstall.

The provider points at `StudioFallback.qml`, a component that is guaranteed to load and which
defensively loads the real `StudioTab.qml`. A Studio defect therefore degrades to a diagnostic card
inside the page slot instead of an empty or broken shell surface.

### Approval status

**Accepted 2026-11-30 (Q1).** Q6 — whether Guide's search index includes provider tabs — remains
open and must be measured during implementation; the page must be usable without search.

## Rationale

- The change is small enough to be reviewed by an upstream maintainer in one sitting, and it is useful
  to any companion project, not only Studio.
- It removes Studio QML from `~/.local/share/serpantinum/src`, which is the directory every reinstall
  overwrites.
- Validation lives upstream and is intentionally conservative (no URLs, no scripts, bounded sizes).
- The fallback-first page pattern gives Studio control over its own failure modes.

## Consequences

### Positive

- One integration point; one file to diagnose.
- Studio upgrades independently of Serpantinum releases.
- Guide cannot crash because of a Studio QML error beyond the slot.

### Negative / costs

- Until merged, Studio must document a manual step or carry an explicit, consent-based patch.
- Guide needs a small amount of code that is unrelated to its own features.
- Provider file is user-writable: a user can point it at arbitrary local QML. This is equivalent to
  existing local-config trust and is documented rather than prevented.

## Security and reliability implications

- Only `file://` absolute URLs, existence-checked, length-capped, and schema-validated.
- Maximum 16 entries; duplicate keys rejected; built-ins always win.
- No network access; no code embedded in the provider document.
- Failure is contained to the page slot; the rest of Guide is unaffected.

## Rejected alternatives

A — survives neither upgrades nor maintenance; C — contradicts the product; D — violates the
specification and is undebuggable; E — distributes the integration problem to packagers without
solving ownership.

## Open questions

- Does the Guide search index include provider pages? (Q6, measurement during implementation.)
- Should the provider support `separatorBefore`? Not needed for V1; omit to keep validation minimal.
- Should upstream expose a version integer for the provider format? Yes — `version: 1` is mandatory.

## Evidence

- G1 `02-guide-integration.md`: static `tabsModel`, loader contract, deep-link path.
- G1 `01-upstream-reference.md`: reinstall overwrites `src/`.
- G1 `DECISIONS.md`: D-001 (three-PR package), D-002 (prototype).

## Implementation implications

- Studio ships `StudioFallback.qml`, `StudioTab.qml`, and an installer step that writes
  `guide-tabs.json` atomically with a checksum.
- `studio-doctor` verifies: provider present, version valid, file exists, tab key resolvable, shell
  version within range.
- Upstream PR text must include the validation table and the "inert when absent" guarantee.

## Amendment 2026-11-30 — placement under Bar

The accepted provider contract is retained. The product owner requires the path
**Settings → Bar → Appearance**, so the provider schema gains one optional `parent` field resolved
against existing built-in tab keys. Unknown parents are skipped; no tab is created implicitly; duplicate
keys are still checked globally.

This changes placement only. The page component, validation limits, fallback behaviour and security
properties are unchanged. If upstream rejects `parent`, fall back to a top-level provider entry, then
to a static subtab entry.
