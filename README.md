# Bundle example

This example publishes a toy MuJoCo model and a Python wheel from the same
source. It shows how to build a bundle locally and use the package from a
Git checkout or a locked DreamLake entry.

## Work on the source

With Python 3.10 or later and `uv` installed:

```sh
uv venv
uv pip install -e '.[mujoco]'
.venv/bin/python -c 'from bundle_example import load_model; print(load_model().njnt)'
```

## Build and publish

```sh
./scripts/build_bundle.sh
dl bundle push dist/bundle-example --namespace dreamlake --release v1.0.1 --dry-run
```

Review the staged files. With publish access to the target namespace, use
the same command without `--dry-run`. To publish your own copy, choose a
namespace you manage and use the matching ref below.

## Use the published package

From a fresh consumer project:

```sh
dl bundle add 'dreamlake/bundle-example@v1.0.0#arm'
wheel=$(find bundles -name 'bundle_example-*.whl')
uv venv
uv pip install "./${wheel}[mujoco]"
.venv/bin/python -c 'from bundle_example import load_model; print(load_model().njnt)'
```

Track `bundles.json` and `bundles.lock.json`. Ignore `bundles/` and `.venv/`.
Use `dl bundle sync` in a fresh clone to restore the exact download.

Run the clean-consumption test from this checkout:

```sh
./scripts/check_consumption.sh 'dreamlake/bundle-example@v1.0.0#arm'
```

## Try a local change in the consumer

Build the payload in the authoring checkout. From the consumer project root,
link an existing pin to that directory with a CLI that supports `bundle link`:

```sh
ref='dreamlake/bundle-example@v1.0.0#arm'
dl bundle link "$ref" ../bundle-example/dist/bundle-example
dl bundle sync
```

The model at `bundles/dreamlake/bundle-example/v1/arm/robots/arm.xml` now points
into the local payload. A locked sync keeps the local link and the tracked pin,
so other checkouts still restore the published model. To test changes to Python
code, install the authoring checkout in editable mode using
`uv pip install -e '../bundle-example[mujoco]'` in the consumer environment.

Restore the published files when you finish:

```sh
dl bundle unlink "$ref"
```

## Layout

```text
├── src/bundle_example/     Package and authored MJCF
├── scripts/                Build and clean-consumption commands
├── dist/bundle-example/    Generated payload, ignored by Git
├── bundle.json             Bundle metadata and the arm entry
└── pyproject.toml          Python package metadata
```
