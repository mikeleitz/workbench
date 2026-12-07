---
name: create-makefile
description: >
  Author or update a project Makefile with self-documenting help (bare `make`
  lists all targets), consistent target names, and stack-appropriate wrappers
  for Go, Node/static, Gradle/Quarkus, Docker Compose, hybrid repos, Coolify
  deployment repos (compose + env only, no app source), and release wiring.
  New and empty git repos get a jf `make release` that writes version files
  only, so `jf git commit -r patch`, `minor`, or `major` can run. The level
  is in templates section 0. Legacy `make commit` / tagging
  `make release` stay for repos that already publish that way (Coolify config,
  Woodpecker image tags). Captures first principles, heuristics, Make language
  rules, anti-patterns, and templates. Use when the user wants a Makefile,
  make targets, `make help`, bare-make options list, an empty initialized git
  repo, `jf git commit -r patch`, `jf git commit -r minor`, make commit/release, Coolify deploy compose
  repo, a compose-only deploy stack, align sibling Makefiles, or runs
  /create-makefile. When make preview serves an app that has user accounts,
  add a preview-only sign-in selector for the relevant test users.
metadata:
  short-description: "Author self-documenting Makefiles"
---

# /create-makefile: Author a project Makefile

You are writing a **human-facing command surface** for a repo. The Makefile is
the memorable entrypoint. Raw toolchains (`go test`, `npm run …`, `gradlew`,
`docker compose …`) stay available underneath, but agents and humans should
prefer `make <target>`.

A product suite may keep its own preview-port list. This skill does not
include one. Use the shared names in this file, and give each app a
non-colliding default port.

**CI / image tags:** keep `make release` and Woodpecker on the same model.
A jf target writes version files, and CI reads that committed version.
A legacy tagging target matches `auto_tag` on the git tag. Full pipeline rules:
`skills/woodpecker`.

**Toolchain versions:** if the repo uses Go, Java, Node, Python, or another
mise-versionable tool, pin it with `mise.toml` (`skills/mise`).
`make check` should run in a mise-activated shell; Woodpecker wraps it with
`mise exec`.

**Coolify deployment repos** (compose + env, no application source) are a
first-class playbook below. This is the **direction all ops/stack deploy
projects should head**: root `Makefile` + Coolify-owned prod schedule, optional
`scripts/cold-backup.sh` for consistent app+data backups.

Example shape: a compose-only repo for an upstream app (Gitea is a good
stand-in), plus sibling repos for CI and a registry. The pattern is in
`references/templates.md` section 1b. Do not copy a live host, DNS name, or
proxy map into the public Makefile.

**Writing style:** no em dashes, no en dashes, no decorative ` - ` pauses in
help text or comments meant as prose.

**Empty initialized git repo:** if `git rev-parse --is-inside-work-tree`
succeeds and the root has no `Makefile`, add the jf release surface before
other work. Copy `references/templates.md` section 0. That section is the
contract. It picks one publish level (`patch`, `minor`, or `major`) for the
help footer, `AGENTS.md`, `README.md`, and `make check`. It also writes
`docs/northstar.md` and the changelog pair. `make release VERSION=X.Y.Z`
writes `VERSION` only. It does not commit, tag, push, or publish. It must
succeed on a dirty tree. Missing or invalid `VERSION` fails and leaves files
unchanged. Do not run `jf git commit -r` unless a human asked to release or
push.

**Application repos** use `service/`, `ui/`, and `website/` for the parts they have. Each one is its own image, in one repo and one compose file. Every compose service sets `pull_policy: always`. Who builds the images is `patterns/app-layout.md`.

---

## Procedure

1. **Classify the repo** before writing:
   - **Empty initialized git repo:** git works, no Makefile yet. Start from
     templates section 0 (`help`, `check`, `release` that writes `VERSION`
     only). Use the publish level in that section. Then add real stack
     targets. Do not ship `exit 1` stubs. Do not add empty `service/`, `ui/`,
     or `website/` directories.
   - **App / library:** has source + build tool (`go.mod`, `package.json`, Gradle, …)
   - **Hybrid:** source + Dockerfile + compose
   - **Application:** source lives in `service/`, `ui/`, and `website/` for the parts it has. Each one is its own image. One compose file. Image builder: `patterns/app-layout.md`.
   - **Coolify deployment repo:** almost only `docker-compose*.yaml`, `.env.example`,
     README; **no** app source to compile. Coolify (or a host) runs the compose.
     Do **not** invent `build` / `test` / `fmt` for these.

2. **Survey the repo:**
   - Language/build tool if any
   - Compose files and **service names** / **profiles** (e.g. `backup`)
   - `pull_policy: always` on every compose service
   - Env sample (`.env.example`, `.env.dist`)
   - Traefik labels / external networks (Coolify often supplies routing)
   - One-shot ops (backup profile, agent-only compose)
   - Sibling deploy repos in the same ops tree, if present

3. **Inventory real workflows** people run more than once:
   - App repos: build, test, format, clean, preview, image build
   - Coolify deploy repos: `env`, `up`/`down`, `pull`, `ps`, `logs`, `config`,
     `backup` via `scripts/cold-backup.sh` when the stack has data to protect,
     `commit`/`release` for config versions
   - Env bootstrap (copy dist → `.env`, never overwrite)

