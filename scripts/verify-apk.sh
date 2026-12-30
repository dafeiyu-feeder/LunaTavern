#!/usr/bin/env bash
set -euo pipefail

apk="${1:?Usage: bash scripts/verify-apk.sh file.apk}"
sdk="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-/opt/android-sdk}}"
tools="${BUILD_TOOLS_DIR:-$sdk/build-tools/35.0.0}"

# Force JAR verification even when minSdk would let apksigner skip it.
report="$("$tools/apksigner" verify --min-sdk-version 21 --verbose --print-certs "$apk")"
printf '%s\n' "$report"
for scheme in v1 v2 v3; do
  if [[ ! "$report" =~ Verified\ using\ $scheme\ scheme[^:]*:\ true ]]; then
    echo "Missing or invalid $scheme signature: $apk" >&2
    exit 1
  fi
done
if [[ "$report" == *'CN=Android Debug'* ]]; then
  echo "Debug certificate on release APK: $apk" >&2
  exit 1
fi
"$tools/zipalign" -c -P 16 4 "$apk"
"$tools/aapt2" dump badging "$apk" | awk '/^(package:|sdkVersion:|targetSdkVersion:|native-code:)/'
