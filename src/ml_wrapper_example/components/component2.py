from kfp import dsl

from ml_wrapper_example.constants.components import VarComponent2

# Instantiate your component configuration
var_comp2 = VarComponent2()


@dsl.container_component
def component2():
    """KFP container component for VarComponent2.

    This component runs using the Docker image and command defined in the VarComponent1 configuration. No additional
    pipeline inputs are required.
    """
    return dsl.ContainerSpec(
        image=var_comp2.image_tag(),
        command=var_comp2.run_command,
        # No 'args' needed — command is self-contained
    )
