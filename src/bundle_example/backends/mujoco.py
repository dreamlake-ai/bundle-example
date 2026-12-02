"""Explicitly construct the hold-position task with MuJoCo."""

from bundle_example import load_model
from bundle_example.tasks.hold_position import HoldPosition


def create_task(model_path=None) -> HoldPosition:
    return HoldPosition(load_model(model_path))
