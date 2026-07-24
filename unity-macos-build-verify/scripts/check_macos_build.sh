#!/bin/sh
set -eu

app_path=${1:-}
descriptor_path=${2:-}

if [ -z "$app_path" ]; then
  echo "usage: $0 /absolute/path/Game.app [descriptor-path]" >&2
  exit 2
fi
if [ ! -d "$app_path" ]; then
  echo "missing app: $app_path" >&2
  exit 1
fi

info_plist="$app_path/Contents/Info.plist"
executable=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$info_plist")
identifier=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$info_plist")
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$info_plist" 2>/dev/null || true)
binary="$app_path/Contents/MacOS/$executable"

[ -x "$binary" ] || { echo "missing executable: $binary" >&2; exit 1; }
echo "bundle=$app_path"
echo "executable=$executable"
echo "identifier=$identifier"
echo "version=${version:-unknown}"
file "$binary"
file "$binary" | grep -q 'arm64' || { echo "arm64 slice not found" >&2; exit 1; }

if [ -n "$descriptor_path" ] && [ -e "$descriptor_path" ]; then
  echo "runtime-descriptor-present=$descriptor_path"
  exit 1
fi
echo "runtime-descriptor=absent"
