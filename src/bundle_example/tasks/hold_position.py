"""A one-hinge task with position observations and a torque action."""

from bundle_example.sensors.joint_position import read_joint_position


class HoldPosition:
    def __init__(self, model):
        import mujoco

        self.model = model
        self.data = mujoco.MjData(model)

    def reset(self) -> float:
        import mujoco

        mujoco.mj_resetData(self.model, self.data)
        return read_joint_position(self.data)

    def step(self, torque: float) -> tuple[float, float]:
        import mujoco

        self.data.ctrl[0] = torque
        mujoco.mj_step(self.model, self.data)
        position = read_joint_position(self.data)
        return position, -abs(position)
