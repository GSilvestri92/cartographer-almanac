#!/usr/bin/env bash
# Tests check.sh: breaks a temporary copy of the repository in one way at a time
# and expects the matching error. Usage: tests/check-test.sh
set -uo pipefail
cd "${BASH_SOURCE[0]%/*}/.." || exit 1

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# A clone brings the tags; the files come from the working tree.
git clone -q . "$tmp/base" || exit 1
find "$tmp/base" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
git ls-files -co --exclude-standard | while read -r file; do
  if [ -f "$file" ]; then echo "$file"; fi
done | tar -cf - -T - | tar -xf - -C "$tmp/base"

en=plugin/presets/knowledge-en
it=plugin/presets/knowledge-it
skill=plugin/skills/almanac-capture/SKILL.md
manifest=plugin/cartographer-plugin.yaml
version=$(sed -n 's/^version: //p' $manifest)
count=0

# The copy counts as released, so the tests also work while a release is being prepared.
(
  cd "$tmp/base" &&
    git add -A &&
    git -c user.name=test -c user.email=test@example.com commit -q --allow-empty -m test &&
    git tag -f "v$version" > /dev/null
) || exit 1

# breaks <expected error, or "" for none> <command that breaks the copy>
breaks() {
  count=$((count + 1))
  run "$1" "$2" "$tmp/$count" &
  # A few at a time: Git Bash fails to start processes under load.
  [ $((count % 4)) -ne 0 ] || wait
}

run() {
  local expected=$1 change=$2 dir=$3 output code
  cp -r "$tmp/base" "$dir"
  (cd "$dir" && eval "$change") || {
    echo "FAIL  cannot apply: $change" | tee "$dir.failed"
    return
  }
  output=$(bash "$dir/tests/check.sh" 2>&1)
  code=$?
  if [ -z "$expected" ] && [ $code -eq 0 ]; then
    echo "ok    accepted: $change"
  elif [ -n "$expected" ] && [ $code -ne 0 ] && grep -qF "::error::$expected" <<< "$output"; then
    echo "ok    $expected"
  else
    printf 'FAIL  %s\n      expected: %s\n%s\n' "$change" "${expected:-no error}" "$output" | tee "$dir.failed"
  fi
}

# Raises the version everywhere, as a release does.
bump="sed -i 's/${version//./\\.}/9.9.9/g' $manifest $skill README.md docs/spec.md"
# Adds a new slug for the concept template, as ADR 0005 asks.
new_en="cp $en/templates/concept-en.md $en/templates/concept-en-2.md; sed -i 's/concept-en/concept-en-2/g' $en/preset.yaml"
new_it="cp $it/templates/concept.md $it/templates/concept-2.md; sed -i '/template/s/concept\b/concept-2/' $it/preset.yaml"
new_skill="sed -i 's/\`concept-en\`, /\`concept-en-2\`, /; s/\`concept\`, /\`concept-2\`, /' $skill"

breaks "" ":"
breaks "" "$bump"
breaks "" "$bump; $new_en; $new_it; $new_skill"

breaks "The plugin is not valid" "rm $en/templates/open-question-en.md"
breaks "Unexpected files in plugin/" "echo x > plugin/notes.txt"

breaks "The two presets have different contracts" "sed -i 's/wontfix/dropped/' $en/preset.yaml"
breaks "The two presets use different templates" "$new_en"
breaks "The two presets have different default templates" "sed -i 's/^default_template.*/default_template: open-question/' $it/preset.yaml"
breaks "knowledge-reference.md differs" "echo x >> $it/templates/knowledge-reference.md"
breaks "The fields of concept-en differ" "sed -i 's/^status: active/status: draft/' $it/templates/concept.md"
breaks "The number of sections of concept-en differs" "echo '## Altro' >> $it/templates/concept.md"

breaks "concept-en and knowledge-en require different fields for type Foo" "sed -i 's/^type: Concept/type: Foo/' $en/templates/concept-en.md"
breaks "concept and knowledge-it require different fields" "sed -i 's/aliases\]/aliasez]/' $it/preset.yaml"

breaks "The skill does not name the template concept-en-2" "$new_en; $new_it"
breaks "The skill does not name the section '## Perché conta'" "sed -i 's/## Perché conta/## Perché importa/' $skill"

breaks "Templates released in v$version were changed or removed" "echo x >> $en/templates/concept-en.md"
breaks "Templates released in v$version were changed or removed" "mv $en/templates/concept-en.md $en/templates/renamed.md"
breaks "plugin/ differs from the released v$version" "echo x >> $skill"
breaks "No release tag found" "git tag | xargs git tag -d > /dev/null"

breaks "The manifest has no version" "sed -i '/^version:/d' $manifest"
breaks "The skill has another version" "sed -i 's/^version: .*/version: \"9.9.9\"/' $skill"
breaks "The badge in README.md" "sed -i 's/version-$version/version-0.0.0/' README.md"
breaks "The badge text in README.md" "sed -i 's/Version $version/Version 0.0.0/' README.md"
breaks "The clone command in README.md" "sed -i 's/--branch v$version/--branch v0.0.0/' README.md"
breaks "The manifest in docs/spec.md" "sed -i 's/>=0.33.0/>=0.34.0/' docs/spec.md"

breaks "These files have CRLF line endings" "sed -i 's/$/\r/' $it/preset.yaml"
breaks "These files have CRLF line endings" "git update-index --add --cacheinfo 100644,\$(printf 'a\r\n' | git hash-object -w --stdin),docs/crlf.md"
wait

failed=$(find "$tmp" -maxdepth 1 -name '*.failed' | wc -l)
echo "$((count - failed)) of $count cases passed"
[ "$failed" -eq 0 ]
