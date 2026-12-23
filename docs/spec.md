# Almanac specification

Source: [requirements proposal](https://claude.ai/artifact/9ByRPAXPsr88goqcyyA1bZ#0c2df610-74ea) (in Italian), read on 2026-12-23. Parts marked **Verified** come from a check made the same day against the documentation of Cartographer 0.33.0, the version installed at the time.

Almanac adds to the KB a place for what you study and a procedure for filing it. The engine already requires a `type` on every page, and ADRs are already `type: Decision`: what is missing is a convention for general concepts. A nautical almanac collects values already worked out, to be looked up without redoing the math.

## Manifest

```yaml
schema: 2
name: almanac
version: 0.2.1
display_name: Almanac
description: Map presets for studied concepts, in English or Italian, and a skill that files them.
cartographer: ">=0.33.0"
components:
  client:
    sdk: {artifacts: 1}
  server:
    sdk: {presets: 1}
```

## Contents

Meridian is Cartographer's server, Compass its client.

| Piece | Side | Path in `plugin/` | What it holds |
|---|---|---|---|
| `knowledge-en` preset | Meridian | `presets/knowledge-en/` | The contract of a thematic Map with English headings: types, required fields, allowed values and templates |
| `knowledge-it` preset | Meridian | `presets/knowledge-it/` | The same contract, with Italian headings |
| `concept-en` and `concept` templates | Meridian | `templates/` of each preset | An explained idea, in English and in Italian |
| `open-question-en` and `open-question` templates | Meridian | `templates/` of each preset | An open question, in English and in Italian |
| `knowledge-reference` template | Meridian | `templates/` of both presets, identical | Data to look up, and the Map's overview |
| `almanac-capture` skill | Compass | `skills/almanac-capture/SKILL.md` | The procedure the agent follows when you say "save this concept" ("salva questo concetto") |

One of the two presets is applied, once per thematic Map. The agent reads `preset_list`, writes the templates with `artifact_write` and calls `map_create`. If the KB already has a template with the same name but different content, it stops and asks. An update of Almanac never causes this, because a released template does not change ([ADR 0005](adr/0005-released-templates-are-frozen.md)). This is why the template for `Reference` pages is not called `reference`: other Maps already use that name.

## Types and fields

The Map accepts three types. The first two are content, the third records what is missing ([ADR 0001](adr/0001-two-content-types.md)).

| Type | When to use it | Required fields | Template |
|---|---|---|---|
| `Concept` | Explains an idea: what it is and why it matters | `status`, `tags`, `provenance`, `review_after`, `aliases` | `concept-en` or `concept` |
| `Reference` | Collects data to look up: tables, commands, limits, formulas | `status`, `tags`, `provenance`, `review_after` | `knowledge-reference` |
| `Contradiction` | Records an open question someone means to come back to. Minor doubts stay in the text | `contradiction_kind`, `resolution_status`, `involves` | `open-question-en` or `open-question` |

Fields are declared per type and not with `*`, because a `Contradiction` does not use `status`.

Allowed values:

- `status`, for `Concept` and `Reference`: `active` (valid), `deprecated` (no longer valid, with no replacement), `superseded` (replaced by another page). A half-understood concept is `active`, with a linked open question.
- `resolution_status`, for `Contradiction`: `open`, `resolved`, `wontfix`.

`aliases` cannot be empty: a concept with no other name repeats its title ([ADR 0003](adr/0003-synonyms-on-the-page.md)).

`provenance` lists the IDs of the `Source` pages. It also accepts free text, for example "first-hand experience on project X".

Template sections:

| Template | Required | Optional |
|---|---|---|
| `concept-en` | In short, Why it matters | Where I applied it, Not to be confused with, Open questions |
| `concept` | In breve, Perché conta | Dove l'ho applicato, Da non confondere con, Domande aperte |
| `open-question-en` | Question, What is missing to answer it | |
| `open-question` | Domanda, Cosa manca per rispondere | |
| `knowledge-reference` | None: free sections | |

There is no section for sources, because it would repeat `provenance`. "Open questions" holds only links to `Contradiction` pages.

### Language

A thematic Map has one language, set by its preset ([ADR 0004](adr/0004-one-language-per-map.md)). The skill follows it for headings, text and `provenance` notes, whatever language the user asks in. Titles stay in English when that is the usual term, for example "Rate limiting".

- **A new Map**: the skill proposes the language of the KB's other thematic Maps if they all share one, otherwise the one the user writes in, and waits for consent.
- **Languages other than English and Italian**: the Map uses `knowledge-en`, with English headings and the text in the user's language.

Cartographer 0.33.0 has no rules about the language of the content. Sections below go by their English names.

## Where a page goes

A page belongs in a thematic Map if it would still be true and useful without the project it came from; otherwise it belongs in the project's Map ([ADR 0002](adr/0002-thematic-or-project-map.md)). For example, "Rate limiting" is thematic, while `wedding/decision-locmem-throttle` stays in `wedding` and links to it.

- **Two Maps fit**: the page goes where the user would look first, and the other Map's overview links to it. Never two copies.
- **No Map fits**: the skill proposes creating one from the preset and waits for consent. Never a "miscellaneous" Map.
- **Existing project pages**: they are not migrated. The skill edits them only with the user's consent, even just to add a link.

Every thematic Map opens with an **overview**: a `Reference` that links to every `Concept` and `Reference` in the Map, with "map overview" in `provenance` ("panoramica della Map" in an Italian Map) and a review date 12 months away. Pages do not link back to it with a fixed line: the same line on every page would be reported as `repeated_fact`.

## The skill's procedure

The skill writes only when the user asks. During other work it may offer, in one line, to save a reusable concept. It may do so several times in a session, as long as the concepts are different. It does not repeat an offer that was accepted or declined.

1. **Search** the whole KB for the term in the user's language, in the Map's language and in English, the acronym with its long form and the synonyms, then read the candidates ([ADR 0003](adr/0003-synonyms-on-the-page.md)).
2. **Decide** whether the concept is new, using the table below.
3. **Register the sources** with `source_register`, which recognizes duplicates. A source already there as `pending` stays so, because it may be waiting for a full ingest, and the skill tells the user. If the `sources` journal is missing, the skill says so and asks: it does not create the journal on its own.
4. **Write** the page from the template, in the user's words. The same write adds the index entry and the link from the overview.
5. **Link the projects** that use the concept under "Where I applied it", and propose the reverse link on the project pages.
6. **Record the open questions** as `Contradiction` pages of kind `open_question`, linked from the concept. When one is answered or dropped, the answer goes in the concept, the question becomes `resolved` or `wontfix` and links to the concept, and the concept drops its link.

| What it finds | What it does |
|---|---|
| Same definition, another name | Updates the page and adds the name to `aliases` |
| A special case ("token bucket" of "rate limiting") | A new page if it has a definition of its own, otherwise a `###` section in the existing one |
| A neighboring concept ("throttling" and "rate limiting") | Two pages, linked to each other under "Not to be confused with" |
| A page already `superseded` | Works on the page that replaced it |
| A page already `deprecated` | Asks whether to bring it back or write a new one |
| Doubt | Asks the user and writes nothing |

### Expiry

The skill proposes the `review_after` date:

- **24 months** for stable principles;
- **12 months** by default;
- **6 months** for anything that depends on versions, prices or products.

Past that date the skill still uses the page, but warns the user. It checks the sources again only if the user agrees, and moves the date only after that check.

**Saving tokens.** Rereading a concept that has already been distilled avoids repeating the research, for every agent connected to the KB.

### Boundary with `cartographer-kb-ingest`

The two skills stay separate and neither calls the other. `cartographer-kb-ingest` starts from a source and absorbs its content; `almanac-capture` starts from a concept and registers the sources it cites, without distilling them in full. If the user asks to save a whole document, `almanac-capture` points them to `cartographer-kb-ingest`.

## Platform constraints

**Verified** on Cartographer 0.33.0:

- A preset is data that an agent applies once, with the caller's permissions. Updating the plugin does not change Maps already created.
- `presets: 1` is enough as long as the preset has no dashboards, which need level 2.
- The skill is installed globally on every connected client, not per project.
- A plugin cannot give a skill the name of one bundled with Cartographer.
- A Map with `concept_types` reports every type that is not listed, `Contradiction` included.
- If a Map declares templates, every page in it must follow one. Sections the template does not name are reported, unless it sets `x-template.open_sections: true`.
- A page with no incoming and no outgoing links is refused, and the Map's index does not count. The documentation asks for an incoming link, but in the test of 2026-12-23 an outgoing one was enough. The only page of a Map is exempt.
- The same line on several pages is reported as `repeated_fact`.
- `source_register` writes to a journal, `sources` by default, and does not create it.
- A section alias is not kept: on write, the server renames the heading to the main one. Tested on 0.33.1.
- `supersede` is refused while a valid page, the overview included, links to the page being retired. With `deprecated`, the index entry must also be removed by hand.
- `supersede` writes `status: superseded`. `archived` means "finished and already carried over elsewhere", not "wrong".
- `review_after` accepts only `YYYY-MM-DD` or an RFC 3339 date. A past date is reported as `stale_claim`.
- A required field with an empty list counts as missing, and the write is refused. Tested on 0.33.1.
- Search ignores terms under three characters. Tested on 0.33.1.
- Search matches words and also reads the frontmatter. When a page is created, Cartographer only points out titles that are nearly the same.

## Repository and installation

The plugin lives in `plugin/` and not at the root, because Cartographer includes even files it does not recognize in the digest: with the plugin at the root, every documentation change would mean approving it again. The trade-off is that it installs from the cloned folder and not from a git URL, which needs the manifest at the root.

The two sides are installed separately:

- **Server** (preset and templates): `cartographer plugin vendor plugin --to <plugins_dir>`, then the digest in Meridian's configuration and a restart.
- **Client** (skill), on every computer: `cartographer plugin install <plugin folder>`, the user's approval, then `cartographer sync`.

```yaml
plugins_dir: <absolute path>
plugins:
  almanac:
    digest: <digest>
```

After installation, once per KB:

1. Create the `sources` journal, if it is missing.
2. Apply the preset of the chosen language to create the first thematic Map. In the author's KB this was `data-architecture`; `martech` will be created with its first concept.
3. Write the Map's overview.

## Acceptance criteria

1. `cartographer plugin validate plugin` passes.
2. Used twice on the same concept, the skill updates the page and does not create a second one.
3. The same concept, saved under its names in two languages, stays one page.
4. A similar but distinct concept produces two pages linked to each other.
5. An expired page triggers a warning, and the date does not change without checking the sources.
6. Applying a preset leaves the templates already in the KB untouched.
7. Every page follows its Map's language, whatever language the user asks in.

## Status

Version 0.2.1 is in `plugin/`: it corrects the skill and leaves the presets as they were in 0.2.0, which added English Maps. It is the first tagged release, and has been on the author's server since 2026-12-23, with Cartographer 0.33.1. Moving from 0.1.0 needs no change to a KB made with 0.1.0: its templates are identical to those of `knowledge-it`. The author's KB has the `sources` journal and two thematic Maps: `data-architecture`, which only has its overview so far, and `infrastruttura`, created with the first concepts.

Tested on temporary servers, calling the tools in the order the skill prescribes:

- **Passed by 0.1.0**, on Meridian 0.33.0: criteria 1 and 6.
- **Passed by 0.2.0**, on Meridian 0.33.1: criteria 1 and 6, with an Italian and an English Map in the same KB. Each kept its own headings, and the Italian Map refused an English template.
- **Passed by 0.2.1**, on Meridian 0.33.1: criterion 1, a concept whose only alias is its title, closing an open question, and citing a source that is still `pending`.

Version 0.1.0 of the skill was then used in real sessions with Claude Code, on the real KB:

- **Passed**: criteria 2, 3 and 4. "Rate limiting", asked for again as "limitazione di frequenza", stayed one page, with the Italian name added to `aliases`. "Throttling" got its own page, linked to the first in both directions.
- **To be tested**: the 0.2.1 skill in a real session, criterion 7 included, and criterion 5. The platform side is verified: a past date is reported. Other agents are still to be tested too.

## Open questions

None.
