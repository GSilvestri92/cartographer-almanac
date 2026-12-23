# A released template never changes: a change gets a new slug

Templates are copied into the user's KB when a map is created, and one copy serves every map that uses it. The skill stops when the KB already has a template with the same slug but different content, because overwriting it would change the rules of existing pages. If a new version of Almanac changed a released template, everyone with a map would hit that stop when creating the next one. So the content of a template is frozen once it is in a release. A change is a new template with a new slug, such as `concept-en-2`, and the preset points to it.

## Considered Options

- **Overwrite the template with the user's consent**: rejected because pages already written could stop following it, and the skill would have to migrate them.
- **Ask the user to merge the two versions by hand**: rejected because it turns every update into work for the user.

## Consequences

Existing maps keep their templates, and only new maps get the new ones. The skill recognizes a thematic map by its templates, so a new slug must be added there too. Even a typo in a released template stays, unless it is worth a new slug. The rest of a preset can change, because it only affects maps created later. The stop remains for templates the user has edited or that come from elsewhere. CI compares the templates with every release tag, so every release needs one.
