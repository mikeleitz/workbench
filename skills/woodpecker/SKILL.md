---
name: woodpecker
description: >
  Author or update Woodpecker CI pipelines (.woodpecker.yml or
  .woodpecker/*.yml): validate-then-publish layout, event/when filters,
  private registry docker-buildx, git-driven image versioning (auto_tag,
  SemVer from git tags, commit SHA), secrets hygiene, and alignment with
  example hosts. Use when the user mentions Woodpecker,
  .woodpecker.yml, CI image tags, auto_tag, Coolify deploy from Woodpecker,
  or runs /woodpecker. A Java native change is not done until that
  image builds on the laptop (`patterns/app-layout.md`).
metadata:
  short-description: "Author Woodpecker CI pipelines"
---

# /woodpecker: Author Woodpecker CI pipelines

You write **self-hosted Woodpecker** workflows for a private registry
(`registry.example.com`), Coolify deploys, and multi-arch or arm64-only
agents. Prefer small, event-scoped pipelines over one step that always
builds and pushes.

**Official docs (start here when syntax is unclear):**

- Workflow syntax: https://woodpecker-ci.org/docs/usage/workflow-syntax
- Environment / `CI_*` vars: https://woodpecker-ci.org/docs/usage/environment
- Secrets: https://woodpecker-ci.org/docs/usage/secrets
- docker-buildx plugin: https://woodpecker-ci.org/plugins/docker-buildx
- docker-tags plugin (optional): https://woodpecker-ci.org/plugins/docker-tags

**Writing style:** no em dashes, no en dashes, and no decorative ` - ` pauses
in comments or help text you add to pipeline files.

**Related:** local gates and `make release` live in `create-makefile`. Keep CI
and Makefile gates aligned when both exist.

**Toolchain versions:** when the repo has (or should have) `mise.toml`,
Woodpecker **test/gate** steps follow `skills/mise`. Do not leave a
language image tag that disagrees with the mise pin. docker-buildx and
Mandrel native builder images stay as they are.

**Coolify deployment repos** (compose and env only, no application source)
often have **no Woodpecker pipeline**. Coolify deploys compose. A scheduled
cold backup is a Coolify task that runs `scripts/cold-backup.sh`, not a
Woodpecker job. Do not invent a publish pipeline for a pure config stack
unless the user asks. See the create-makefile Coolify playbook.

**Application repos** follow `patterns/app-layout.md` before you write a pipeline.

- A Java native image (Quarkus or Mandrel) is built here and pushed to the registry. Every other image in that repo is a publish step in the same pipeline.
- More than one of `service`, `ui`, and `website`: publish every image, then the Coolify webhook. An existing `api/` directory counts as the service.
- No Java, and the only artifact is `website` or `ui`: do not add a Woodpecker image pipeline. Coolify builds it with Nixpacks.
- Compose and env only stays without a pipeline, as above.
- Compose service keys are `service`, `ui`, and `website`. An existing `api` key stays until a human asks to rename it. Publish step names and the Coolify `skip` value are in that rule.

---

## Procedure

1. **Locate existing CI**
   - `.woodpecker.yml` / `.woodpecker.yaml` (single workflow)
   - `.woodpecker/*.yml` (multi-file; older repos sometimes use this)
   - Sibling pipelines in the same product, when they exist
   - Parallel public CI (GitHub Actions) if dual-publish

2. **Survey the project**
   - Language gate (`go test`, `./gradlew test`, `npm test`)
   - `mise.toml` / `mise.lock` (test step must follow the pin; see mise skill)
   - Dockerfile path(s) and platforms (often `linux/arm64/v8` when the agents are arm64)
   - Registry, repo path, secret names already in use
   - How Coolify/compose pulls the image (`latest`, SHA, SemVer)
   - Builder from `patterns/app-layout.md` (Woodpecker for every image, Coolify Nixpacks, or no pipeline)

3. **Choose publish model** (see Versioning)
   - Continuous deploy on main (SHA + rolling tag), and/or
   - SemVer releases from **git tags** via `auto_tag`

4. **Write pipeline**
   - Header comment: events, tags produced, secrets required, and that `coolify_project_uuid` value `skip` skips deploy
   - **test/validate** on PR + push
   - **publish** only on push/tag/manual (not PR)
   - One publish step per image that exists: `publish-service`, `publish-ui`, and `publish-website` when that directory exists. An existing `publish-api` step stays until a human asks to rename it
   - Coolify webhook `depends_on` those publish steps. UUID value `skip` skips the call. See `patterns/app-layout.md`
   - Two or more Java native images: one workflow file per native compile, each on a different agent role. See "More than one native build"
   - Pin plugin majors; never hardcode app versions in YAML

5. **Wire docs**
   - `AGENTS.md` / README: what Woodpecker runs, how to release (`git tag` or
     `make release vX.Y.Z`)

6. **Report**
   - Path, events, image tags per event, secrets names (not values)

---

## First principles

1. **Validate before publish.** A green image that never ran tests is worse than
   a failed pipeline. Especially true for backup, auth, and data paths.

2. **Git is the version source of truth.** Image tags are derived from branch,
   commit SHA, and git tags. Do not edit `v1.0.1` constants into the pipeline.

3. **Mutable tags are pointers; immutable tags are history.**
   - Rolling: `latest`, `rolling`, `edge`
   - Immutable: full `${CI_COMMIT_SHA}`, full SemVer `1.2.3`
   Always publish at least one immutable tag when you publish at all.

4. **PRs must not overwrite production tags.** PR pipelines test (or
   `dry_run: true`). They never push `latest` / `rolling`.

5. **Secrets stay off untrusted PR paths** unless the Woodpecker project is
   explicitly configured and you understand the risk. Prefer push/tag/manual
   for registry login steps.

6. **Branch filters do not apply to tag events.** Document this; release tags
   still run when `branch: main` is set at workflow level.

7. **Pin what you can.** Plugin images: major tag (`:6`). Avoid floating
   `latest` for plugins. Language toolchains: if the repo has `mise.toml`,
   the test step uses mise (see `skills/mise`). Otherwise pin a
   language minor (`golang:1.24`) and keep it consistent with the repo.

8. **Name steps after the product.** An application repo uses `build-service`, `publish-service`, `publish-ui`, and `publish-website` for each image that exists. An existing `build-api` or `publish-api` step stays until a human asks to rename it. See `patterns/app-layout.md`. Do not copy a sibling step name.

9. **Match local gates.** If `make check` is gofmt + vet + test, Woodpecker
   `test` should be the same commands (or call `make check` when Make is in
   the image).

10. **Fail closed.** Gates exit non-zero. Do not `|| true` on test/publish.

---

## Hard rules

### Must

| #   | Rule                                                                                                                                                            |
|-----|-----------------------------------------------------------------------------------------------------------------------------------------------------------------|
| 1   | Separate **test** (or check) from **publish** when the repo ships images                                                                                        |
| 2   | Publish steps: `when: event: [push, tag, manual]` (or stricter), not every PR                                                                                   |
| 3   | Image version from git (`auto_tag`, `${CI_COMMIT_SHA}`, `${CI_COMMIT_TAG}`), not hardcoded SemVer in YAML                                                       |
| 4   | Registry credentials via `from_secret`, never inline                                                                                                            |
| 5   | Header comment lists events, resulting tags, and secret *names*                                                                                                 |
| 6   | `depends_on: [test]` (or equivalent) so publish cannot race ahead of failures when using parallel graphs                                                        |
| 7   | Document the Coolify tag when Coolify deploys the image                                                                                                         |
| 8   | A Java native image, and every other image in that repo, is built here and pushed to the registry                                                               |
| 9   | A multi-part repo publishes every image here, then the Coolify webhook runs                                                                                     |
| 10  | The compose file that pulls these images sets `pull_policy: always` on every service                                                                            |
| 11  | An application repo names publish steps `publish-service`, `publish-ui`, and `publish-website`, one per image that exists. An existing `publish-api` step stays |
| 12  | The Coolify deploy step exits 0 when the project UUID is `skip`, and both Coolify secret names exist                                                            |
| 13  | Every Java step, including the native Gradle build, sets `backend_options.docker.user` to `root`                                                                |
| 14  | A Quarkus Dev Services test step mounts `/var/run/docker.sock` and sets `DOCKER_HOST` to `unix:///var/run/docker.sock`                                          |
| 15  | A native Quarkus Gradle build sets `quarkus.package.jar.enabled` to false                                                                                       |
| 16  | Two or more Java native images are separate `.woodpecker/` workflows, each pinned to a different agent `role`                                                   |

### Must not

| #   | Anti-pattern                                                                                |
|-----|---------------------------------------------------------------------------------------------|
| 1   | Hardcoded `tags: [app-v1.0.1]` that never changes with releases                             |
| 2   | Pushing `latest` from pull_request events                                                   |
| 3   | Single step named for a different project (copy-paste residue)                              |
| 4   | Unpinned `woodpeckerci/plugin-docker-buildx` when a major exists                            |
| 5   | Publishing without any test/lint when a cheap gate exists                                   |
| 6   | Putting secrets in the YAML or in commit messages                                           |
| 7   | Assuming `branch: main` blocks tag pipelines (it does not)                                  |
| 8   | A publish pipeline for one non-Java `website` or `ui` that Coolify builds with Nixpacks     |
| 9   | Publishing only the Java image when the same repo also ships a UI or website image          |
| 10  | A Coolify webhook that runs before every publish step has finished                          |
| 11  | An application UI service named `web`, or a website image shared with the UI image          |
| 12  | A Coolify deploy step that calls the API when the project UUID is `skip`                    |
| 13  | A Java or Mandrel step that runs as the image default user                                  |
| 14  | A Dev Services test step with no Docker socket. Postgres never starts                       |
| 15  | `-Dquarkus.native.enabled=true` without disabling the JAR package                           |
| 16  | Two Java native compiles in one workflow, or two native workflows pinned to the same `role` |

---

## Pipeline shape (preferred)

```text
when: push | pull_request | tag | manual  (+ branch main for branchy events)

steps:
  test      → always (PR + push + tag + manual)
  publish   → push / tag / manual only; depends_on: test
  deploy    → Coolify webhook when this pipeline publishes images Coolify runs; depends_on every publish step
```

### Events cheat sheet

| Event                    | Typical use                                                |
|--------------------------|------------------------------------------------------------|
| `push`                   | Gate + publish rolling image on default branch             |
| `pull_request`           | Gate only (or dry-run build)                               |
| `tag`                    | Gate + SemVer image tags (`auto_tag`)                      |
| `manual`                 | Re-run publish/deploy from UI                              |
| `cron`                   | Nightly rebuilds; use distinct tags if any                 |
| `deployment` / `release` | Only if forge/Woodpecker actually emits them for this repo |

### Global `when` example

```yaml
when:
  event:
    - push
    - pull_request
    - tag
    - manual
  branch:
    - main
```

Tag pushes still run: **branch conditions are not applied to tags**.

### Step-level publish guard

```yaml
  publish:
    depends_on: [test]
    when:
      event: [push, tag, manual]
```

Optional: restrict SemVer publish further:

```yaml
    when:
      - event: push
        branch: main
      - event: tag
        ref: refs/tags/v*
      - event: manual
```

---

## Versioning (image tags)

### Two layers

| Layer     | Mechanism                  | Example                                 |
|-----------|----------------------------|-----------------------------------------|
| Git       | annotated SemVer tags      | `git tag -a v2.3.1 -m v2.3.1`           |
| Container | buildx `auto_tag` + extras | `2.3.1`, `2.3`, `2`, `rolling`, `<sha>` |

Release flow (with Makefile if present):

```bash
make check
make commit ready for 2.3.1    # or normal git commit
make release v2.3.1            # clean tree; annotated tag + push tag
# Woodpecker tag event → publish SemVer image tags
```

### What `auto_tag: true` does (plugin-docker-buildx)

- On **default branch** push (and typically tag events): applies `default_tag`
  (plugin default is `latest`; override with e.g. `rolling`).
- On **SemVer git tag** event: also expands **`x`**, **`x.x`**, **`x.x.x`**
  from the tag (leading **`v` is stripped**).
- Tags listed in `tags:` / `tag:` are **added** on top of auto tags.

So git tag `v2.3.1` → image tags like:

| Image tag          | Notes                       |
|--------------------|-----------------------------|
| `2.3.1`            | Not `v2.3.1` by default     |
| `2.3`              | major.minor                 |
| `2`                | major                       |
| `rolling`          | if `default_tag: rolling`   |
| `${CI_COMMIT_SHA}` | if you add it under `tags:` |

Pre-releases (`v1.2.3-rc.1`): prefer full pre-release only; do not advance
stable `1` / `1.2` channels (docker-tags `semver --auto` and careful auto_tag
usage; verify plugin behavior if you ship RCs).

### Patterns in this environment

**A. Homelab service (database-s3-backup style)**  
Validate always; publish with auto_tag + SHA; rolling name namespaced:

```yaml
settings:
  auto_tag: true
  default_tag: rolling
  tags:
    - ${CI_COMMIT_SHA}
```

**B. Continuous Coolify deploy**
Every main push is shippable:

```yaml
settings:
  tags: ${CI_COMMIT_SHA},latest
```

Coolify tracks `latest`; pin to SHA for freeze/rollback.

**C. A library of images**
`auto_tag: true` per image step, private registry, often arm64 only.

Pick **one** primary model per image and document it. A public registry and a
private registry are fine together when both derive tags from the same git events.

### Never

- Hardcode `app-v1.0.1` in YAML and re-push it on every main build.
- Treat `latest` as a release identifier in runbooks (it moves).
- Let PRs write the same tags as main.

### If deploy must use a custom string

Add it **only on tag events**, e.g. raw `${CI_COMMIT_TAG}` (`v2.3.1`) via an
extra tags entry or the docker-tags plugin. Do not invent a second version in
the YAML.

Full matrix and Coolify notes: `references/versioning.md`.

---

## docker-buildx settings (homelab defaults)

```yaml
  publish:
    image: woodpeckerci/plugin-docker-buildx:6   # pin major
    settings:
      repo: registry.example.com/<ns>/<name>
      registry: registry.example.com
      dockerfile: Dockerfile
      platforms: linux/arm64/v8                   # when agents are arm64; expand if needed
      auto_tag: true
      default_tag: rolling                # or latest
      tags:
        - ${CI_COMMIT_SHA}
      logins:
        - registry: registry.example.com
          username:
            from_secret: registry_username
          password:
            from_secret: registry_password
```

Common secret names in this environment:

- `registry_username` / `registry_password`
- Coolify: `woodpecker_coolify_api_token`, `coolify_project_uuid`

Multi-registry: use `logins:` list and comma-separated `repo` if needed (plugin
docs). Prefer one primary private registry for Coolify.

`dry_run: true` for PR-only build verification without push.

---

## Test / gate steps

If the repo has `mise.toml`, do **not** invent a second Go/Java/Node version
in the step image. Use the mise Woodpecker pattern in `skills/mise`
(wrapper or `mise exec -- make check`). Language-image snippets below are
the fallback when mise is not in the repo yet.

### Go

```yaml
  test:
    image: golang:1.24
    commands:
      - test -z "$$(gofmt -l .)" || (echo "gofmt needed:" && gofmt -l . && exit 1)
      - go vet ./...
      - go test ./...
```

Woodpecker substitutes `${CI_*}`. Shell vars and `$(...)` need `$$` so the
container shell sees a single `$`.

### Gradle / Quarkus

Every Java step, including the JVM test and the native Gradle build, runs as root. The build server workspace and the shared Gradle cache are not writable by the image default user. docker-buildx and curl steps do not set this.

Quarkus `%test` Dev Services starts Postgres through the Docker socket. The step container has no daemon of its own. Without the mount, Testcontainers fails with `NoSuchFileException (/var/run/docker.sock)` and Dev Services refuses to launch the datasource. Mount the agent socket and set `DOCKER_HOST`. A native build that skips tests does not need the socket. Copy the step from `references/templates.md` section 7.

```yaml
  test:
    # Must match tools.java in mise.toml.
    image: quay.io/quarkus/ubi-quarkus-mandrel-builder-image:25.0.3.0-Final-java25
    backend_options:
      docker:
        user: root
    commands:
      - ./gradlew test -Dquarkus.native.enabled=false
    volumes:
      - /home/quarkus/.gradle:/home/quarkus/.gradle
      - /var/run/docker.sock:/var/run/docker.sock
    environment:
      GRADLE_USER_HOME: /home/quarkus/.gradle
      DOCKER_HOST: unix:///var/run/docker.sock
```

- JVM test on pull request, push, and manual. The native Gradle build runs on push and manual. It is slow, so pull requests stay on the JVM gate.
- The native command sets `-Dquarkus.package.jar.enabled=false` together with `-Dquarkus.native.enabled=true`. Quarkus refuses to output both a native binary and a JAR: `Outputting both native and JAR packages is not currently supported`.

```yaml
  build-service:
    commands:
      - ./gradlew build -x test -Dquarkus.native.enabled=true -Dquarkus.package.jar.enabled=false -Dquarkus.native.additional-build-args-append=-march=armv8-a
```

- Before that native component's work is done, run the same build on the laptop. On macOS add `-Dquarkus.native.container-build=true`. Do not add `container-build` on this Linux agent. A JVM test is not that build. The gate is `patterns/app-layout.md`.
- The native image is published from this pipeline to the registry on push and manual.
- If the repo also has a UI or website image, those publish steps live in this same pipeline. Name them `publish-ui` and `publish-website`. `website/` is its own image. An existing `build-api` step stays until a human asks to rename it.
- Mount the Gradle cache volume when agents support it.
- Registry publish credentials use `ORG_GRADLE_PROJECT_registryUsername` and the matching password secret.

### More than one native build

One workflow runs on one agent. Steps in that file share that agent's memory, including steps that run in parallel. A native compile needs about 8 GB. When each agent runs one workflow at a time, set `WOODPECKER_MAX_WORKFLOWS` to 1.

When the repo has two or more Java native images, put each native compile in its own file under `.woodpecker/`. Woodpecker runs those workflows at the same time on different agents. Workflows share nothing, so the image publish for a binary stays in the same file as its compile.

Each native workflow sets `labels`. Every label must match an agent. Example roles are `native=true,role=native-api` and `native=true,role=native-worker`.

Give each native workflow a different `role`. Both also set `native: "true"`. The JVM check workflow sets only `native: "true"`, so either agent can run it. Two native workflows with the same `role` queue on one agent. A `role` no agent has never starts.

Native workflows `depends_on` the check workflow. The deploy workflow `depends_on` each native workflow. That name is the filename without `.yml`. A step `depends_on` cannot see another file.

One native image stays in a single `.woodpecker.yml`. Do not split that one compile across agents.

Example files: `check.yml`, `native-api.yml`, `native-worker.yml`, and `deploy.yml`.

```yaml
# .woodpecker/native-api.yml
labels:
  native: "true"
  role: native-api

when:
  event: [push, manual]

depends_on:
  - check
```

```yaml
# .woodpecker/native-worker.yml
labels:
  native: "true"
  role: native-worker

depends_on:
  - check
```

```yaml
# .woodpecker/deploy.yml
when:
  event: [push, manual]

depends_on:
  - native-api
  - native-worker
```

Keep the Gradle command this repo already uses. Do not add `container-build` on these Linux agents.

### Align with Makefile

If the repo has `make check`, either:

- Duplicate the same commands in Woodpecker (no Make required in image), or
- `commands: [make check]` when the image has Make + toolchain.

Keep both green or agents will trust the wrong gate.

---

## Secrets and trust

1. Store registry tokens as Woodpecker secrets; reference with `from_secret`.
2. Default: secrets unavailable on pull_request from untrusted sources. Do not
   redesign PR publish around weakening that.
3. Trusted / privileged plugins (docker-in-docker, buildx) need project trust
   settings on the Woodpecker server. Document agent requirements, do not
   silently assume every repo is trusted.
4. Never log secret values in `commands:`.

---

## File layout

| Path                | When                                                           |
|---------------------|----------------------------------------------------------------|
| `.woodpecker.yml`   | One workflow. One Java native image belongs here               |
| `.woodpecker/*.yml` | Several workflows. Required for two or more Java native images |

Older docs mentioned `.woodpecker/build.yml`; either layout works if Woodpecker
is configured to discover it. Prefer one clear entry and update AGENTS.md paths
when you move files.

---

## Deploy steps (Coolify)

When Coolify deploys images this pipeline publishes, add `coolify-deploy`. It runs on push and manual, after every publish step that exists. `depends_on` lists those steps. A service plus a UI depends on `publish-service` and `publish-ui`. Add `publish-website` when `website/` exists. An existing `publish-api` step stays in that list until a human asks to rename it. A pipeline whose only publish step is named `publish` lists that name instead. When native builds are separate workflows, that list is on the deploy file and the names are the workflow files. See "More than one native build".

Service keys and the Woodpecker 3.18 secret rule are in `patterns/app-layout.md`. If `COOLIFY_PROJECT_UUID` is empty or `skip`, print a skip line and exit 0. Woodpecker rejects an empty stored value, so store `skip`. A repository secret replaces a global secret of the same name. Both secret names must exist, and their event list must include `push` and `manual`, or a push or manual run fails before any step. The compose file sets `pull_policy: always` on every service.

```yaml
  coolify-deploy:
    image: curlimages/curl:latest
    commands:
      - |
        if [ -z "$${COOLIFY_PROJECT_UUID:-}" ] || [ "$${COOLIFY_PROJECT_UUID}" = "skip" ]; then
          echo "coolify_project_uuid is skip. Skipping Coolify deploy."
          exit 0
        fi
        curl -fsS -X GET "http://coolify.example.com:8000/api/v1/deploy?uuid=$${COOLIFY_PROJECT_UUID}&force=true" \
          -H "Authorization: bearer $${COOLIFY_API_TOKEN}"
    environment:
      COOLIFY_API_TOKEN:
        from_secret: woodpecker_coolify_api_token
      COOLIFY_PROJECT_UUID:
        from_secret: coolify_project_uuid
    depends_on: [publish-service, publish-ui]
    when:
      event: [push, manual]
```

Use `$$` so the container shell sees `$`. Copy this step from `references/templates.md` section 3. Change `depends_on` to the publish steps this repo actually has.

---

## Anti-patterns (seen in the wild)

1. **Hardcoded version tags** that make every build claim to be `v1.0.1`.
2. **Publish on PR** with the same tags as main.
3. **No tests** before pushing backup/auth images.
4. **Copy-paste step names** from another repo.
5. **Unpinned plugins** that break on a major plugin release.
6. **Dual CI** (Woodpecker + GHA) with different versioning rules and no doc.
7. **Only `latest`**, so rollbacks require archaeology.
8. **Editing the pipeline to release** instead of tagging git.
9. **Two native compiles in one workflow.** They share one agent's memory.

---

## Agent heuristics

1. Read existing `.woodpecker*` and sibling pipelines before inventing secret or
   registry names.
2. Prefer updating an existing file over adding a second conflicting workflow.
3. When modernizing: remove hardcoded SemVer tags; add `test` + `auto_tag`/SHA.
4. After changes, restate the tag matrix for push vs tag vs PR in the reply.
5. If the repo has `make release`, document that it must run on a **clean** tree
   and that Woodpecker reacts to the **pushed git tag**.
6. Do not commit or push tags unless the user asks; the skill authors CI config.
7. If the repo has (or should have) `mise.toml`, follow `skills/mise`
   for the test/gate step. Do not leave a language image that disagrees with
   the pin.
8. If the repo builds two or more Java native images, follow "More than one native build". Do not add a second native compile to the same workflow file.

---

## Verification checklist

- [ ] PR runs tests, does not push production tags
- [ ] Push to main publishes rolling + immutable SHA (if image repo)
- [ ] `git tag vX.Y.Z` produces SemVer image tags (if auto_tag)
- [ ] No hardcoded app version in YAML
- [ ] Plugin image major pinned
- [ ] Secrets only via `from_secret`
- [ ] Step names match the product
- [ ] AGENTS/README describe events and how to release
- [ ] Local `make check` (if any) matches CI gate intent
- [ ] If `mise.toml` exists: test step uses mise or an image tag that matches the pin
- [ ] Builder matches `patterns/app-layout.md` (no image pipeline for a lone non-Java website or UI)
- [ ] A Java native image, and every sibling image, publishes to the registry
- [ ] Coolify webhook depends on every publish step that exists
- [ ] Compose service keys are `service`, `ui`, and `website` for the directories that exist. An existing `api` key stays until a human asks to rename it
- [ ] `publish-website` exists when `website/` exists, and that image is not the UI image
- [ ] Coolify deploy exits 0 when the UUID is `skip`, both Coolify secret names exist, and those secrets allow `push` and `manual`
- [ ] Compose services that pull the images set `pull_policy: always`
- [ ] Java steps, including the native build, set `backend_options.docker.user` to `root`
- [ ] A Quarkus Dev Services test step mounts `/var/run/docker.sock` and sets `DOCKER_HOST`
- [ ] A native Quarkus Gradle build sets `quarkus.package.jar.enabled` to false
- [ ] A change to a Java native component has a successful native build on the laptop (`patterns/app-layout.md`)
- [ ] Two or more Java native images are separate workflows, each on a different agent `role` (`check.yml`, `native-api.yml`, `native-worker.yml`, `deploy.yml`)

---

## References in this skill

| File                       | Content                                                                           |
|----------------------------|-----------------------------------------------------------------------------------|
| `references/versioning.md` | Tag matrix, auto_tag details, release checklist                                   |
| `references/templates.md`  | Copy-paste pipelines (Go image, multi-step, Coolify)                              |
| `skills/mise`              | Toolchain pins; Woodpecker test steps via mise                                    |
| `patterns/app-layout.md`   | Directories, builder, service keys, step names, Coolify skip, laptop native build |

## Examples

| Where                                                                 | Notes                                         |
|-----------------------------------------------------------------------|-----------------------------------------------|
| [database-s3-backup](https://github.com/mikeleitz/database-s3-backup) | Go gate, `auto_tag`, SHA, private registry    |
| `references/templates.md` section 1                                   | One Go image: test, then publish              |
| `references/templates.md` section 8                                   | Two native images on two agents, then Coolify |
| `patterns/woodpecker.yml`                                             | Short pipeline with example hosts             |

When the user asks for Woodpecker CI, image tagging, or `/woodpecker`, follow
this skill end to end.
