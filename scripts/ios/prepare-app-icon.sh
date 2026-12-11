#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
ICONSET="$REPO_ROOT/iosApp/iosApp/Assets.xcassets/AppIcon.appiconset"
SOURCE="$REPO_ROOT/docs/branding/AstraIconSource.png"
OUTPUT="$ICONSET/AppIcon.png"

if [[ ! -s "$SOURCE" ]]; then
  echo "::error::Astra iOS app icon source is missing: $SOURCE"
  exit 1
fi

mkdir -p "$ICONSET"
sips -z 1024 1024 "$SOURCE" --out "$OUTPUT" >/dev/null

if [[ ! -s "$OUTPUT" ]]; then
  echo "::error::Astra iOS app icon generation produced no output."
  exit 1
fi

DIMENSIONS="$(sips -g pixelWidth -g pixelHeight "$OUTPUT")"
WIDTH="$(awk '/pixelWidth:/ { print $2 }' <<< "$DIMENSIONS")"
HEIGHT="$(awk '/pixelHeight:/ { print $2 }' <<< "$DIMENSIONS")"

if [[ "$WIDTH" != "1024" || "$HEIGHT" != "1024" ]]; then
  echo "::error::Astra iOS app icon must be exactly 1024x1024; got ${WIDTH:-unknown}x${HEIGHT:-unknown}."
  exit 1
fi

echo "Prepared iOS AppIcon: $OUTPUT ($WIDTH x $HEIGHT)"
