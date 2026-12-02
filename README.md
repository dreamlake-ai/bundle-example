# Bundle example

Build an articulated arm and a small MuJoCo task from a Python source repo. Publish the model and wheel together so a consumer can restore the same release and run the task.

## 1. Set up the source

Clone this repo to try the example. To start your own Python bundle in a new Git repo, run `dl bundle init <slug> --root --python --namespace <namespace>` from its root.

```text
bundle-example/
├── src/
│   └── bundle_example/
│       ├── assets/arm.xml
│       ├── backends/mujoco.py
│       ├── sensors/joint_position.py
│       └── tasks/hold_position.py
├── validation_example/run.py
├── scripts/
│   ├── build_bundle.sh
│   └── check_consumption.sh
├── README.md
├── bundle.json
├── pyproject.toml
└── .gitignore
```

The arm is a robot entry. The task declares the arm and hinge sensor in `deps` and selects the MuJoCo backend. The backend declares the physics entry. Importing the package leaves task setup to the consuming app, which calls `create_task()` explicitly.

```sh
uv venv
uv pip install -e '.[mujoco]'
.venv/bin/python -I validation_example/run.py
```

## 2. Build and publish

Use CLI 0.158.0 or later. Commit the source, then run the build script from this repo. It builds a wheel from the committed checkout using `dl bundle build` and stages the runtime files at the paths declared in `bundle.json`.

```sh
./scripts/build_bundle.sh
NS=your-namespace
dl bundle check './dist/bundle-example#arm'
dl bundle check './dist/bundle-example#hold-position'
dl bundle push dist/bundle-example --namespace "$NS" --release v1.1.0 --dry-run
```

```text
dist/bundle-example/
├── backends/mujoco.py
├── robots/arm.xml
├── bundle_example-0.2.0-py3-none-any.whl
├── README.md
└── bundle.json
```

Keep `dist/` out of Git. Review the dry run, then publish with the same arguments and replace `--dry-run` with `-m 'Add the hold-position task'`. Use your own namespace and an unused release tag.

## 3. Add and run the release

From a fresh consumer project, add the exact task release you published in step 2. The task pull includes the arm, sensor, backend, and wheel.

```sh
ref="$NS/bundle-example@v1.1.0#hold-position:mujoco"
dl bundle add "$ref"
wheel=$(find bundles -name 'bundle_example-*.whl')
uv venv
uv pip install "./${wheel}[mujoco]"
payload=$(dirname "$wheel")
.venv/bin/python -I ../bundle-example/validation_example/run.py \
  --model "$payload/robots/arm.xml" --backend "$payload/backends/mujoco.py"
```

```text
consumer/
├── bundles/<namespace>/bundle-example/v<snapshot>/hold-position/mujoco/
│   ├── backends/mujoco.py
│   ├── robots/arm.xml
│   ├── bundle_example-0.2.0-py3-none-any.whl
│   └── bundle.json
├── .venv/
├── bundles.json
└── bundles.lock.json
```

Commit the manifest and lockfile. Ignore the downloaded bundle directory and virtual environment. Use `dl bundle sync` to restore the files in another checkout. From the authoring repo, run `./scripts/check_consumption.sh "$ref"` to exercise add, locked sync, wheel install, and a task step in fresh environments.

To try the already published arm on its own, add `dreamlake/bundle-example@v1.0.0#arm`.

## Try source changes in a consumer

Use an editable install to test Python imports. If your app opens a model through the bundle path, build the authoring payload, then link the existing pin from the consumer project:

```sh
dl bundle link "$ref" ../bundle-example/dist/bundle-example
dl bundle sync
uv pip install -e '../bundle-example[mujoco]'
```

The consumer keeps the saved pin. Run `dl bundle unlink "$ref"` to restore the published files, then install the published wheel again to restore the published Python code.
