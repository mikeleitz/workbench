# Makefile templates

Copy the closest template, then delete targets that do not apply. Prefer the
self-documenting help block from the skeleton in `SKILL.md`.

Writing style: no em dashes, no en dashes in help strings.

An empty initialized git repo starts at section 0. Do not also paste section 8
into that Makefile.

---

## 0) Empty initialized git repo (jf release)

Use this when `git rev-parse --is-inside-work-tree` succeeds and the root has
no Makefile. Add it before other product work. Then add real stack targets
from later sections. Do not add `build` or `test` stubs that `exit 1`.

`make release` writes version files only. It does not commit, tag, or push.
Do not also add section 8 (`make commit`, tagging `make release`).

The contract is this section. It owns what the files contain and which
publish level the help text names.

| File                 | Role                                                      |
|----------------------|-----------------------------------------------------------|
| `Makefile`           | `help` (default), `check`, and `release`                  |
| `scripts/release.sh` | Validate `RELEASE_VERSION` and write root `VERSION`       |
| `VERSION`            | `0.0.0` until jf or a human supplies the next version     |
| `AGENTS.md`          | Same `jf git commit -r <level>` as the help footer        |
| `README.md`          | Same `jf git commit -r <level>` as the help footer        |
| `docs/northstar.md`  | Northstar. Name-level when that is all you know.          |
| `CHANGELOG.md`       | Keep a Changelog entry for this setup                     |
| `changelog.jsonl`    | One JSON line for the same entry                          |

`<level>` is `patch`, `minor`, or `major`. All three call `make release`.
Pick one level and use that exact command in the help footer, `AGENTS.md`,
`README.md`, and the three `make check` greps.

1. Use the level the human names.
2. Otherwise use the level sibling repos in the same parent already document. easy-easy documents `patch`, as an example.
3. Otherwise use `minor`.

The sample below uses `minor`. Replace that word in the help footer and in
the three greps when the chosen level is not `minor`. Do not document one
level and grep for another.

When `VERSION` is `0.0.0` and the repo has no tags, jf starts from `v0.0.0`.
The first release prepares `0.0.1` for `patch`, `0.1.0` for `minor`, or
`1.0.0` for `major`. Say that in `README.md`. Tell the human to tag the
current version first only when `VERSION` is already ahead of `v0.0.0`. Do
not create that tag unless a human asks.

Do not add `mise.toml` only to satisfy this Makefile. Do not add empty
`service/`, `ui/`, or `website/` directories. An empty tree with no source
is not an application yet.

Write `docs/northstar.md` in this pass, after the Makefile. The title is
`# Northstar`. These headings stay, in this order: Vision, Purpose,
Boundaries, Problem, Use cases. Take Vision, Purpose, and Boundaries from
the human or from docs the repo already states. When the only signal is the
repo name, write those three from the name. Do not invent how this repo
plugs into other products. Problem and Use cases stay `None.` Say in the
reply that the edges are thin.

```markdown
# Northstar

## Vision

One or two sentences on where the repo is going.

## Purpose

What the repo is for.

## Boundaries

What belongs here, and what stays outside it.

## Problem

None.

## Use cases

None.
```

This setup is a user-asked change. Add a Keep a Changelog bullet and one
`changelog.jsonl` object. Do not put token integers in `AGENTS.md`.

`release` must use `export RELEASE_VERSION := $(value VERSION)` so a missing
`VERSION` is empty. Do not run `jf git commit -r` unless a human asked to
release or push.

```makefile
# <project>: <one-line purpose>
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
```

`scripts/release.sh`:

```sh
#!/bin/sh
# Prepare version metadata only. Git and publication belong to jf.
set -eu
cd "$(dirname "$0")/.."
version=${RELEASE_VERSION-}
case "$version" in
    *[!0-9.]*|'')
        echo 'ERROR: supply a stable version: make release VERSION=X.Y.Z (digits and dots only)' >&2
        exit 1
        ;;
esac
if ! printf '%s\n' "$version" | LC_ALL=C grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'; then
    echo 'ERROR: supply a stable version: make release VERSION=X.Y.Z (no v prefix or leading zeroes)' >&2
    exit 1
fi
test -f VERSION || { echo 'ERROR: missing VERSION' >&2; exit 1; }
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT HUP INT TERM
printf '%s\n' "$version" > "$scratch/VERSION"
if ! cmp -s "$scratch/VERSION" VERSION; then
    temp=$(mktemp VERSION.XXXXXX)
    if ! cat "$scratch/VERSION" > "$temp" || ! chmod 644 "$temp" || ! mv "$temp" VERSION; then
        rm -f "$temp"
        echo 'ERROR: version preparation failed. Fix the filesystem error and rerun.' >&2
        exit 1
    fi
fi
printf 'Prepared version %s. No commit, tag, build, or publication performed.\n' "$version"
```

