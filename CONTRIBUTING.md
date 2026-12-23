# Contributing

Issues and pull requests are welcome, in English. Read the [specification](docs/spec.md) and the [decisions](docs/adr/) first: they explain why things are the way they are.

## Structure

- `plugin/`: only what Cartographer installs. Every file in here is part of the digest, so changing one means approving the plugin again.
- `tests/`: the checks, and the tests of the checks.
- `docs/`: the specification, the decisions (one ADR per file, `NNNN-slug.md`) and the README's demo.
- `.claude/skills/`: third-party skills, pinned by `skills-lock.json`, with their license in `LICENSE`.

## Checks

You need bash, git and Cartographer. On Windows, use Git Bash.

```sh
bash tests/check.sh
bash tests/check-test.sh
```

`check.sh` validates the plugin and checks what Cartographer does not: that the two presets match, that the skill names their templates and sections, that released templates have not changed, that versions agree and that line endings are LF. It compares with the release tags, so run `git fetch --tags` first.

`check-test.sh` breaks a temporary copy in one way at a time and expects the matching error. When you add a check, add its case there.

Every pull request runs both on the newest tested Cartographer, and validates the plugin on the oldest supported one too. When you change the minimum version or test a newer one, update the versions and hashes in `.github/workflows/validate.yml`.

What the agent does with the skill cannot be checked this way: try the [acceptance criteria](docs/spec.md#acceptance-criteria) by hand on a temporary KB, and update the specification's status.

## Changing the plugin

- The two presets have the same contract: a change to one goes into the other too. `knowledge-reference.md` is the same file in both.
- Never change a released template, nor rename its slug or headings: pages in users' KBs depend on them. Add a template with a new slug, point the preset to it and name it in the skill ([ADR 0004](docs/adr/0004-one-language-per-map.md), [ADR 0005](docs/adr/0005-released-templates-are-frozen.md)).
- The plugin has no scripts: the server side holds only data (`presets/`), the client side only the skill.
- The skill always looks for an existing concept before creating one.
- Declare the minimum permissions in the manifest.

## Releasing

1. Raise the version in the manifest, the skill, `README.md` and `docs/spec.md`. `check.sh` finds the ones you miss.
2. Merge the pull request.
3. Put the tag `v<version>` on that commit of `main` and publish a GitHub release from it.
