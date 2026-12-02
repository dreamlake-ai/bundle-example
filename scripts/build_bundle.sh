#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

if ! git diff --quiet HEAD --; then
  printf 'Commit your source changes before building the payload.\n' >&2
  exit 1
fi
output=dist/bundle-example
if [[ -e "$output" ]]; then
  printf 'Move aside %s before rebuilding.\n' "$output" >&2
  exit 1
fi

mkdir -p dist
work=$(mktemp -d dist/.bundle-build.XXXXXX)
trap 'rm -rf "$work"' EXIT
source="$work/source"
payload="$work/payload"
mkdir -p "$source" "$payload/robots" "$payload/backends"
git archive HEAD | tar -xf - -C "$source"
dl bundle build "$source" --output "$payload"
cp "$source/README.md" "$source/bundle.json" "$payload/"
cp "$source/src/bundle_example/assets/arm.xml" "$payload/robots/"
cp "$source/src/bundle_example/backends/mujoco.py" "$payload/backends/"
python3 -c 'import os, sys; os.rename(*sys.argv[1:])' "$payload" "$output"
printf 'Prepared %s\n' "$output"