`VERSION` file:

```text
0.0.0
```

Create `AGENTS.md` and `README.md` if they are missing. Each needs the same
`jf git commit -r <level>` the help footer uses, plus one sentence:
`make release` writes `VERSION` only. It does not commit, tag, or push.
Do not fill a product README just to satisfy the grep. Also write
`docs/northstar.md` and the changelog pair, as specified above.

Verify without calling jf:

```sh
make
make help
make check
make release
make release VERSION=01.0.0
make release VERSION=0.0.0
```

The bare `make release` and the malformed version must fail and leave `VERSION`
unchanged. The last command is idempotent.

For a dirty-tree check, copy a file aside, add a line, run `make release` with
a valid version, and confirm the extra line survived. Copy the file back, then
set `VERSION` back with `make release` and the starting version. Do not
`git checkout` a file this pass created or filled. On an empty repo, `HEAD`
may hold an empty `README`.

An existing application is not this empty case. Keep its current version in
`VERSION`. With no git tags, the first `jf git commit -r patch` prepares
`0.0.1`, because jf starts from `v0.0.0`. Tag the current version first when
the next patch should continue from it. Do not create that tag unless a human
asks. An image repo also updates Dockerfile version arguments and the build
file that reads `VERSION`. Section 0 still writes root `VERSION` only until
that later work.

---

## 1) Go binary + optional Compose

```makefile
# myapp: short description
#
# Quick start:
#   make help
#   make check
#   make build
#   make docker-build

BINARY  ?= myapp
COMPOSE ?= docker compose -f compose.yml

.DEFAULT_GOAL := help

.PHONY: help build test fmt fmt-check vet check tidy clean run env \
	docker-build docker-up docker-down docker-logs docker-ps docker-run-once

##@ General

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} \
		/^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "Env:"
	@echo "  BINARY   local binary name (default: $(BINARY))"
	@echo "  COMPOSE  compose command (default: docker compose -f compose.yml)"
	@echo ""

##@ Go (local)

build: ## Build the binary
	@echo "==> Building $(BINARY)..."
	go build -o $(BINARY) .
	@echo "==> Done: ./$(BINARY)"

test: ## Run all tests
	go test ./...

fmt: ## Format with gofmt (writes files)
	gofmt -w .

fmt-check: ## Fail if gofmt would change anything
	@out=$$(gofmt -l .); \
	if [ -n "$$out" ]; then \
		echo "gofmt needed on:"; \
		echo "$$out"; \
		exit 1; \
	fi
	@echo "==> gofmt clean"

vet: ## Run go vet
	go vet ./...

check: fmt-check vet test ## Full local gate: gofmt clean + vet + test
	@echo "==> check passed"

tidy: ## go mod tidy
	go mod tidy

clean: ## Remove local build artifacts
	rm -f $(BINARY)

run: ## Run the local binary
	./$(BINARY)

##@ Config

env: ## Create .env from .env.dist if missing
	@if [ -f .env ]; then \
		echo "==> .env already exists"; \
	else \
		cp .env.dist .env; \
		echo "==> Created .env from .env.dist. Edit credentials before running."; \
	fi

##@ Docker / Compose

docker-build: ## Build the Docker image via compose
	$(COMPOSE) build

docker-up: ## Start services detached
	$(COMPOSE) up -d

docker-down: ## Stop services
	$(COMPOSE) down

docker-logs: ## Follow logs
	$(COMPOSE) logs -f

docker-ps: ## Show service status
	$(COMPOSE) ps

docker-run-once: ## One-shot run (override env as needed)
	$(COMPOSE) run --rm -e RUN_ONCE=true SERVICE_NAME
```

Replace `SERVICE_NAME`, compose file name, and gate tools as needed.

---

## 1b) Coolify deployment repo (compose + env only)

**Direction for all ops stacks.** No application source. Coolify owns prod
deploy and backup schedule. Make + scripts are the operator surface.

