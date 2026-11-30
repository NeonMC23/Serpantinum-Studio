# Contributing

Serpantinum Studio is English-only. Read `AGENTS.md` before contributing.

## Commit identity

Every commit must be authored and committed as:

```
NeonMC23 <NeonMC23@users.noreply.github.com>
```

No other identity is permitted. Tool names, agent names and generated addresses must not appear in
author or committer fields.

Configure the repository once:

```sh
git config user.name "NeonMC23"
git config user.email "NeonMC23@users.noreply.github.com"
```

## Enable the identity hooks

```sh
git config core.hooksPath .githooks
```

`.githooks/pre-commit` blocks commits with a wrong identity. `.githooks/pre-push` audits outgoing
commits and blocks pushes that contain a tool identity.

## Workflow

1. Create a focused branch from the current integration branch.
2. Keep changes small and reviewable.
3. Run the relevant checks before committing:
   - `qmltestrunner -input tests/qml -platform offscreen` with `QML_XML_ALLOW_FILE_READ` unset;
     set `QML_XHR_ALLOW_FILE_READ=1` for fixture tests.
   - `bash tests/shell/run.sh`
   - `bash tests/integration/run.sh`
   - `bash tests/integration/crash-recovery.sh`
   - `bash tests/integration/library.sh`
   - `bash tests/packaging/run.sh`
   - `qmllint` on modified QML files.
4. Use Conventional Commits in English.
5. Push and verify the remote branch.

## Documentation

- Architecture: `docs/architecture/`
- Audit evidence: `docs/audit/`
- User guides: `docs/user/`
- Campaign log: `docs/development/OVERNIGHT-CAMPAIGN.md`

## Upstream contributions

Never merge upstream pull requests. Never force-push to `ilyamiro/serpantinum`. Follow the contribution
rules in `upstream/README.md`.
