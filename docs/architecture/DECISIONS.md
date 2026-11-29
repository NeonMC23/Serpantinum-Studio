# G2 Decision Register — Approved

Date: 2026-11-30 · Status: **approved architectural directions** · Owner: project owner

This register records the decisions that close G2. It is authoritative for the status of the ADRs.
Approval of a direction does **not** authorize forking upstream, creating branches in the upstream
repository, or opening pull requests; those actions require separate explicit authorization.

## 1. Approved decisions

| ID | Decision | Status | Recorded in |
|---|---|---|---|
| Q1 | Approve the three-PR upstream integration strategy: (1) Guide page provider, (2) palette resolver and styling contract, (3) preview state contract | **Approved** | ADR-001, ADR-002, ADR-003 |
| Q2 / F1 | Select **Option B** for the V1-lite fallback: wait for upstream integration, with a clearly labelled developer preview where appropriate | **Approved** | `V1-LITE-FALLBACK.md` §6 |
| Q3 | No automatic installer-managed upstream patches in public distributions | **Approved** | ADR-008 §3.7, `V1-LITE-FALLBACK.md` §4 |
| Q4 | V1 distribution through AUR and tarball, with user registration as a separate installation step | **Approved** | ADR-008 §3, `PACKAGING-AND-LIFECYCLE.md` §6 |
| Q5 | `bar.moduleStyles` is the target native configuration key, subject to upstream acceptance and runtime capability detection | **Approved with conditions** | ADR-002 §Decision |
| Q6 | Guide search indexing will be evaluated and measured during implementation | **Approved as an approach** (result pending measurement) | ADR-001 §Open questions |
| PRS-A1 | PRV-3 is explicitly conditional on PR-3; preview environments without the resolver are limited to the supported frame and must not imply exact palette fidelity | **Approved** | ADR-003, `PREVIEW-AND-STATE-CONTRACT.md`, `REQUIREMENTS-TRACEABILITY.md` §3 |

## 2. ADR status mapping

| ADR | Status | Approval basis |
|---|---|---|
| 001 Guide integration | Accepted | Q1 |
| 002 Palette resolver | Accepted | Q1, Q5 |
| 003 Preview isolation | Accepted | Q1, PRS-A1 |
| 004 Theme format | Accepted | G2 architecture package |
| 005 Transaction model | Accepted | G2 architecture package |
| 006 Capability detection | Accepted | G2 architecture package |
| 007 Rust vs QML | Accepted | G2 architecture package |
| 008 Packaging and upgrades | Accepted | Q3, Q4 |

"G2 architecture package" means the ADR was part of the architecture submitted for finalization and
is accepted with its open questions intact. No open question is thereby approved.

## 3. Conditions attached to approvals

| Condition | Applies to | Consequence |
|---|---|---|
| Upstream must accept PR-1 and PR-2 before a public V1 | Q1, Q5 | Public release blocked until merged |
| PR-3 is required for PRV-3 | Q1, PRS-A1 | Without PR-3, previews are base-state only and labelled accordingly |
| `bar.moduleStyles` is provisional | Q5 | If upstream chooses another name, Studio maps to it; the theme schema does not expose raw keys |
| Q6 result unknown | Q6 | Search may not index the Studio page; the page must be usable without search |
| No patch automation | Q3 | Testers may apply a documented manual patch; Studio never does it automatically |

## 4. Not authorized by these approvals

- Creating a fork of `ilyamiro/serpantinum`.
- Creating branches, commits, or pull requests in the upstream repository.
- Modifying the installed Serpantinum tree.
- Starting implementation, prototypes, or installer code.
- Publishing a public V1 before PR-1 and PR-2 are available in a released shell version.

## 5. Remaining decisions

| ID | Question | Needed before |
|---|---|---|
| R1 | Explicit authorization to begin G3 implementation | Any code |
| R2 | Upstream submission authorization (fork, branch, PR text, timing) | PR work |
| R3 | Release cadence and versioning policy for Studio | Packaging milestone |
| R4 | Whether to publish a labelled developer preview before upstream merge | Optional |