Example: a compose-only repo for an upstream app such as Gitea, including
cold backup. The template below is the pattern. Host names stay examples.

```makefile
# <stack>: Coolify deployment (Compose)
#
# Quick start:
#   make help
#   make env
#   make up
#   make backup          # cold: scripts/cold-backup.sh (when applicable)
#
# Production: Coolify deploys compose; Coolify cron runs cold-backup.sh
#
# Prerequisites:
#   - Docker + Compose
#   - .env from .env.example (make env)

COMPOSE ?= docker compose -f docker-compose.yaml
COLD_BACKUP ?= ./scripts/cold-backup.sh

.DEFAULT_GOAL := help

.PHONY: help env up down pull ps logs restart config backup backup-hot commit release

##@ General

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} \
		/^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "Git (args after the target):"
	@echo "  make commit fix the thing     git add -A && commit && push"
	@echo "  make release v1.2.3           annotated tag + push tags (clean tree)"
	@echo ""
	@echo "Env:"
	@echo "  COMPOSE              compose command"
	@echo "  APP_STOP_TIMEOUT     seconds to wait when stopping the app"
	@echo "  MSG / VERSION        git helpers"
	@echo ""

##@ Config

env: ## Create .env from .env.example if missing
	@if [ -f .env ]; then \
		echo "==> .env already exists"; \
	else \
		cp .env.example .env; \
		echo "==> Created .env from .env.example. Fill in secrets before make up."; \
	fi

config: ## Validate compose file and print resolved config
	$(COMPOSE) config

##@ Stack

up: env ## Start stack detached
	@echo "==> Starting stack..."
	$(COMPOSE) up -d
	@echo "==> Done. Logs: make logs   Status: make ps"

down: ## Stop stack (keeps volumes)
	$(COMPOSE) down

pull: ## Pull images
	$(COMPOSE) pull

ps: ## Service status
	$(COMPOSE) ps

logs: ## Follow logs
	$(COMPOSE) logs -f

restart: ## Restart containers
	$(COMPOSE) restart

##@ Backup (cold consistent when app writes DB + files)

backup: env ## Cold backup: stop app, S3 dump, start app (scripts/cold-backup.sh)
	@test -x "$(COLD_BACKUP)" || chmod +x "$(COLD_BACKUP)"
	COMPOSE="$(COMPOSE)" "$(COLD_BACKUP)"

backup-hot: env ## Backup while app still runs (weaker; not for prod schedule)
	$(COMPOSE) --profile backup run --rm backup-to-s3

##@ Git (optional; versions stack config, not container images)

# ... paste Git section from §8 below (commit / release) ...
```

**`scripts/cold-backup.sh` responsibilities:**

1. `up -d` DB service if needed  
2. `trap` → always start app on EXIT (preserve backup exit code)  
3. `stop` app only (timeout env)  
4. `compose --profile backup run --rm backup-to-s3`  
5. Exit non-zero if backup failed  

**Compose service `backup-to-s3`:** profile `backup`, `restart: no`, `RUN_ONCE=true`,
`APPLICATION_NAME=…`, depends on DB health only, data volume `:ro`, staging volume.

**Coolify:** scheduled task `sh scripts/cold-backup.sh` in the app workdir.

Rules for this class:

- Do **not** add `build`, `test`, `fmt`, `docker-build` without real source/Dockerfile.
- `down` must not use `-v` by default.
- `.gitignore` must include `.env`.
- Match real compose filename and service names from YAML.
- Sibling deploy repos (the app, CI, a registry) stay compose-only and use this target set.
- Prefer service name **`backup-to-s3`**, not ad-hoc names.

---

## 2) Static site (copy-only)

Example: a static site with no Node. CSS and JS live in the HTML.

