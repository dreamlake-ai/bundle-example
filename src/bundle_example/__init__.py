"""Load the toy articulated model from the installed package."""

from pathlib import Path


def load_model():
    """Compile a fresh MuJoCo model."""
    import mujoco

    model = Path(__file__).parent / "assets/arm.xml"
    return mujoco.MjModel.from_xml_path(str(model))
