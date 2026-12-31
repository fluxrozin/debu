#!/bin/bash
# Usage: screenshots.sh <simulator-udid> <path/to/DEBU.app> <output-dir>
set -euo pipefail

udid=$1 app=$2 out=$3
bundle_id=io.github.fluxrozin.debu

capture() {
    local language=$1 locale=$2 appearance=$3
    xcrun simctl ui "$udid" appearance "$appearance"
    xcrun simctl launch --terminate-running-process "$udid" "$bundle_id" \
        -AppleLanguages "($language)" -AppleLocale "$locale"
    sleep 4
    xcrun simctl io "$udid" screenshot "$out/$language-$appearance.png"
}

mkdir -p "$out"
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$app"
capture ja ja_JP light
capture en en_US dark
