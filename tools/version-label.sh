#!/usr/bin/env bash
# Write _version.yml: the label and date shown on the title page of the PDF.
# A tag v<version> on HEAD gives "Version <version>"; anything else is the
# development version. Run before quarto render (the workflow does this).
set -euo pipefail
cd "$(dirname "$0")/.."
# On main the label is the release this commit belongs to (the nearest tag):
# cosmetic changes to the website do not make a new version of the text.
ref="${GITHUB_REF:-$(git symbolic-ref -q --short HEAD || true)}"
tag="$(git describe --tags --abbrev=0 --match 'v[0-9]*' 2>/dev/null || true)"
case "$ref:$tag" in
  refs/heads/development:*|development:*)
    # The number of the release in preparation, from the heading "## Version X, in preparation" in news.qmd.
    next="$(sed -n 's/^## Version \([0-9.]*\), in preparation.*/\1/p' news.qmd | head -1)"
    label="Development version${next:+ $next}" ;;
  *:v[0-9]*)                              label="Version ${tag#v}" ;;
  *)                                      label="Development version" ;;
esac
printf 'format:\n  pdf:\n    date: "%s"\n    date-format: "[%s,] D MMMM YYYY"\n' "$(date -u +%F)" "$label" > _version.yml
# The development build (our staging area) also shows the changes in preparation on the News page.
case "$ref" in refs/heads/development|development) echo 'dev-build: true' >> _version.yml ;; esac
echo "$label, $(date -u +%F)"
