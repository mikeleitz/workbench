# workbench: public shelf of scripts, agent skills, and ship patterns
#
# Quick start:
#   make help
#   make check
#   make release VERSION=X.Y.Z
#
# Prerequisites:
#   - GNU Make
#   - a POSIX shell

.DEFAULT_GOAL := help

.PHONY: help check release

##@ General

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} \
		/^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "Env:"
	@echo "  VERSION    required for make release (stable X.Y.Z, no v prefix)"
	@echo ""
	@echo "  make release VERSION=X.Y.Z    prepare VERSION (no commit, tag, or push)"
	@echo "  jf git commit -r minor        bump, commit, tag, push (message on stdin)"
	@echo ""

##@ Release

release: export RELEASE_VERSION := $(value VERSION)
release: ## Prepare VERSION=X.Y.Z for jf (no commit, tag, or push)
	@sh scripts/release.sh

##@ Develop

check: ## Confirm the jf release contract
	@test -f VERSION || { echo "ERROR: missing VERSION"; exit 1; }
	@test -f scripts/release.sh || { echo "ERROR: missing scripts/release.sh"; exit 1; }
	@grep -q 'jf git commit -r minor' AGENTS.md
	@grep -q 'jf git commit -r minor' README.md
	@grep -q 'jf git commit -r minor' Makefile
	@grep -E -q '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$$' VERSION
	@if grep -E -q 'git (commit|tag|push)' scripts/release.sh; then \
		echo "ERROR: scripts/release.sh must not commit, tag, or push"; \
		exit 1; \
	fi
	@echo "==> check passed"