4. **Pick the help style** (see Help styles below):
   - **Preferred:** self-documenting `##` + awk ([database-s3-backup](https://github.com/mikeleitz/database-s3-backup))
   - **OK for tiny repos:** static `@echo` list that must stay in sync by hand

5. **Write the Makefile** using First principles and the matching stack playbook.
   Put `.DEFAULT_GOAL := help` and make `help` list every public target.

6. **Wire docs:** update `AGENTS.md` / README to point at `make help`. App
   repos: main gate (`make check`). Coolify deploy repos: `make env` + `make up`,
   and document Coolify scheduled task for cold backup when present.

7. **Verify:**
   ```sh
   make              # must print help, exit 0
   make help
   make check        # app repos only, if defined
   make config       # coolify deploy: compose config (needs .env for full resolve)
   ```
   Confirm every listed target is in `.PHONY` and that recipe lines use tabs.

8. **Report** path, target list, repo class (app vs Coolify deploy), and
   intentional omissions (e.g. no `build` because images are upstream only).

---

## First principles

1. **Discoverability over cleverness.** Bare `make` must show every public
   target. A Makefile nobody can inventory is a private script with worse UX.

2. **Memorable names over exact tool flags.** `make check` beats
   `gofmt -l . && go vet ./... && go test ./...`. The body may be long; the
   name stays short.

3. **Same name, same meaning across sibling repos.** `build`, `test`, `clean`,
   `preview`, `preview-stop` should mean the same *kind* of thing even when the
   implementation differs. Do not invent `make start` as the only UI entry when
   siblings use `preview`.

4. **Wrap real workflows; do not invent fake ones.** Only add targets for
   commands that exist or that you are also implementing. Dead targets erode
   trust.

5. **One primary gate for "is this good to push?"** Name it `check` or
   `verify`. It should fail closed (non-zero) on format drift, lint, or test
   failure.

6. **Safe defaults; expensive or destructive work is explicit.** Fast JVM/dev
   builds by default; native/prod-smoke/down-volumes require clear target names
   and warnings in help text.

7. **Idempotent where practical.** `make env` should not overwrite an existing
   `.env`. `make clean` should not delete source. `make preview` may rebuild, but
   should not surprise-delete user data unless named `preview-clean`.

8. **Make is a thin shell orchestrator, not a second build system.** Prefer
   calling `go` / `npm` / `gradlew` / `docker compose` over re-encoding their
   dependency graphs in Make for app repos. (Classic C Make dependency tracking
   is fine when the project *is* a Make-native build.)

9. **Loud progress on long steps.** `@echo "==> …"` before slow work so the
   user knows what is running. Quiet is fine for tiny pure commands.

10. **Document env overrides next to help.** Ports, binary names, compose
    files: show defaults under help's Env section.

11. **Prefer Compose file that matches the intent.**
    - Local UI without prod network: `docker-compose.preview.yaml`
    - Dev stack: `docker-compose-dev.yaml` / profile-based compose
    - Prod/Coolify: leave alone; do not make `preview` require external networks

12. **Agents run `make help` first** in a repo that has a Makefile, then prefer
    those targets over reconstructing one-liners.

13. **Two release models. Do not mix them in one `release` target.**
    - **jf (default for a new or empty app repo):** `make release VERSION=X.Y.Z`
      writes internal version files only. It does not commit, tag, push, or
      publish. It must succeed on a dirty tree. Combined publish, message on
      stdin: `printf '%s\n' "message" | jf git commit -r <level>`. The level
      is in templates section 0. Copy that section. That section is the
      contract.
    - **Legacy Make git helpers (optional):** `commit` = add + commit + push.
      `release` = annotated tag + push tag, clean tree. Use only when the repo
      already versions that way (Coolify stack config, or an image repo whose
      CI still tags from `make release`). Do not add these to a new repo. Do
      not replace an existing legacy `release` with the jf target unless a
      human asks. A tagging release matches Woodpecker `auto_tag` on the git tag.
      A file-only release matches a pipeline that reads the committed version
      and does not run on the separate tag push.

14. **Local gate and CI gate should match.** If Woodpecker runs gofmt + vet +
    test, `make check` should be the same intent so agents trust one story.

15. **Coolify deployment repos are ops config, not product builds.** The
    "artifact" is the compose file + env contract. Prefer `up`/`down`/`pull`/
    `logs`/`backup` over fake `build`/`test`. **Coolify owns production deploy
    and backup scheduling.** Local `make up` / `make backup` use the same
    compose and scripts for lab or emergency host use. Document Coolify as the
    prod control plane in the README.

16. **Cold consistent backup is a first-class Makefile/script pattern** when an
    app writes both DB and files (Gitea, similar). Stop the **app** container,
    leave the **database** running, run one-shot `backup-to-s3` (compose profile
    `backup`, `RUN_ONCE=true`), always start the app again (`trap`). Prefer
    `scripts/cold-backup.sh` + `make backup` over always-on `INTERVAL` loops.
    Use `database-s3-backup` with `APPLICATION_NAME` object keys
    (`app/yyyy-MM-dd-HH-mm-ss/name.ext`).
---

## Hard rules

### Must

| #   | Rule                                                                                                                                                                                                   |
|-----|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| 1   | `.DEFAULT_GOAL := help` (or `help` as the first concrete target) so bare `make` lists options                                                                                                          |
| 2   | Every public target appears in help output                                                                                                                                                             |
| 3   | Every public target is listed in `.PHONY` (unless it is a real file target you intend to timestamp)                                                                                                    |
| 4   | Recipe lines start with a **tab**, never spaces                                                                                                                                                        |
| 5   | Shell dollars are escaped: `$$var` inside recipes; Make vars stay `$(VAR)`                                                                                                                             |
| 6   | Failures propagate: do not append `|| true` on gates (`check`, `test`, `fmt-check`) unless the target is explicitly best-effort and help says so                                                       |
| 7   | `clean` removes **build artifacts only**, not sources, `.env`, or user data                                                                                                                            |
| 8   | Header comment: what the project is, quick start, prerequisites                                                                                                                                        |
| 9   | After adding targets, keep help and `.PHONY` in sync                                                                                                                                                   |
| 10  | Prefer `docker compose` (v2 plugin) over legacy `docker-compose` unless the repo already standardizes on the latter                                                                                    |
| 11  | jf `release`: validate stable SemVer `X.Y.Z` (no `v` prefix) before any write; write version files only; allow a dirty tree; do not commit, tag, push, publish, or call jf                             |
| 12  | Legacy `commit` (templates section 8 only): non-empty message, fail if nothing is staged. Legacy tagging `release`: clean tree, refuse an existing tag, push that tag only                             |
| 13  | Coolify deploy repos: `.gitignore` includes `.env`; `env` copies from `.env.example` (or `.env.dist`) only if missing                                                                                  |
| 14  | Coolify deploy repos: `down` must **not** delete named volumes by default (data loss)                                                                                                                  |
| 15  | If cold backup exists: script restarts the app on EXIT even when backup fails; exit status reflects backup success                                                                                     |
| 16  | Backup compose service: profile `backup`, `restart: "no"`, `RUN_ONCE=true` (not a long-lived service Coolify keeps up)                                                                                 |
| 17  | Every compose service sets `pull_policy: always`, including databases and other pulled images                                                                                                          |
| 18  | An application uses `service/`, `ui/`, and `website/` for the parts it has. Each is its own image. Compose service keys match those names. An existing `api` key stays until a human asks to rename it |

### Must not

| #   | Anti-pattern                                                                                                                                       |
|-----|----------------------------------------------------------------------------------------------------------------------------------------------------|
| 1   | No help target / bare `make` builds silently with no list                                                                                          |
| 2   | Help text that lists targets the Makefile does not define                                                                                          |
| 3   | `make` requiring interactive prompts for normal targets                                                                                            |
| 4   | Hardcoding secrets in the Makefile                                                                                                                 |
| 5   | `preview` / local UI that needs Coolify, Traefik, or prod secrets. A local theme preview uses its own compose file and no production secrets       |
| 6   | Overwriting `.env` or user config without an explicit `*-force` style name                                                                         |
| 7   | One mega-target that does build + deploy + clean with no smaller pieces                                                                            |
| 8   | Depending on the developer's cwd being anything other than the Makefile's directory (document `make -C` if needed; prefer root Makefile)           |
| 9   | Using `@` to hide commands when debugging is the point of the target (optional: `make Q=` pattern)                                                 |
| 10  | Em/en dashes or dash-pause prose in help strings                                                                                                   |
| 11  | Hardcoding the next SemVer in the Makefile. jf repos keep it in `VERSION` or the project source of truth. Legacy tagging repos keep it in git tags |
| 12  | A jf `release` that runs git, publishes, or refuses a dirty tree. A legacy tagging `release` that tags a dirty tree or retags silently             |
| 13  | Global `%:` catch-all that swallows typos for *all* targets (scope swallows to commit/release only)                                                |
| 14  | Inventing `build` / `test` / `fmt` / `docker-build` on a Coolify deploy repo with no source or Dockerfile to build                                 |
| 15  | `make down -v` / volume wipe as the default `down` on dataful stacks (Gitea, Postgres, Nexus)                                                      |
| 16  | Always-on backup container with `INTERVAL` for stacks that need stop/start around dump                                                             |
| 17  | Stopping Postgres for a dump that uses `pg_dump` over the network (leave DB up; stop the app only)                                                 |
| 18  | Treating laptop `make backup` as the only prod path when Coolify owns the host                                                                     |
| 19  | A compose service that omits `pull_policy: always`                                                                                                 |
| 20  | A preview user selector that a packaged production run can show or accept                                                                          |

---

## Help styles

### Preferred: self-documenting `##` + awk

Targets carry their help on the same line. Sections use `##@ Title`.
Adding a target updates help automatically.

```makefile
.DEFAULT_GOAL := help

.PHONY: help build test clean

##@ General

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} \
		/^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)
	@echo ""

##@ Build

build: ## Build the primary artifact
	@echo "==> Building..."
	# ...
```

**Heuristics:**

- Put `## description` only on **public** targets. Internal helpers omit `##`
  so they stay out of help.
- Do **not** use `##@ Notes` solely for comment blocks; empty sections look
  broken. Keep long notes as plain `#` comments after the targets.
- Column width: `%-18s` or `%-20s` depending on longest target name.
- Optional Env footer via extra `@echo` lines after awk.
- For targets that take **trailing words** (`make commit fix bug`), also print
  explicit usage lines under help (awk cannot show the argument pattern alone).

Reference implementations:

- A multi-target service Makefile: `##` comments, sections, and dev profiles
- [database-s3-backup](https://github.com/mikeleitz/database-s3-backup) (`##` + awk, Go gate, compose)
- A compose-only Coolify deploy Makefile (templates section 1b)

### Acceptable: static `@echo` list

Fine for very small Makefiles (≤ ~10 targets) when you will not churn often.
**You must update the echo list every time you add a target.**

```makefile
.PHONY: help build clean

help:
	@echo "Targets:"
	@echo "  make build   - production artifact"
	@echo "  make clean   - remove build outputs"

build:
	...
```

Reference: tiny `@echo` lists in older app Makefiles. Prefer `##` + awk when rewriting.

---

## Shared target vocabulary

Use these names when the concept applies. Skip names that do not apply; do not
force a `preview` onto a headless worker.

| Target                      | Meaning                                                                                                 |
|-----------------------------|---------------------------------------------------------------------------------------------------------|
| `help`                      | List public targets (default goal)                                                                      |
| `build`                     | Primary production / shippable artifact                                                                 |
| `test`                      | Automated tests                                                                                         |
| `fmt`                       | Rewrite sources to canonical format                                                                     |
| `fmt-check`                 | Fail if format would change (CI-style)                                                                  |
| `lint` / `vet`              | Static analysis                                                                                         |
| `check` or `verify`         | Full local gate before push                                                                             |
| `tidy`                      | Dependency file cleanup (`go mod tidy`, etc.)                                                           |
| `clean`                     | Remove build outputs                                                                                    |
| `run`                       | Run the app locally (foreground)                                                                        |
| `env`                       | Bootstrap local env file from dist (non-destructive)                                                    |
| `preview`                   | Local UI smoke without full prod stack                                                                  |
| `preview-stop`              | Stop preview containers                                                                                 |
| `preview-clean`             | Stop preview + wipe preview-only state/build                                                            |
| `docker-build`              | Build image(s)                                                                                          |
| `docker-up` / `docker-down` | Compose lifecycle (hybrid / app+compose)                                                                |
| `up` / `down`               | Compose lifecycle (**Coolify deploy repos**; short names OK)                                            |
| `pull`                      | `docker compose pull`                                                                                   |
| `docker-logs` / `docker-ps` | Observe compose (hybrid)                                                                                |
| `logs` / `ps`               | Observe compose (Coolify deploy; short names OK)                                                        |
| `restart`                   | Restart compose services                                                                                |
| `config`                    | `docker compose config` (validate / render)                                                             |
| `backup`                    | Cold consistent backup (script: stop app → S3 → start app)                                              |
| `backup-hot`                | Optional: backup while app still runs (weaker consistency)                                              |
| `logs` / `status`           | Stack logs / health (when multi-service)                                                                |
| `dev-up` / `full-up`        | Dev stack variants (profiles)                                                                           |
| `build-native`              | Slow native/prod image path (explicit)                                                                  |
| `commit`                    | Legacy only: `git add -A`, commit, and push. New repos use `jf git commit`                              |
| `release`                   | jf default: write version files from `VERSION=X.Y.Z` only. Legacy section 8: annotated tag and push tag |

**Naming heuristics:**

- Prefer `docker-*` prefixes when both local-tool and container workflows exist
  (`build` = host binary, `docker-build` = image).
- **Coolify deploy repos** are compose-only: prefer short `up` / `down` / `logs`
  / `ps` / `pull` (templates section 1b). Aliases `docker-up` → `up` are optional.
- Prefer domain names when the stack is the product (`dev-up`, `test-login`)
  over generic docker wrappers alone.
- `check` = fast local gate; `verify` = broader integration; `verify-prod-smoke`
  = expensive prod-like path. Do not hide native builds inside plain `build`.
- `commit` / tagging `release` are **legacy and opt-in** (templates section 8).
  On Coolify deploy repos they version **stack config**, not container images.
  On app+Woodpecker repos that already tag from Make, they drive image tags.
  A new or empty repo uses the jf `release` instead (templates section 0).
  Do not put both recipes on one `release` target.

### Preview user selector

When `make preview` serves a webapp that has user accounts, the sign-in page offers one button for each relevant test user. This is a `make preview` feature only.

Relevant means the accounts a person needs in order to demo the product. Include each role, and an empty account when the product has one. Do not list every account. The button shows the role. It does not show a password.

`make preview` turns the switch on. The sign-in page ships the buttons inside a box that starts hidden. The page requests the preview user list and shows the box only when that list returns. Choosing a button starts that user's normal session. The list and the sign-in call stay off when the switch is off, and both return 404.

A packaged production run ignores the switch even when the environment variable is set. On Quarkus, `LaunchMode.NORMAL` is that packaged run. Production compose does not set the variable. That run does not create the preview accounts and does not accept the preview sign-in call.

Skip this when the app has no accounts. A static preview does not invent users. An external identity provider is not this selector. Do not add buttons that skip the real sign-in on a production host.

---

## Stack playbooks

### Go single binary

Typical targets: `build`, `test`, `fmt`, `fmt-check`, `vet`, `check`, `tidy`,
`clean`, `run`, plus Docker/compose if present.

```makefile
BINARY ?= myapp

build: ## Build ./$(BINARY)
	go build -o $(BINARY) .

test: ## Run tests
	go test ./...

fmt-check: ## Fail if gofmt would change files
	@out=$$(gofmt -l .); \
	if [ -n "$$out" ]; then echo "gofmt needed on:"; echo "$$out"; exit 1; fi

vet: ## go vet
	go vet ./...

check: fmt-check vet test ## Local gate
	@echo "==> check passed"

clean: ## Remove binary
	rm -f $(BINARY)
```

Gate matches common `AGENTS.md`: `gofmt -l` empty, `go vet`, `go test`.

### Node / static site

Typical: `build`, `clean`, `preview`, `preview-stop`. Add `install` / `css` /
`css-dev` only when a real Sass or npm pipeline exists.

- `build` produces the shippable directory (e.g. `build/`).
- A copy-only site has no Node: `make build` copies HTML and assets.
- `preview` serves that artifact; stop is a separate target.
- Port via env var with a **non-colliding default** in monorepos.

### Gradle / Quarkus

Typical: `build`, `build-native`, `test`, `clean`, `quarkusDev`, and a
shared-library publish target when that module exists.

- Default `build` = **JVM** (fast).
- Native is a separate, warned target. Woodpecker publishes that image to the registry. Coolify Nixpacks does not build it.
- Before work on that native component is done, run `make build-native` (or the laptop command in `patterns/app-layout.md`). A JVM `build` or `test` does not count.
- A shared-library publish target lives in the module that owns the library. Add it only when that module exists.

### Docker Compose service (app-owned compose)

When the **same repo** builds an app and also has compose (or a local-only
compose), use `docker-*` names so they do not collide with `build`/`run`:

```makefile
COMPOSE ?= docker compose -f compose.yml

docker-build: ## Build images
	$(COMPOSE) build

docker-up: ## Start services detached
	$(COMPOSE) up -d

docker-down: ## Stop services
	$(COMPOSE) down

docker-logs: ## Follow logs
	$(COMPOSE) logs -f

docker-run-once: ## One-shot task (example)
	$(COMPOSE) run --rm -e RUN_ONCE=true myservice
```

Detect real service names and compose filenames from the repo. Do not assume
`docker-compose.yml` if the project uses `compose.yml` or `docker-compose.yaml`.

Every service in the compose file sets `pull_policy: always`. An application keeps its service in `service/`, its webapp in `ui/`, and a static site in `website/`. Each is its own image. Compose service keys are those directory names. One compose file deploys the repo. Who builds the images, and how Woodpecker names the publish steps, is `patterns/app-layout.md`.

```yaml
services:
  service:
    image: registry.example.com/ns/app-service:latest
    pull_policy: always
  ui:
    image: registry.example.com/ns/app-ui:latest
    pull_policy: always
  website:
    image: registry.example.com/ns/app-website:latest
    pull_policy: always
```

### Coolify deployment repo (compose + env only)

**Direction for all ops/stack projects** (not only Gitea): Coolify is the
production control plane; the git repo is the source of compose + Makefile +
scripts. Agents implementing or documenting these stacks should follow this
playbook by default.

**What it is:** A git repo whose purpose is to define how Coolify runs a
third-party or already-built stack. Typical tree:

```text
docker-compose.yaml          # or docker-compose.yml
.env.example                 # or .env.dist
README.md
Makefile                     # operator surface (lab + documents prod hooks)
scripts/cold-backup.sh       # when cold backup applies
.gitignore                   # must ignore .env
AGENTS.md                    # optional; an ops tree may keep its own notes
```

**What it is not:** An application monorepo. There is no `go build`, no npm
pack, no Gradle. Images come from upstream or private registry tags. Traefik
labels may be present; Coolify often owns the proxy network.

**Detection heuristics (any strong signal is enough):**

- Lives in an ops tree of compose-only repos
- Only compose + env sample + README (no language project file)
- README mentions Coolify template overwrite / deploy
- Services are upstream images with pinned tags
- Optional compose `profiles: [backup]` for one-shot S3 backup

**Canonical reference:** templates section 1b. Host names, DNS, and proxy
labels in a real deploy repo stay private. The public pattern uses
`registry.example.com` and `coolify.example.com`.

**Default target set:**

| Target                    | Role                                                                 |
|---------------------------|----------------------------------------------------------------------|
| `help`                    | Default goal; list all targets                                       |
| `env`                     | Copy `.env.example` → `.env` if missing                              |
| `config`                  | `compose config`                                                     |
| `up`                      | `compose up -d`                                                      |
| `down`                    | `compose down` **without** `-v`                                      |
| `pull`                    | Pull images                                                          |
| `ps` / `logs` / `restart` | Observe / bounce                                                     |
| `backup`                  | **Cold** backup via `scripts/cold-backup.sh` when stack has DB+files |
| `backup-hot`              | Optional weaker dump while app still runs                            |
| `commit` / `release`      | Optional: version **stack config** in git                            |

**Do not add unless real:**

- `build`, `test`, `fmt`, `vet`, `check` (no source)
- `docker-build` (no Dockerfile to build here)
- `preview` / `preview-stop` (that is an application with a UI, not this class)
- `down-volumes` as default

#### Cold backup standard (when the app owns DB + data volume)

Use when consistency matters (example: Gitea Postgres + `gitea-data`).

Coolify’s scheduler **runs a command inside a running container**. Coolify
injects env vars and does **not** provide a compose `.env` file. Do **not**
re-run `docker compose` from the runner (it fails looking for `.env`).

Use always-on **`backup-runner`** + **docker engine API** via socket:

```text
Coolify scheduled task (prod)
  container: backup-runner
  command:   sh /work/scripts/cold-backup.sh
      → docker start DB (if needed)
      → docker stop APP only
      → docker run --rm backup-image (network + volumes from stack)
      → docker start APP (trap; always)
```

| Piece               | Convention                                                                                      |
|---------------------|-------------------------------------------------------------------------------------------------|
| Script              | `scripts/cold-backup.sh` (docker CLI only; no compose re-parse)                                 |
| Make                | `make backup` on host with docker; Coolify uses schedule                                        |
| **`backup-runner`** | Always-on; `Dockerfile.backup-runner` COPY script to `/work`; docker.sock; secrets as env       |
| Project id          | `COOLIFY_RESOURCE_UUID` / compose labels                                                        |
| Backup work         | Temporary `docker run` of `database-s3-backup` image                                            |
| Object keys         | `APPLICATION_NAME=…` → `app/yyyy-MM-dd-HH-mm-ss/name.ext[.zst]`                                 |
| Prod schedule       | Coolify → **backup-runner** → `sh /work/scripts/cold-backup.sh`                                 |
| Coolify API         | App-level stop/start stops the **whole** stack (DB too); prefer docker stop of app service only |

Bake the script with a Dockerfile; do not bind-mount the git checkout.

**Makefile wire-up:**

```makefile
COLD_BACKUP ?= ./scripts/cold-backup.sh

backup: env ## Cold backup: stop app, S3 dump, start app
	@test -x "$(COLD_BACKUP)" || chmod +x "$(COLD_BACKUP)"
	COMPOSE="$(COMPOSE)" "$(COLD_BACKUP)"
```

**Compose sketch:**

```yaml
  backup-to-s3:
    image: registry.example.com/ns/app:TAG
    pull_policy: always
    restart: 'no'
    profiles: [ 'backup' ]
    depends_on:
      db:
        condition: service_healthy
    environment:
      - RUN_ONCE=true
      - APPLICATION_NAME=myapp
      - COMPRESS=yes
      # URLS, DIR_PATHS, S3_*, KEEP_NUM_BACKUPS, …
    volumes:
      - app-data:/data:ro
      - backup-staging:/root
```

Do not stop the database container for networked `pg_dump`. Do not bake
stop/start into the backup image; keep orchestration in the stack script.
Every service in the file, including the database and `backup-runner`, sets `pull_policy: always`.

**Coolify vs local:**

| Path            | Who runs it                                 |
|-----------------|---------------------------------------------|
| Deploy compose  | Coolify (git push / UI)                     |
| Backup schedule | Coolify scheduled task → `cold-backup.sh`   |
| Lab / emergency | `make backup` on the host with same project |

Makefile does **not** need Coolify API calls. Document the cron command in README.

**Env contract:** missing vars become empty strings in Compose (silent
breakage). README + `make env` must stress filling secrets. Never commit `.env`.

Full template: `references/templates.md` (Coolify deployment section).
### Hybrid (binary + image + compose)

Expose **both** host and container paths. Example mental model from
`database-s3-backup`:

| Host                        | Container                                 |
|-----------------------------|-------------------------------------------|
| `make build` / `make check` | `make docker-build`                       |
| `make run`                  | `make docker-up` / `make docker-run-once` |

An application uses `service/`, `ui/`, and `website/` for the parts it has, each as its own image, and one compose file. Image build path is `patterns/app-layout.md`.

### Git helpers + Woodpecker releases

**New and empty repos do not use this section.** They use templates section 0:
`make release VERSION=X.Y.Z` writes version files only, and a human publishes
with `jf git commit -r <level>` (templates section 0). This section is the
legacy Make `commit` and tagging `release` for repos that already publish
that way.

Use when the repo publishes images/packages from **git tags** created by Make
(see woodpecker skill). Canonical implementation:
[database-s3-backup](https://github.com/mikeleitz/database-s3-backup) (`##@ Git` section).

| Target                         | Behavior                                                                                                                      |
|--------------------------------|-------------------------------------------------------------------------------------------------------------------------------|
| `make commit <message words…>` | `git add -A` → fail if nothing staged → `git commit -m "…"` → `git push`                                                      |
| `make commit MSG="…"`          | Same, quoted message (spaces/special chars)                                                                                   |
| `make release v1.2.3`          | Normalize `v` prefix; validate SemVer-ish; **fail if dirty tree**; fail if tag exists; `git tag -a` → `git push origin <tag>` |
| `make release 1.2.3`           | Same (`v` added if missing)                                                                                                   |
| `make release VERSION=v1.2.3`  | Same via variable                                                                                                             |

**Legacy `release` must not:**

These limits apply to the tagging target in this section. The jf target in
templates section 0 allows a dirty tree and must not create a tag.

- Tag when `git status --porcelain` is non-empty
- Overwrite an existing tag
- Run `git push` of arbitrary branches (push **the tag ref only**)
- Embed a fixed version string for the next release in the Makefile

**Trailing args pattern** (Make treats extra words as goals; swallow them only
for these targets):

```makefile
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
```

Do **not** add a global `%: ; @:` for the whole Makefile. That hides typos
(`make biuld` succeeds with no work).

**Help footer example:**

```makefile
	@echo "Git (args after the target):"
	@echo "  make commit fix the thing     git add -A && commit && push"
	@echo "  make commit MSG=\"fix thing\"  same, quoted message"
	@echo "  make release v1.2.3           annotated tag + push tags (clean tree)"
	@echo "  make release 1.2.3            same (v prefix added if missing)"
```

**Legacy release loop** (repos whose `make release` pushes the git tag):

```text
make check
make commit ready for 1.2.3
make release v1.2.3
# Woodpecker tag event → tests → docker tags 1.2.3, 1.2, 1 (+ rolling + SHA)
```

Git tag `v1.2.3` usually becomes image tag **`1.2.3`** (leading `v` stripped by
buildx `auto_tag`). Document that in README/AGENTS when relevant.

Full `commit` / `release` recipe: `references/templates.md` (Git section).

---

## Make language rules (the ones that bite)

1. **Tabs.** Recipes must begin with tab. If Make says "missing separator", you
   used spaces.

2. **Each recipe line is a new shell** (unless continued with `\`).
   ```makefile
   # Wrong: cd does not affect the next line
   build:
   	cd cmd/app
   	go build .

   # Right:
   build:
   	cd cmd/app && go build .
   # or:
   build:
   	cd cmd/app && \
   		go build .
   ```

3. **`$$` vs `$`.** Recipe runs through Make then shell:
   - Make variable: `$(BINARY)` or `${BINARY}`
   - Shell variable: `$$HOME`, `$$out`
   - Shell `$$` for PID is `$$$$` in a recipe if you truly need it

4. **`.PHONY`.** Without it, a file named `test` in the directory makes
   `make test` a no-op ("is up to date").

5. **`.DEFAULT_GOAL`.** Without it, the first target wins. Put `help` first
   *or* set `.DEFAULT_GOAL := help`.

6. **`?=` vs `=` vs `:=`.**
   - `:=` immediate expand (usual for computed paths)
   - `?=` set only if missing from environment/CLI (good for overrides)
   - `=` recursive expand (careful with side effects)

7. **Override from CLI:** `make build BINARY=foo` / `WEBSITE_PREVIEW_PORT=9090 make preview`.

8. **`@` prefixes** hide the command echo. Prefer `@echo "==> …"` for status;
   leave real commands visible when users need to learn them, or hide noise for
   polish. Be consistent within a file.

9. **`-` prefix** ignores errors on that line. Almost never use on gates.

10. **Spaces in paths.** Painful in Make; avoid putting spaces in target names
    and prefer variables quoted in shell: `"$(PATH_WITH_SPACES)"` only if you
    must.

11. **`$(MAKE) -C subdir target`** for subprojects; do not assume recursive
    wild Make unless the repo already uses it.

12. **Include / multiple files:** `$(MAKEFILE_LIST)` in awk help already covers
    included files that define `##` targets. Keep public surface in the root
    Makefile when possible.

13. **Windows:** these conventions assume GNU Make + Unix shell (macOS/Linux,
    Git Bash). Do not promise cmd.exe compatibility unless asked.

14. **Parallelism (`make -j`):** only safe if targets have correct deps and no
    shared dirty temp files. For thin wrapper Makefiles, usually irrelevant.

15. **`MAKECMDGOALS` trailing words:** for `make commit fix the bug`, use
    `wordlist` + `foreach` + `$(eval $(g):;@:)` so Make does not try to build
    targets named `fix`, `the`, `bug`. Scope that eval to `commit`/`release`
    only (see Git helpers above).

16. **`$(strip …)`** when joining trailing words into one commit message so
    spacing stays sane.

Full template dump: `references/templates.md`.  
Pitfalls and review checklist: `references/pitfalls.md`.
---

## Heuristics for agents

1. **Read before write.** Open existing Makefile, compose files, package
   scripts, and CI. Align names with siblings in a monorepo.

2. **Classify first.** Coolify deploy vs app vs hybrid changes the whole target
   list. Wrong class is the most common failure mode.

3. **Start from workflows in README/AGENTS**, not from a generic template dump.
   Delete targets that do not apply.

4. **If Coolify deployment repo** (compose and env only):
   use the Coolify playbook (`env`, `up`, `down`, `pull`, `ps`, `logs`,
   `config`, cold `backup` via `scripts/cold-backup.sh` when needed,
   `commit`/`release`). No fake `build`/`test`. Coolify owns prod schedule.

5. **If the app has a local UI:** match `help|build|clean|preview|preview-stop|test`.
   Give the preview port a non-colliding default and an env override.

6. **If Go + AGENTS lists fmt/vet/test:** implement `check` exactly that way
   unless CI differs; then match CI.

7. **Compose service names** come from the YAML `services:` keys. Never guess
   `app` when the service is `backup-to-s3` or a named DB service.

8. **Binary names:** match Dockerfile `ENTRYPOINT`/`CMD` or README, and add the
   binary to `.gitignore` (app/hybrid only).

9. **After editing Makefile**, run `make` and at least one cheap target
   (`help`, `config`, or `check`).

10. **Update AGENTS.md / README** so humans and agents discover `make help`.

11. **Cross-link, do not fork.** A product suite may keep its own preview-port
    list. This skill does not include one.

12. **When modernizing an old Makefile:** keep old target names as aliases if
    they are linked from docs/CI:
    ```makefile
    verify: check ## Alias for check
    ```

13. **If the repo has Woodpecker with `auto_tag`:** keep version prep on
    `make release VERSION=X.Y.Z` (jf model) when that target already writes
    files only. Keep a tagging `make release` only when CI still expects Make
    to push the tag. On Coolify deploy repos, legacy `release` versions
    **compose config**, not images.

14. **Do not run `make commit`, a tagging `make release`, or `jf git commit -r`
    unless the user asked.** Those push to remotes. Implementing the jf
    `release` target is fine. Executing it with a real version is fine when
    you are verifying file writes. Executing push is not automatic.

15. **Prefer `MSG=` / `VERSION=`** in agent-driven automation when messages
    contain spaces or shell metacharacters; trailing words are fine for humans.

16. **If `make preview` serves an app with accounts:** add the preview user
    selector. A packaged run ignores that switch. See Preview user selector.

---

## Minimal skeleton (copy and specialize)

```makefile
# <project>: <one-line purpose>
#
# Quick start:
#   make help
#   make check
#   make build
#
# Prerequisites:
#   - <toolchain>
#   - Docker + Compose (for docker-* targets)

.DEFAULT_GOAL := help

.PHONY: help build test check clean

##@ General

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} \
		/^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)
	@echo ""

##@ Develop

build: ## Build the primary artifact
	@echo "==> build not configured yet"; exit 1

test: ## Run tests
	@echo "==> test not configured yet"; exit 1

check: test ## Local gate
	@echo "==> check passed"

clean: ## Remove build outputs
	@echo "==> nothing to clean"
```

Replace the stub bodies immediately; never ship targets that only `exit 1`
unless the user asked for a scaffold. An empty initialized git repo does not
use this skeleton. It uses templates section 0 (jf `release`, no `exit 1`).

---

## Verification checklist (before you stop)

- [ ] `make` prints help and exit 0
- [ ] Every `##` public target works or is intentionally documented as stub
- [ ] `.PHONY` complete
- [ ] No tab/space recipe errors
- [ ] `check`/`verify` fails on a deliberate break (optional sanity)
- [ ] `.gitignore` covers build outputs / binaries
- [ ] README or AGENTS mentions `make help`
- [ ] No secrets in Makefile
- [ ] No em/en dashes in help text
- [ ] Compose/file paths match the repo
- [ ] Every compose service sets `pull_policy: always`
- [ ] An application uses `service/`, `ui/`, and `website/` for the parts it has, each as its own image, and one compose file
- [ ] Compose service keys match `service`, `ui`, and `website` for the directories that exist. An existing `api` key stays until a human asks to rename it
- [ ] If legacy `commit` / tagging `release` exist: help documents usage; missing-args fails; tagging release rejects dirty trees (smoke with dry checks)
- [ ] If jf `release` exists: missing `VERSION` fails and leaves files unchanged; a bad `VERSION` fails the same way; the same version twice makes no further diff; `scripts/release.sh` has no `git commit`, `git tag`, or `git push`; help, `AGENTS.md`, and `README.md` contain the same `jf git commit -r <level>` from templates section 0. A dirty-tree check restores files from a copy, not `git checkout`. Do not run `jf`.
- [ ] If Woodpecker present: the release model matches CI. A file-only `release` feeds `tags_file` from the version file. A tagging `release` matches `auto_tag` on `vX.Y.Z`
- [ ] If Coolify deploy repo: no fake `build`/`test`; `.env` gitignored; `down` keeps volumes; compose filename matches disk
- [ ] If cold backup: `scripts/cold-backup.sh` + `make backup`; profile service `backup-to-s3` + `RUN_ONCE`; README documents Coolify cron
- [ ] If this change touches a Java native component, the laptop native build succeeded (`patterns/app-layout.md`)
- [ ] If `make preview` serves an app with user accounts, the sign-in page offers those test users, and a packaged run ignores that switch

---

## Related skills and references

| Resource                                                              | Use                                                                                                   |
|-----------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------|
| `references/templates.md`                                             | Full copy-paste templates (empty repo, app, Coolify, Git)                                             |
| `references/pitfalls.md`                                              | Debugging Make and review nits                                                                        |
| `skills/woodpecker`                                                   | CI pipelines. jf image tags come from the committed version. Legacy tags come from git via `auto_tag` |
| `skills/woodpecker/references/versioning.md`                          | Event to image tag matrix                                                                             |
| `skills/mise`                                                         | Toolchain pins (`mise.toml`). CI via `mise exec`                                                      |
| `patterns/app-layout.md`                                              | Directories, builder, laptop native build, service keys, pull policy                                  |
| [database-s3-backup](https://github.com/mikeleitz/database-s3-backup) | Public Go Makefile: `##` help, compose, Git section                                                   |
| templates section 0                                                   | jf `make release` contract: version files, publish level, northstar                                   |
| templates section 1b                                                  | Compose-only Coolify deploy Makefile                                                                  |

When the user says "add a Makefile", "make help", "make commit", "make release",
"empty git repo", "jf git commit", "Coolify compose repo", "align make targets",
or runs `/create-makefile`, follow this skill end to end.
