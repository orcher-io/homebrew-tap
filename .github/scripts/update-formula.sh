#!/usr/bin/env bash
# Opens, or updates, the pull request that moves Formula/orcher.rb to the
# CLI's latest release. Run by update.yml in a checkout of main, with
# GH_TOKEN and GITHUB_REPOSITORY set. Does nothing when main or the open
# pull request already has that release's formula.
set -euo pipefail

cli=orcher-io/cli
formula=Formula/orcher.rb
branch=update/orcher

tag=$(gh api "repos/$cli/releases/latest" --jq .tag_name)
if ! [[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "::error::$cli's latest release is '$tag', which is not a version"
  exit 1
fi
version=${tag#v}

# A release is created before its files are built and uploaded.
assets=$(gh api "repos/$cli/releases/tags/$tag" --jq '.assets[].name')
for name in orcher.rb sha256.sum; do
  if ! grep -qx "$name" <<<"$assets"; then
    echo "$tag has no $name yet; looking again at the next run."
    exit 0
  fi
done
files=$(mktemp -d)
gh release download "$tag" --repo "$cli" --pattern orcher.rb --pattern sha256.sum --dir "$files"

# The formula must be this version's, and every archive it installs must be
# this release's, under the checksum the release lists for it.
if ! grep -qx "  version \"$version\"" "$files/orcher.rb"; then
  echo "::error::the formula attached to $tag is not for $version"
  exit 1
fi
archives=0
while read -r url sha; do
  name=${url##*/}
  if [ "$url" != "https://github.com/$cli/releases/download/$tag/$name" ] ||
    ! grep -qxF "$sha *$name" "$files/sha256.sum"; then
    echo "::error::the formula's $url does not match $tag's sha256.sum"
    exit 1
  fi
  archives=$((archives + 1))
done < <(awk -F'"' '/^ *url "/ {url = $2} /^ *sha256 "/ {print url, $2}' "$files/orcher.rb")
if [ "$archives" -eq 0 ] || [ "$archives" -ne "$(grep -c '^ *url "' "$files/orcher.rb")" ]; then
  echo "::error::the formula attached to $tag has an archive without a checksum"
  exit 1
fi

if cmp -s "$files/orcher.rb" "$formula"; then
  echo "$formula is already at $version."
  exit 0
fi

title="chore: orcher $version"
pr=$(gh pr list --repo "$GITHUB_REPOSITORY" --head "$branch" --base main --state open \
  --json number --jq '.[0].number // empty')
if [ -n "$pr" ] && git fetch -q --depth 1 origin "$branch" &&
  git show "FETCH_HEAD:$formula" | cmp -s - "$files/orcher.rb"; then
  echo "Pull request #$pr already moves $formula to $version."
  exit 0
fi

cp "$files/orcher.rb" "$formula"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git switch -q -C "$branch"
git add "$formula"
git commit -q -m "$title"
# Only this script writes the branch, so what an earlier run left is replaced.
git push -q --force origin "$branch"

body="Moves the formula to [orcher $version](https://github.com/$cli/releases/tag/$tag), as attached to that release. Merging this publishes it to Homebrew."
if [ -n "$pr" ]; then
  gh pr edit "$pr" --repo "$GITHUB_REPOSITORY" --title "$title" --body "$body"
else
  gh pr create --repo "$GITHUB_REPOSITORY" --base main --head "$branch" --title "$title" --body "$body"
fi
echo "Merge the pull request to publish orcher $version to Homebrew." >>"${GITHUB_STEP_SUMMARY:-/dev/null}"
