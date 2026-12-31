#!/bin/bash
# Usage: export-attachments.sh <Tests.xcresult> <output-dir>
# Copies the attachments the tests named like "01-notice", dropping Xcode's own debug files.
set -euo pipefail

raw=$(mktemp -d)
xcrun xcresulttool export attachments --path "$1" --output-path "$raw" > /dev/null
mkdir -p "$2"
jq -r '.[].attachments[]
    | select(.suggestedHumanReadableName | test("^[0-9]{2}-[a-z0-9-]+_"))
    | [.exportedFileName, .suggestedHumanReadableName] | @tsv' "$raw/manifest.json" |
    while IFS=$'\t' read -r file name; do cp "$raw/$file" "$2/$name"; done
