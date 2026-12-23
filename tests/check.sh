#!/usr/bin/env bash
# Checks what `cartographer plugin validate` does not. Changes nothing.
# Usage: tests/check.sh        Needs bash, git and Cartographer.
# CARTOGRAPHER=<path> picks another binary.
set -uo pipefail
cd "${BASH_SOURCE[0]%/*}/.." || exit 1

presets=plugin/presets
skill=plugin/skills/almanac-capture/SKILL.md
manifest=plugin/cartographer-plugin.yaml
status=0

fail() {
  echo "::error::$*"
  status=1
}

# same <message> <text> <text>
same() {
  [ "$2" = "$3" ] || {
    fail "$1"
    diff <(echo "$2") <(echo "$3")
  }
}

# Slugs of the templates a preset uses, one per line.
templates() { sed -n 's/^templates: \[\(.*\)\]$/\1/p' "$presets/$1/preset.yaml" | tr -d ' ' | tr ',' '\n'; }
contract() { grep -vE '^(description|templates|default_template):' "$presets/$1/preset.yaml"; }
default_template() { sed -n 's/^default_template: //p' "$presets/$1/preset.yaml"; }
# Frontmatter without the optional sections, whose names are translated.
fields() { sed -n '2,/^---$/p' "$1" | grep -v '^x-template.optional_sections:'; }
headings() { grep '^## ' "$1"; }
version_of() { sed -n 's/^version: "\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' "$1" | head -n 1; }

check_plugin() {
  "${CARTOGRAPHER:-cartographer}" plugin validate plugin || fail "The plugin is not valid"

  # Every file in plugin/ is part of the digest.
  local extra
  extra=$(find plugin -type f | grep -vE '^plugin/(cartographer-plugin\.yaml|presets/[^/]+/preset\.yaml|presets/[^/]+/templates/[^/]+\.md|skills/almanac-capture/SKILL\.md)$')
  [ -z "$extra" ] || fail "Unexpected files in plugin/:" $extra
}

check_presets_match() {
  same "The two presets have different contracts" "$(contract knowledge-en)" "$(contract knowledge-it)"
  same "The two presets use different templates" \
    "$(templates knowledge-en | sed 's/-en//')" "$(templates knowledge-it)"
  same "The two presets have different default templates" \
    "$(default_template knowledge-en | sed 's/-en//')" "$(default_template knowledge-it)"
  cmp -s $presets/knowledge-{en,it}/templates/knowledge-reference.md ||
    fail "knowledge-reference.md differs between the two presets"

  local slug en it
  for slug in $(templates knowledge-en); do
    en=$presets/knowledge-en/templates/$slug.md
    it=$presets/knowledge-it/templates/${slug/-en/}.md
    [ -f "$en" ] && [ -f "$it" ] || {
      fail "Template $slug is missing in one language"
      continue
    }
    same "The fields of $slug differ between the two languages" "$(fields "$en")" "$(fields "$it")"
    same "The number of sections of $slug differs between the two languages" \
      "$(headings "$en" | wc -l)" "$(headings "$it" | wc -l)"
  done
}

check_templates_follow_preset() {
  local preset slug file type required
  for preset in knowledge-en knowledge-it; do
    for slug in $(templates $preset); do
      file=$presets/$preset/templates/$slug.md
      [ -f "$file" ] || continue # reported above
      type=$(sed -n 's/^type: //p' "$file")
      required=$(sed -n '/^required_fields:/,/^field_values:/s/^  '"$type"': //p' "$presets/$preset/preset.yaml")
      same "$slug and $preset require different fields for type $type" \
        "$required" "$(sed -n 's/^x-template.required_fields: //p' "$file")"
    done
  done
}

check_skill_follows_templates() {
  local preset slug heading
  for preset in knowledge-en knowledge-it; do
    for slug in $(templates $preset); do
      grep -qF "\`$slug\`" $skill || fail "The skill does not name the template $slug"
      while read -r heading; do
        grep -qF "\`$heading\`" $skill || fail "The skill does not name the section '$heading' of $slug"
      done < <(headings "$presets/$preset/templates/$slug.md")
    done
  done
}

check_releases() {
  local tags tag changed version
  tags=$(git tag --list 'v*')
  [ -n "$tags" ] || fail "No release tag found: run git fetch --tags"

  # ADR 0005: a released template never changes, a new slug is added instead.
  for tag in $tags; do
    changed=$(git diff --no-renames --diff-filter=a --name-only "$tag" -- "$presets/*/templates/*") ||
      fail "Cannot compare the templates with $tag"
    [ -z "$changed" ] || fail "Templates released in $tag were changed or removed:" $changed
  done

  version=$(version_of $manifest)
  if git rev-parse -q --verify "refs/tags/v$version" > /dev/null; then
    git diff --quiet "v$version" -- plugin ||
      fail "plugin/ differs from the released v$version: raise the version"
  fi
}

check_versions() {
  local version
  version=$(version_of $manifest)
  [ -n "$version" ] || {
    fail "The manifest has no version"
    return
  }
  same "The skill has another version" "$version" "$(version_of $skill)"
  grep -qF "badge/version-$version-" README.md || fail "The badge in README.md is not $version"
  grep -qF "![Version $version]" README.md || fail "The badge text in README.md is not $version"
  grep -qF -- "--branch v$version " README.md || fail "The clone command in README.md is not v$version"
  same "The manifest in docs/spec.md is not the real one" \
    "$(cat $manifest)" "$(sed -n '/^## Manifest$/,/^```$/p' docs/spec.md | sed '1,/^```yaml$/d;/^```$/d')"
}

check_line_endings() {
  local files
  files=$(
    git ls-files --eol | grep -E '^i/(crlf|mixed)' | cut -f 2
    # The digest is computed on the files on disk.
    git ls-files -co --exclude-standard --eol plugin | grep -E ' w/(crlf|mixed)' | cut -f 2
  )
  [ -z "$files" ] || fail "These files have CRLF line endings:" $files
}

check_plugin
check_presets_match
check_templates_follow_preset
check_skill_follows_templates
check_releases
check_versions
check_line_endings
[ $status -eq 0 ] && echo "All checks passed"
exit $status
