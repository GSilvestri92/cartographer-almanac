# Only two content types: Concept and Reference

The original proposal had four: `Concept`, `Summary`, `Reference` and `Note`. We keep `Concept` for explained ideas and `Reference` for data to look up, because no boundary separates the other two from these in a way an agent can apply consistently. The Map also accepts `Contradiction`, but that type records open questions and is not a content type.

## Considered Options

- **`Summary`**: rejected because a source's summary is already the body of its `Source` page.
- **`Note`**: rejected because it would collect everything nobody had classified.

## Consequences

Adding a type later only takes a Map update. Removing one means reclassifying its pages, so we start from the minimum.
