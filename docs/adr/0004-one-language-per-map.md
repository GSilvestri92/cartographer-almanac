# One language per thematic Map, with one preset for each set of headings

Version 0.1.0 wrote pages only in Italian. To open the plugin to other users, a thematic Map now has one language, set by the preset that creates it: `knowledge-en` has English headings and `knowledge-it` Italian ones. The skill follows the Map's language whatever language the user asks in, so a Map never mixes them. Other languages use the English headings, with the text in the user's language.

## Considered Options

- **One template with English headings and the Italian ones as section aliases**: rejected after a test on Cartographer 0.33.1. An alias is not kept: on write, the server renames the heading to the main one, so Italian pages would end up with English headings.
- **Headings in English for everyone**: rejected because existing Italian pages would mix two languages.
- **A language setting in the plugin**: rejected because it would apply to a whole installation, while one KB can hold Maps in different languages.

## Consequences

The Italian templates keep the slugs `concept` and `open-question` from 0.1.0, and the English ones are `concept-en` and `open-question-en`. The naming is uneven, but Maps and pages created with 0.1.0 stay valid with no migration. `knowledge-reference` has no fixed headings, so both presets carry the same file and the two copies must stay identical. Changing the language of an existing Map means rewriting its pages.
