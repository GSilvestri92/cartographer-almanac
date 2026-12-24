# cartographer-almanac

A Cartographer plugin for studied concepts: Map presets in English and Italian, and a skill that files pages in them.

## Read first

- [docs/spec.md](docs/spec.md): what the plugin does and why, platform constraints, what is still to be tested.
- [docs/adr/](docs/adr/): binding decisions. If a request contradicts one, say so before going ahead. If an ADR and the specification disagree, the ADR wins: correct the specification.
- [GLOSSARY.md](GLOSSARY.md): domain terms, definitions only.
- [CONTRIBUTING.md](CONTRIBUTING.md): structure, checks, how to change presets and templates, releases.
- Cartographer's behavior: the documentation of the installed version, never memory: `cartographer docs graph_context query="<keywords>"`.

## After every change

```sh
bash tests/check.sh
```

## Rules

- `main` is protected: work on a branch and open a pull request.
- Pull requests: the admin always bypasses the required approval (`gh pr merge <number> --squash --admin`), unless the user explicitly says otherwise: there are no other contributors. This covers the approval only: the checks must pass first. The branch is deleted after the merge.
- Never approve a plugin for the user: no `--yes` or `--approve-plugins` unless they ask for it for that plugin.
- Ask before changing Meridian's configuration or restarting it.
- Never change a released template, and never rename its slug or headings.
- Make every preset change in both languages.
- Never put keys or tokens in files or in `settings`: only environment variables.
- Write in English, except the Italian headings and phrases of the templates and the skill.
- Don't edit `.claude/skills/` by hand: it is third-party.
