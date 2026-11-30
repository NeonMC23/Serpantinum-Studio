# Studio Implementation Audit

Audit of the actual code on `main`, not of previous campaign claims.

## 1. Feature classification

| Feature | Classification | Evidence / limitation |
|---|---|---|
| Theme validation | Fully implemented, verified | `qml/core/Validator.js`; 31 Qt tests incl. fixtures |
| Capability model | Implemented, partially verified | `Capabilities.js`; probes real shell files; only 2.6.0 exercised |
| Transaction planner | Fully implemented, verified | `Transaction.js`; unit + integration |
| Atomic writes / CAS | Fully implemented, verified | `bin/studio-fileio`; shell tests |
| Snapshots / retention | Fully implemented, verified | 10-slot prune; integration |
| Journal / crash recovery | Fully implemented, verified | `crash-recovery` harness |
| Apply / revert | Implemented, verified at file level | `verified` read-back; runtime reload unverifiable |
| Theme library CRUD | Fully implemented, verified | save/duplicate/rename/delete harness |
| Import / export | Fully implemented, verified | strict validation; manual path entry, no file picker |
| Per-module colour editor | Partial | roles rendered only when resolver probe succeeds; vanilla 2.6.0 hides them |
| Preview | Implemented but insufficiently verified | real faces load in Quickshell; no visual review; base state only |
| Synthetic states | Blocked | needs PR-3 |
| Preview hover/active | Missing | no presentation contract |
| Matugen handling | Implemented | warns; never toggles |
| Diagnostics | Implemented, verified | `studio-doctor`, provider repair |
| Install / uninstall | Fully implemented, verified | isolated HOME test |
| Tarball | Fully implemented, verified | build, checksum, install, uninstall |
| AUR package | Partial | metadata validates; no `makepkg` build |
| Localization | Partial | English strings only; not extracted to language files |
| Keyboard navigation / a11y | Missing / unverified | no focus order tests, no accessible names |
| Visual consistency | Prototype | form-like layout; no design system integration |
| Health checks | Implemented, verified | CI workflow now runs Qt and language checks |

## 2. UI assessment (frank)

The page the user saw is the real page, not a separate mock. Its weaknesses are structural:

- **No hierarchy.** Header, three tab buttons, a module list, a form, and a preview share one flat
  surface. There is no landing screen, no theme cards, no progressive disclosure.
- **Form-first, not product-first.** Colour rows are stacked `Label + swatch + TextField`; there is no
  colour picker, no palette suggestions, no reset-per-role, no inheritance indicator.
- **Theme tab is a utility panel.** Import/export fields are bare path inputs; the library is a list of
  filenames with four buttons per row. It is functional, not inviting.
- **Preview is small and contextless.** One face at natural size, labelled live/demo, with no bar
  context, no scenario control, no hover simulation, no variant switch.
- **No onboarding.** Nothing explains PR-2/PR-3 dependencies in product language; limitations surface as
  missing controls.
- **No confirmations** for reset; only delete has a dialog.
- **No responsive design** below the tested window width; the 210 px list + 360 px preview will crowd.
- **No empty-state design** beyond a sentence; no loading skeletons; no inline success toasts.

What is good enough to keep: three-state clarity (preview/applied/saved), capability gating, honest
labels, transactional safety, and the real-face preview approach.

## 3. Architecture assessment

- `StudioBackend.qml` is 821 lines and mixes file watching, probes, transactions, library I/O, import,
  export, and diagnostics. It must be split before the next UI work.
- QML cannot import shell singletons from outside the tree; direct `settings.json` access is a correct
  workaround but duplicates palette knowledge.
- Faces are loaded by absolute URL; this is valid and keeps rendering authentic.
- The theme document is sound and should remain the unit of portability.
- No component tests exist for QML views; only JS and integration harnesses.

## 4. Recommended remediation order

1. Split `StudioBackend` into capabilities, config, library, and preview services.
2. Build the real UI shell (landing, master-detail) before adding more controls.
3. Implement PR-2 so colour roles are real on an integrated shell.
4. Implement PR-3 and scenario preview.
5. Add component tests and screenshot baselines.
6. Only then polish accessibility and responsive layout.

## 5. Evidence index

- `qml/StudioBackend.qml`, `qml/views/*`, `qml/preview/PreviewHost.qml`
- `qml/core/*.js`, `bin/studio-fileio`, `share/capabilities.json`
- `tests/qml`, `tests/integration`, `tests/shell`, `tests/packaging`
- `docs/architecture/` for the accepted contracts
