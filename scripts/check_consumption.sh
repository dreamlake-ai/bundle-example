#!/usr/bin/env bash
set -euo pipefail

if [[ $# == 0 ]]; then
  printf 'Usage: %s PINNED_ENTRY_REF [CLI_OPTIONS...]\n' "$0" >&2
  exit 2
fi

validation="$(cd "$(dirname "$0")/../validation_example" && pwd)/run.py"
ref="$1"
shift
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
mkdir "$test_dir/added"
(
  cd "$test_dir/added"
  export DREAMLAKE_BUNDLE_CACHE="$test_dir/add-cache"
  dl bundle add "$ref" "$@"
  git init -q
  git add bundles.json bundles.lock.json
  git -c user.name='Bundle smoke test' -c user.email='bundle-smoke@example.com' commit -qm 'Record the bundle lock'
)
git clone -q --no-local "$test_dir/added" "$test_dir/restored"
cd "$test_dir/restored"
export DREAMLAKE_BUNDLE_CACHE="$test_dir/sync-cache"
dl bundle sync "$@"
wheel=$(find bundles -name 'bundle_example-*.whl')
test -n "$wheel"
uv venv --python 3.10
uv pip install --python .venv/bin/python "./${wheel}[mujoco]"
.venv/bin/python -I -c 'from bundle_example import load_model; model = load_model(); assert model.njnt == 1'
if [[ "$ref" == *"#hold-position"* ]]; then
  payload=$(dirname "$wheel")
  .venv/bin/python -I "$validation" --model "$payload/robots/arm.xml" --backend "$payload/backends/mujoco.py"
fi
printf 'Clean add, locked sync, wheel install, and MuJoCo compile passed.\n'
