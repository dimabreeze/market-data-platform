.DEFAULT_GOAL := help
.PHONY: help install lint format typecheck unit test

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "} {printf "  %-12s %s\n", $$1, $$2}'

install: ## Create .venv and install locked dependencies
	uv sync

lint: ## ruff: lint + format check (no changes)
	uv run ruff check .
	uv run ruff format --check .

format: ## ruff: autofix lint issues and format the code
	uv run ruff check --fix .
	uv run ruff format .

typecheck: ## mypy --strict on ingestion/ and streaming/
	uv run mypy

unit: ## pytest
	@# pytest exits with 5 when no tests are collected. Tolerated while tests/ is empty.
	@# TODO: drop the `|| ...` once the first real test exists.
	uv run pytest || [ $$? -eq 5 ]

test: lint typecheck unit ## Everything: ruff + mypy + pytest
