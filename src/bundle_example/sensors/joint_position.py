"""Read the arm's hinge position in radians."""


def read_joint_position(data) -> float:
    return float(data.joint("hinge").qpos[0])
