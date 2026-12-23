# Synonyms live on the page, not in glossary.yaml

Cartographer's search matches words, not meaning: without synonyms, "limitazione di frequenza" does not find "Rate limiting", and the skill would create a duplicate. Every `Concept` therefore lists its other names in `aliases`: the terms in the user's language and in English, and the acronym. Search also reads page metadata, so this one field is enough, and it is written together with the page.

## Considered Options

- **`glossary.yaml`**: the native mechanism, which expands every search in the KB. Rejected for now because it is a single file to keep in step with the pages, and it does not allow the same word under two concepts.

## Consequences

Cartographer gives `aliases` no meaning of its own: keeping it complete is the skill's job. We move to `glossary.yaml` if searches keep missing pages that exist.
