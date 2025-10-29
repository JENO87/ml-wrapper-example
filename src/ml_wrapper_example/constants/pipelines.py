from ml_orchestrator.configs.abstractions import PipelineSettings


class MLWrapperExamplePipelineSettings(PipelineSettings):
    @property
    def pipeline_display_name(self) -> str:
        """The user-facing name of the pipeline in Vertex AI."""
        return "ML Wrapper Example Pipeline"

    @property
    def pipeline_description(self) -> str:
        """A brief description of the pipeline."""
        return "This pipeline processes data and trains a model."

    @property
    def pipeline_root(self) -> str:
        """GCS path for pipeline artifacts (e.g., 'gs://my-bucket/pipelines')."""
        return "gs://your-gcs-bucket-name/pipelines"

    @property
    def experiment_name(self) -> str:
        """The name of the Vertex AI experiment to group runs under."""
        return "ml-wrapper-example-experiment"