```makefile
# website: static landing page
#
# Quick start:
#   make help
#   make preview
#
# Prerequisites:
#   - Docker + Compose (preview only)

.DEFAULT_GOAL := help

PREVIEW_PORT := $(if $(strip $(WEBSITE_PREVIEW_PORT)),$(WEBSITE_PREVIEW_PORT),9080)
COMPOSE_PREVIEW := docker compose -f docker-compose.preview.yaml

.PHONY: help build clean preview preview-stop preview-clean

##@ General

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} \
		/^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "Env:"
	@echo "  WEBSITE_PREVIEW_PORT  override port (default 9080)"
	@echo ""

##@ Site

build: ## Production static site into build/
	@echo "==> Building static site -> build/"
	rm -rf build
	mkdir -p build/images build/icons
	cp index.html robots.txt sitemap.xml llms.txt manifest.json favicon.ico build/
	cp -R images/. build/images/
	cp -R icons/. build/icons/
	@echo "==> Done. Output: build/"

clean: ## Remove build/
	rm -rf build

##@ Preview

preview: build ## Build and serve locally
	@echo "==> Preview -> http://localhost:$(PREVIEW_PORT)"
	WEBSITE_PREVIEW_PORT=$(PREVIEW_PORT) $(COMPOSE_PREVIEW) up --pull missing -d --remove-orphans

preview-stop: ## Stop preview container
	WEBSITE_PREVIEW_PORT=$(PREVIEW_PORT) $(COMPOSE_PREVIEW) down --remove-orphans

preview-clean: preview-stop clean ## Stop preview and remove build/
```

Add `install` / `css` / `css-dev` only when a real npm or Sass pipeline exists.

---

## 3) Gradle module wrapper (adapter-style)

```makefile
# app: thin wrappers around Gradle module

ADAPTER_DIR := service
GRADLEW     := ./gradlew

.DEFAULT_GOAL := help

.PHONY: help build build-native clean test quarkusDev publish-lib

##@ General

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} \
		/^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)

##@ Build

build: ## JVM build (fast, default)
	cd $(ADAPTER_DIR) && $(GRADLEW) build

build-native: ## Native image (slow; needs Mandrel/Graal)
	@echo "==> NATIVE BUILD (slow)..."
	cd $(ADAPTER_DIR) && $(GRADLEW) build -Pquarkus-build-helper-plugin.configure.buildType=native

clean: ## Clean Gradle outputs
	cd $(ADAPTER_DIR) && $(GRADLEW) clean

test: ## Run tests
	cd $(ADAPTER_DIR) && $(GRADLEW) test

quarkusDev: ## Quarkus dev mode
	cd $(ADAPTER_DIR) && $(GRADLEW) quarkusDev

publish-lib: ## Publish the shared library to mavenLocal
	$(GRADLEW) :shared:publishToMavenLocal
```

---

## 4) Multi-service dev stack

```makefile
##@ Development

dev-up: ## Start core dev stack
	@echo "==> Starting dev stack..."
	@bash -c 'source dev.env && docker compose -f docker-compose-dev.yaml up --build -d'
	@echo "==> Done. Use make logs or make status."

full-up: ## Start full stack (includes optional profiles)
	@bash -c 'source dev.env && docker compose -f docker-compose-dev.yaml --profile full up --build -d'

##@ Verification

verify: ## Full dev verification script
	@./verify.sh --full

##@ Utilities

clean: ## Stop containers and clean builds
	@docker compose -f docker-compose-dev.yaml down --remove-orphans || true
	@./gradlew clean || true

logs: ## Tail core service logs
	@bash -c 'source dev.env 2>/dev/null; docker compose -f docker-compose-dev.yaml logs -f'

status: ## Show compose ps + health curls
	@bash -c 'source dev.env 2>/dev/null; docker compose -f docker-compose-dev.yaml ps'
```

Pattern notes:

- Source env files inside the recipe so humans need not remember `source dev.env`.
- Profiles: document what bare `up` includes vs `--profile full`.
- Keep expensive native/prod smoke on a separate target.

---

## 5) Aliases and optional tools

```makefile
# Keep old docs working
verify: check ## Alias for check

# Optional binary: skip cleanly if missing
lint: ## Run golangci-lint if installed
	@command -v golangci-lint >/dev/null || { echo "golangci-lint not installed"; exit 1; }
	golangci-lint run
```

Prefer failing with a clear message over silently skipping a gate.

---

## 6) Variable patterns that age well

```makefile
# Override-friendly
BINARY ?= myapp
COMPOSE ?= docker compose -f compose.yml

# Empty env must not win over default (strip check)
PORT := $(if $(strip $(MY_PORT)),$(MY_PORT),8080)

# Tool discovery with fallback
GO ?= go
NPM ?= npm
```

---

## 7) Quiet vs verbose

```makefile
# Default quiet status, show tools when VERBOSE=1
ifeq ($(VERBOSE),1)
  Q :=
else
  Q := @
endif

build:
	$(Q)echo "==> Building..."
	$(Q)$(GO) build -o $(BINARY) .
```

