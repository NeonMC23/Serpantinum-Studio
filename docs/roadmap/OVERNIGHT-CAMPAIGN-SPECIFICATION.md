# Next Overnight Campaign Specification

> **Project paused (2026-11-30).** This roadmap/specification is retained for a future resumption;
> it is not an active campaign. See [`docs/PROJECT-STATUS.md`](../PROJECT-STATUS.md).

Mission: produce a **usable, visually polished bar customization product**, not more infrastructure.
The campaign may run one extended session and must stop only when the objectives below are met or an
external contract is genuinely missing.

## Global rules

- English only; identity `NeonMC23`; hooks active.
- Never modify the installed shell or the official upstream repository.
- Every objective ends with tests, screenshots, a commit and a push.
- A checkbox requires evidence; a building project is not completion.

## O1 — Product shell and navigation

**Outcome.** Settings → Bar → **Appearance** opens a page a user immediately understands. The top-level
Studio entry is not acceptable as the final placement.

**Requirements.**

- Split the backend into services; no file grows beyond ~350 lines.
- Overview, Appearance (Global/Modules/Groups), Themes, Advanced, with the layouts in the visual
  specification.
- Master-detail module editor; theme cards; import drop zone; confirmation dialogs.
- Keyboard navigation and focus rings.
- Empty, loading and error states for every screen.

**Acceptance.**

- Every screen reachable in ≤ 2 clicks; back stack works.
- No button without an action; no disabled control without a reason.
- Component tests cover navigation, dialogs and state transitions.
- Screenshots at 1.0, 1.25 and 1.5 scale captured and reviewed; no clipped text.
- The page is reachable in exactly two clicks from Settings.

**Commits.** `refactor: split studio backend into services` · `feat: rebuild studio navigation and
overview` · `test: cover navigation and dialog states`.

## O2 — Global appearance

**Outcome.** Height, style, pills, radius, opacity and blur are editable with live mini-bar preview.

**Acceptance.** Range validation; reset per field; apply creates a snapshot; unrelated keys untouched;
preview reflects values before apply.

## O3 — Per-module colours

**Outcome.** Every module with colour support can be styled independently and seen in the preview.

**Dependencies.** PR-2 in the test shell.

**Requirements.**

- Role editor generated from capabilities; per-variant support.
- Colour picker with hex validation, recent colours, palette slots.
- Inheritance indicator and clear-to-default.
- Group background styling limited to background.
- `sysmon` handled as one module with indicators.
- Apply module writes only its subtree.

**Acceptance.**

- 15/15 modules selectable; supported roles change the bar.
- Structural screenshot diff of the bar with no styles is zero.
- Unsupported roles absent; Advanced explains why.
- Integration test: apply `kb.background`, verify file, revert.

## O4 — Preview states

**Outcome.** The preview shows meaningful states, not one fixed demo.

**Dependencies.** PR-3.

**Acceptance.** Every declared scenario renders; hover/active presentation works where supported;
isolation test proves zero writes and zero service setters; live-only modules labelled.

## O5 — Theme product

**Outcome.** A complete local theme lifecycle with no path typing required.

**Acceptance.** Create, rename, duplicate, delete, import, export, preview, apply, revert, reset; invalid
files rejected with path-level errors; round-trip identical; legacy import labelled; confirmation on
delete.

## O6 — Visual inspection and correction

**Outcome.** The interface looks deliberate, not assembled.

**Requirements.** Capture every scenario in the visual specification; compare against the layouts;
correct spacing, hierarchy, contrast and focus defects; record the before/after evidence.

**Acceptance.** The visual checklist in `docs/product/VISUAL-DESIGN-SPECIFICATION.md` §12 is signed;
no critical accessibility defect remains; the owner's postponed desktop review is the only outstanding
visual gate.

## O7 — Reliability, packaging and evidence

**Outcome.** The release claim matches reality.

**Acceptance.**

- Fault injection at every transaction stage; symlink, permission and concurrent-edit tests.
- Reload verification if PR-4 exists; otherwise explicit limitation in the UI.
- Tarball and AUR installed in a clean environment; upgrade and uninstall verified.
- Visual and accessibility checklist signed; screenshots stored.
- Release classification chosen against the gates; no Stable claim without merged PR-1/PR-2.

## Commit milestones

1. `refactor: split backend services`
2. `feat: implement overview and navigation`
3. `feat: implement global appearance editor`
4. `feat: implement module editor with capability gating`
5. `feat: implement theme library screens`
6. `test: add component and screenshot coverage`
7. `fix: …` for each defect found
8. `docs: update status and release notes`

## Completion conditions

- All O1, O2, O5, O6 criteria met with evidence.
- O3/O4 met if their upstream contracts are present; otherwise blocked with a precise report.
- Working tree clean; `main` pushed; CI green.
- `docs/status/PROJECT-STATUS.md` updated with the truthful classification.

## Anti-goals

- Adding new abstraction layers with no user-visible effect.
- Rewriting the transaction engine without a failing test.
- Claiming screenshot review that did not happen.
- Shipping controls that only write unused keys.