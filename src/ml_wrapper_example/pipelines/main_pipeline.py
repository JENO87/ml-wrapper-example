from typing import Any, cast

from kfp import dsl
from kfp.dsl.base_component import BaseComponent
from ml_orchestrator.configs.abstractions import PipelineSettings
from ml_orchestrator.pipeline_assembly import GenericPipeline

from ml_wrapper_example.components.component1 import component1
from ml_wrapper_example.components.component2 import component2


class MLWrapperPipeline(GenericPipeline):
    def __init__(self, settings: PipelineSettings) -> None:
        super().__init__(settings)

    def _create_pipeline_job(self, **kwargs: Any) -> BaseComponent:
        """This method defines and returns the KFP pipeline function.

        GenericPipeline will then compile and submit this function.
        """

        # Define your KFP pipeline function here.
        # Use self.config to access the pipeline settings (display name, description, etc.)
        @dsl.pipeline(
            name=self.config.pipeline_display_name,
            description=self.config.pipeline_description,
            pipeline_root=self.config.pipeline_root,
        )
        def ml_wrapper_example_pipeline():
            task1 = component1()
            task2 = component2()

        return cast(BaseComponent, cast(object, ml_wrapper_example_pipeline))
