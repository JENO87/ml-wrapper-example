# Enforce bash shell for cross-platform compatibility
SHELL := /bin/bash
.RECIPEPREFIX = >
.PHONY: help install-uv venv activate sync install test lint format-check type-check scan-deps build-package export pre-commit clean editable-install ci show-project-structure install-trivy update-deps tag

# Variables
SRC = src
PROJECT_NAME = ml-wrapper-example
VENV = .venv
PYTHON = $(VENV)/bin/python

# ==============================================================================
# HELP
# ==============================================================================

help: ## Shows this help message
> @grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-20s %s\n", $$1, $$2}'

# ==============================================================================
# DEVELOPMENT LIFECYCLE
# ==============================================================================

install: editable-install ## Install project and all development dependencies
> @uv run pre-commit install
> @uv run pre-commit autoupdate

e-install: venv ## Install project in editable mode with dev/test extras
> @uv pip install -e .

sync: ## Sync dependencies
> @uv sync --all-extras

update-deps: ## Update all dependencies to their latest versions
> uv cache clean
> uv pip compile pyproject.toml -o requirements.txt --upgrade
> uv sync --all-extras

test: ## Run all tests with pytest
> uv run pytest --cov --junitxml=report.xml

lint: ## Check for linting errors with ruff and pylint
> uv run ruff check . --fix
> uv run mypy .
> uv run pylint src/
> uv run pylint scripts/

format-check: ## Check formatting with ruff
> uv run pre-commit run ruff-format --all-files
> uv run ruff format --diff .

type-check: ## Check type hints with mypy
> uv run mypy .

pre-commit: ## Run all pre-commit hooks on all files
> @uv run pre-commit install
> @uv run pre-commit autoupdate
> @uv run pre-commit run --all-files --hook-stage manual

# ==============================================================================
# BUILD & UTILITIES
# ==============================================================================

build-package: ## Build the python wheel and source distribution
> uv build

tag: ## Create a git tag with the project version
> @VERSION=$$(grep "version =" pyproject.toml | head -n 1 | cut -d '"' -f 2); \
> echo "Creating tag v$${VERSION}"; \
> git tag -a "v$${VERSION}" -m "Release v$${VERSION}"


export: ## Export dependencies to requirements.txt
> uv pip compile pyproject.toml -o requirements.txt

scan-deps: export ## Scan exported dependencies for vulnerabilities
> trivy fs --format json --output trivy-report.json requirements.txt

clean: ## Remove all build artifacts and temporary files
> rm -rf dist *.egg-info .pytest_cache .mypy_cache .venv

build: ## Build docker images
    docker build -f Dockerfile.base -t ml-wrapper-base:test .
    docker build -f Dockerfile.component1 -t ml-wrapper-component1:test .
    docker build -f Dockerfile.component2 -t ml-wrapper-component2:test .

build-docker-image: ## Build the main docker image
> docker build -t ml-wrapper-example:${DOCKER_TAG} .

tag-docker-image: ## Tag the docker image
> docker tag ml-wrapper-example:${DOCKER_TAG} ghcr.io/JensNorell/ml-wrapper-example:${DOCKER_TAG}

push-docker-image: ## Push the docker image to ghcr.io
> docker push ghcr.io/JensNorell/ml-wrapper-example:${DOCKER_TAG}

clean-docker-image: ## Clean the docker image
> docker rmi ml-wrapper-example:${DOCKER_TAG} ghcr.io/JensNorell/ml-wrapper-example:${DOCKER_TAG} || true

# ==============================================================================
# CI/CD
# ==============================================================================

ci: ## Run the CI workflow
> gh workflow run ci.yml --field branch=$$(git rev-parse --abbrev-ref HEAD)

pr-quality: ## Create a pull request to the quality branch
> @if [ "$$(git rev-parse --abbrev-ref HEAD)" != "development" ]; then echo "Error: Must be on development branch"; exit 1; fi; ./gh pr create --base quality --title 'Test in quality' --body 'Pull request to quality'

pr-main: ## Create a pull request to the main branch
> @if [ "$$(git rev-parse --abbrev-ref HEAD)" != "quality" ]; then echo "Error: Must be on quality branch"; exit 1; fi; ./gh pr create --base main --title 'Deploy to main' --body 'Pull request to main'

notify: ## Notify about workflow status
> gh issue comment 1 --body "Workflow ${STATUS} for commit ${GITHUB_SHA}. Check details at ${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}"

# ==============================================================================
# INTERNAL TARGETS
# ==============================================================================

install-gh: ## Install gh cli
> curl -L https://github.com/cli/cli/releases/download/v2.81.0/gh_2.81.0_windows_amd64.zip -o gh.zip
> unzip -o gh.zip
> mv gh_2.81.0_windows_amd64/bin/gh.exe ./gh.exe
> rm -f gh.zip
> rm -rf gh_2.81.0_windows_amd64

install-uv: ## Install uv if it's not already present
> command -v uv >/dev/null 2>&1 || pip install uv

venv: install-uv ## Create a virtual environment if it doesn't exist
> test -d $(VENV) || uv venv $(VENV)

activate: ## Activate the virtual environment
> @echo "To activate the virtual environment, run: source $(VENV)/bin/activate"

# ==============================================================================
# SCRIPTS
# ==============================================================================

setup-branch-protection: ## Setup branch protection
> @PYTHONPATH=$(SRC) uv run python -m scripts/setup_branch_protection.py

mock_script: ## Run the mock script
> @uv run python -m scripts/mock_script.py
