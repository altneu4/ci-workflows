#!/usr/bin/env bash
# Lists the files a CI check should look at: those changed since BASE (and still present),
# or every tracked file when ALL_FILES is true, BASE is empty, or BASE is not in the
# checkout. .ci/ (this repo, checked out by the workflows) is never listed.
#
#   scripts/changed-files.sh <base-sha|""> <all-files:true|false> <extended-regex>
set -euo pipefail

base="${1:-}"
all="${2:-false}"
pattern="${3:-.}"

if [[ "$all" == "true" || -z "$base" ]]; then
    git ls-files
elif ! git cat-file -e "${base}^{commit}" 2>/dev/null; then
    # Base not in this checkout (shallow clone): treat every file as changed, so a
    # check that depends on "did this change?" errs toward running, never skipping.
    echo "changed-files: base $base not available; listing every file" >&2
    git ls-files
else
    git diff --name-only --diff-filter=ACMR "$base"...HEAD
fi | grep -E -- "$pattern" | grep -vE '^\.ci/' || true
