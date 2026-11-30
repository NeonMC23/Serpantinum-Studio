# AGENTS.md — Project Instructions

Serpantinum Studio is an **English-only** project. This file is a permanent instruction for every
contributor and every automated agent (including OpenCode) working in this repository.

## 1. Language rule

All project-owned content MUST be written in English, regardless of the language of the conversation,
the user's instructions, or the language of any reference material.

This applies without exception to:

- source code, identifiers, comments, and docstrings;
- Markdown documentation, architecture documents, ADRs, and specifications;
- JSON schemas, configuration examples, and fixtures;
- UI strings, labels, tooltips, and application messages;
- tests and test descriptions;
- commit messages, branch names, tags, and release notes;
- pull request titles and descriptions, and issue text;
- reports and summaries produced by OpenCode;
- internal notes and generated artefacts.

Conversation language does not override this rule. A request written in French does not authorise
French artefacts. French is permitted only in direct user-to-ChatGPT conversations outside this
repository and outside project artefacts.

## 1.1 Commit identity

Every commit in this repository must be authored and committed as:

```
NeonMC23 <NeonMC23@users.noreply.github.com>
```

Tool names, agent names and generated addresses must never appear in author or committer fields.
The repository hooks in `.githooks/` enforce this for commits and pushes; enable them once with:

```sh
git config core.hooksPath .githooks
```

Rewriting published history to correct an identity requires explicit owner authorization.

## 2. Scope

The rule applies to every file tracked by this repository.

It does not apply to:

- upstream Serpantinum sources, which are read-only reference material;
- third-party text quoted verbatim, which must be clearly marked as a quotation;
- files outside this repository (user configuration, installed system files).

## 3. Exceptions

No exceptions are currently approved.

An exception requires explicit written approval from the project owner, must be narrow (file, reason,
duration), and must be recorded in this section with its date and scope before the content is merged.

## 4. Pre-commit checklist

Before every commit, confirm:

- [ ] Newly created files have English names and English content.
- [ ] Modified text remains English.
- [ ] UI strings are English and routed through `I18n.t(key, fallback)`.
- [ ] Comments and docstrings are English.
- [ ] The commit message is English, imperative, and follows Conventional Commits.
- [ ] Any report delivered with the change is English.
- [ ] No accidental non-English text was introduced.

Optional lightweight check — no dependency required, heuristic only:

```bash
git diff --cached | grep -nP '[éèêëàâäîïôöùûüçÉÈÊËÀÂÄÎÏÔÖÙÛÜÇœŒ]' || true
git log -1 --format=%B | grep -nP '[éèêëàâäîïôöùûüçÉÈÊËÀÂÄÎÏÔÖÙÛÜÇœŒ]' || true
```

These commands flag accented characters. False positives (proper names, mathematical symbols, quoted
upstream data) are expected and reviewed manually. The manual checklist is authoritative; the commands
are a convenience, not a gate.

## 5. Enforcement

- Non-English content is a defect and must be corrected in the same change that introduces it.
- Reviewers and agents must reject or repair non-English additions.
- Existing non-English project content must be corrected when encountered within the approved scope.
- Historical commits are never rewritten to fix language; corrections are forward-only.
- CI may add an automated language check later. None is required at this time.

## 6. Agent behaviour

Every OpenCode session must:

1. Read this file before producing artefacts.
2. Apply it to plans, code, documentation, commits, branch names, and reports.
3. Refuse to introduce non-English content, even when the user writes in another language.
4. Mention compliance in the final report when the change touches text or documentation.

## 7. Document control

| Field | Value |
|---|---|
| Owner | Project owner |
| Effective date | 2026-11-30 |
| Last repository audit | 2026-11-30 — no non-English project content found |
| Review trigger | New contributor, new agent, or any approved exception |
