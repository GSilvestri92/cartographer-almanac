# cartographer-almanac

A Cartographer plugin that gives structure to studied concepts, outside any project: Map presets in English and Italian, their templates and a skill that files them.

Status: version 0.2.1 is written and tested on a temporary KB. What is installed and what is left to test: "Status" in `docs/spec.md`.

## Before you start

- Read `docs/spec.md`: requirements, manifest, verified constraints, acceptance criteria and open questions.
- Decisions: one ADR per file in `docs/adr/` (`NNNN-slug.md`). Domain terms: `GLOSSARY.md` at the root, definitions only. Both grow during the work, with the `grill-with-docs` skill: don't create them empty.
- ADRs are binding. If a request contradicts one, say so before going ahead. If an ADR and the specification disagree, the ADR wins and the specification must be corrected.
- For Cartographer's behavior, consult the documentation of the installed version, never memory: `cartographer docs graph_context query="<keywords>"`.

## Structure

- `plugin/`: only what Cartographer installs, with `cartographer-plugin.yaml` at its root. Every file in here is part of the digest, so changing one means approving the plugin again.
- `docs/`, `GLOSSARY.md`, `AGENTS.md`, `.claude/`, `.github/`: outside the digest. `docs/assets/demo.svg` is the README's animated demo.
- `.claude/skills/`: third-party skills, pinned by `skills-lock.json`, with their license in `LICENSE`. Don't edit them by hand.

## Commands

```sh
cartographer plugin validate plugin
```

Run it after every change in `plugin/`. It works offline and installs nothing.

On every pull request, `.github/workflows/validate.yml` runs it on the oldest supported and the newest tested Cartographer, and checks that the two presets match, that released templates have not changed, that the version is the same in the manifest, the README and `docs/spec.md`, and that line endings are LF. When you change the minimum version or test a newer one, update the versions and hashes there.

To release, once the pull request with the new version is merged, put the tag `v<version>` on that commit of `main` and publish a GitHub release from it.

## Rules

- `main` is protected: every change goes through a branch and a pull request.
- Approving a plugin is up to the user: never use `--yes` or `--approve-plugins` unless the user explicitly asks for it for that plugin.
- Don't change Meridian's configuration or restart it without asking.
- Declare the minimum permissions in the manifest.
- Never put keys or tokens in files or in `settings`: only environment variables.
- LF line endings: the digest depends on the bytes.
- Write everything in this repository in English. The exceptions are the headings of the Italian templates, and the Italian headings and phrases quoted in the skill.
- The two presets have the same contract: a change to one goes into the other too. `knowledge-reference.md` is the same file in both.
- Never rename a template slug or a heading already released: pages in users' KBs depend on them ([ADR 0004](docs/adr/0004-one-language-per-map.md)).
- Never change a released template: add one with a new slug ([ADR 0005](docs/adr/0005-released-templates-are-frozen.md)).
- No scripts: the server side holds only data (`presets/`), the client side only the skill.
- The skill always looks for an existing concept before creating one.
