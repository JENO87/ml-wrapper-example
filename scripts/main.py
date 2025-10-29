import dotenv

dotenv.load_dotenv()

from ml_orchestrator.cli import get_pipeline_commands_and_arguments, run_pipeline_command

from ml_wrapper_example.constants.pipelines import MLWrapperExamplePipelineSettings
from ml_wrapper_example.pipelines.main_pipeline import MLWrapperPipeline

if __name__ == "__main__":
    # 1. Instantiate your pipeline settings
    pipeline_settings = MLWrapperExamplePipelineSettings()

    # 2. Instantiate your MLWrapperPipeline, passing in the settings
    my_pipeline_instance = MLWrapperPipeline(pipeline_settings)

    # 3. Get the configured argument parser for the CLI
    # These parameters come from your pipeline_settings
    parser = get_pipeline_commands_and_arguments(
        description=f"CLI for managing {pipeline_settings.pipeline_display_name}",
        pipeline_name=pipeline_settings.pipeline_display_name,
        pipeline_description=pipeline_settings.pipeline_description,
        experiment_name=pipeline_settings.experiment_name,
    )

    # 4. Parse command-line arguments provided by the user
    args = parser.parse_args()

    # 5. Dispatch the command (e.g., 'submit', 'schedule') to your pipeline instance
    run_pipeline_command(my_pipeline_instance, args)
