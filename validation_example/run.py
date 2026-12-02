"""Run a reset and a step using the installed package or a bundled backend."""

import argparse
import math
import runpy
from pathlib import Path

from bundle_example.backends.mujoco import create_task


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", type=Path)
    parser.add_argument("--backend", type=Path)
    args = parser.parse_args()
    factory = runpy.run_path(str(args.backend))["create_task"] if args.backend else create_task
    task = factory(args.model)
    assert task.reset() == 0.0
    position, reward = task.step(0.2)
    assert task.data.time > 0 and math.isfinite(position)
    assert reward == -abs(position)
    print("Hold position: reset and step passed")


if __name__ == "__main__":
    main()
