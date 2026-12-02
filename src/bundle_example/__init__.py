"""Load the toy articulated model from the installed package."""

from pathlib import Path


def load_model(model_path: str | Path | None = None):
    """Compile a fresh MuJoCo model."""
    import mujoco

    model = model_path if model_path is not None else Path(__file__).parent / "assets/arm.xml"
    return mujoco.MjModel.from_xml_path(str(model))
