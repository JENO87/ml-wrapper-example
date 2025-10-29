from dataclasses import dataclass, field
from pathlib import Path

from ml_orchestrator.configs.abstractions import BaseVarTemplateComponent, TaskSettings, VarTemplateComponent


@dataclass(frozen=True)
class BaseComponentVars(BaseVarTemplateComponent):
    registry: str = None

    source_repo_url: str = "https://raw.githubusercontent.com/JENO87/mock-script-repo/main/"
    source_package_spec: str = None

    base_image: str = "ml-wrapper-base:test"


@dataclass(frozen=True)
class VarComponent1(BaseComponentVars, VarTemplateComponent):
    component_name: str = "component1"
    script_path: str = "scripts/script1.py"
    run_command: list[str] = field(default_factory=list)

    def __post_init__(self) -> None:
        # Call the parent's __post_init__ first to ensure its validations and setup run
        super().__post_init__()
        script_name = Path(self.script_path).name
        object.__setattr__(self, "run_command", ["python", f"/scripts/{script_name}"])

    @dataclass(frozen=True)
    class Component1TaskSettings(TaskSettings):
        display_name: str = "First component!"
        cpu_limit: str = "1"
        memory_limit: str = "4G"
        enable_caching: bool = True


@dataclass(frozen=True)
class VarComponent2(BaseComponentVars, VarTemplateComponent):
    component_name: str = "component2"
    script_path: str = "scripts/script2.py"
    run_command: list[str] = field(default_factory=list)

    def __post_init__(self) -> None:
        # Call the parent's __post_init__ first to ensure its validations and setup run
        super().__post_init__()
        object.__setattr__(self, "run_command", ["python", f"{Path(self.script_path)}"])
