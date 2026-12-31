#!/bin/bash
# Usage: screenshots.sh <simulator-udid> <path/to/DEBU.app> <output-dir>
set -euo pipefail

udid=$1 app=$2 out=$3
bundle_id=io.github.fluxrozin.debu

capture() {
    local name=$1 language=$2 locale=$3 appearance=$4
    shift 4
    xcrun simctl ui "$udid" appearance "$appearance"
    xcrun simctl launch --terminate-running-process "$udid" "$bundle_id" \
        -AppleLanguages "($language)" -AppleLocale "$locale" -hasSeenNotice YES "$@"
    sleep 4
    xcrun simctl io "$udid" screenshot "$out/$name.png"
}

mkdir -p "$out"
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$app"
# The first launch after install is slow enough to be captured as a blank screen.
xcrun simctl launch "$udid" "$bundle_id"
sleep 15
capture empty ja ja_JP light -standard jasso
capture jasso-normal ja ja_JP light -standard jasso -heightCm 170 -weightKg 65
capture jasso-near-boundary ja ja_JP dark -standard jasso -heightCm 200 -weightKg 99.84
capture who-imperial en en_US dark -standard who -heightCm 170 -weightKg 65
capture who-moderate ja ja_JP light -standard who -heightCm 200 -weightKg 66
capture who-outside en en_US light -standard who -heightCm 200 -weightKg 200
xcrun simctl ui "$udid" content_size accessibility-extra-extra-extra-large
capture largest-text ja ja_JP light -standard jasso -heightCm 170 -weightKg 65
xcrun simctl ui "$udid" content_size large
