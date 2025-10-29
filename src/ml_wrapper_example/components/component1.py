from kfp import dsl

from ml_wrapper_example.constants.components import VarComponent1

# Instantiate your component configuration
var_comp1 = VarComponent1()


@dsl.container_component
def component1():
    """KFP container component for VarComponent1.

    This component runs using the Docker image and command defined in the VarComponent1 configuration. No additional
    pipeline inputs are required.
    """
    return dsl.ContainerSpec(
        image=var_comp1.image_tag(),
        command=var_comp1.run_command,
        # No 'args' needed — command is self-contained
    )