Use sparingly; most project Makefiles stay simpler with plain `@echo` + visible commands.

---

## 8) Git: commit + release (Woodpecker-friendly)

Legacy section. Use when the repo already versions stack config or image tags
from Make. An empty initialized git repo uses section 0 instead. Do not put
this `release` recipe and the jf `release` recipe in the same Makefile.

Optional section. Use when the user wants a short loop: commit-all-and-push, then
annotated SemVer tags that CI turns into image tags.

Reference: [database-s3-backup](https://github.com/mikeleitz/database-s3-backup).

Add `commit` and `release` to `.PHONY`. Extend help with a **Git (args after the
target)** footer. Place the `MAKECMDGOALS` capture **before** the recipes (or
anywhere at parse time; top of Git section is fine).

```makefile
##@ Git

# Trailing words: make commit fix the bug / make release v1.2.3
# Also: make commit MSG="..." / make release VERSION=v1.2.3
COMMIT_MSG :=
RELEASE_VER :=
ifeq ($(firstword $(MAKECMDGOALS)),commit)
  COMMIT_MSG := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  $(foreach g,$(COMMIT_MSG),$(eval $(g):;@:))
endif
ifeq ($(firstword $(MAKECMDGOALS)),release)
  RELEASE_VER := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  $(foreach g,$(RELEASE_VER),$(eval $(g):;@:))
endif

commit: ## git add -A && commit && push (make commit <message>)
	@msg="$(MSG)"; \
	if [ -z "$$msg" ]; then msg="$(strip $(COMMIT_MSG))"; fi; \
	if [ -z "$$msg" ]; then \
		echo "Usage: make commit <message>"; \
		echo "   or: make commit MSG=\"your message\""; \
		exit 1; \
	fi; \
	echo "==> git add -A"; \
	git add -A; \
	if git diff --cached --quiet; then \
		echo "ERROR: nothing to commit (working tree has no staged changes after add)"; \
		exit 1; \
	fi; \
	echo "==> git commit -m \"$$msg\""; \
	git commit -m "$$msg"; \
	echo "==> git push"; \
	git push; \
	echo "==> Done"

release: ## Annotated tag + push (make release vX.Y.Z; requires clean tree)
	@ver="$(VERSION)"; \
	if [ -z "$$ver" ]; then ver="$(strip $(RELEASE_VER))"; fi; \
	if [ -z "$$ver" ]; then \
		echo "Usage: make release <version>"; \
		echo "   or: make release VERSION=v1.2.3"; \
		exit 1; \
	fi; \
	case "$$ver" in v*) ;; *) ver="v$$ver" ;; esac; \
	if ! echo "$$ver" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.-]+)?$$'; then \
		echo "ERROR: version must look like v1.2.3 or v1.2.3-rc.1 (got $$ver)"; \
		exit 1; \
	fi; \
	if [ -n "$$(git status --porcelain)" ]; then \
		echo "ERROR: uncommitted changes present; commit or stash first:"; \
		git status --short; \
		exit 1; \
	fi; \
	if git rev-parse "$$ver" >/dev/null 2>&1; then \
		echo "ERROR: tag $$ver already exists"; \
		exit 1; \
	fi; \
	echo "==> git tag -a $$ver -m $$ver"; \
	git tag -a "$$ver" -m "$$ver"; \
	echo "==> git push origin $$ver"; \
	git push origin "$$ver"; \
	echo "==> Released $$ver"
```

Help footer (inside `help:` after awk):

```makefile
	@echo "Git (args after the target):"
	@echo "  make commit fix the thing     git add -A && commit && push"
	@echo "  make commit MSG=\"fix thing\"  same, quoted message"
	@echo "  make release v1.2.3           annotated tag + push tags (clean tree)"
	@echo "  make release 1.2.3            same (v prefix added if missing)"
	@echo ""
	@echo "Env:"
	@echo "  MSG       commit message (alternative to trailing words)"
	@echo "  VERSION   release tag (alternative to trailing words)"
```

**Legacy release loop with Woodpecker `auto_tag`.** A jf Makefile uses the version-file pipeline in the woodpecker skill instead.

```text
make check
make commit ready for 1.2.3
make release v1.2.3
# CI tag event publishes image tags 1.2.3, 1.2, 1 (v stripped) + rolling + SHA
```

Do not hardcode the next version in the Makefile. Do not run these targets in
agent sessions unless the user asked to push.