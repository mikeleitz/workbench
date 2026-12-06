# Woodpecker pipeline templates

Copy the closest template and replace registry paths, platforms, and secrets.
Prefer pinning `plugin-docker-buildx` major.

---

## 1) Go service: test + private image (preferred small-app shape)

Reference: [database-s3-backup](https://github.com/mikeleitz/database-s3-backup).

```yaml
# <project>: Woodpecker CI
#
# - PR/push/tag/manual: test gate
# - push/tag/manual: publish image
# - Tags from git (auto_tag + SHA), not hardcoded versions
#
# Secrets: registry_username, registry_password

when:
  event:
    - push
    - pull_request
    - tag
    - manual
  branch:
    - main

steps:
  test:
    image: golang:1.24
    commands:
      - test -z "$$(gofmt -l .)" || (echo "gofmt needed:" && gofmt -l . && exit 1)
      - go vet ./...
      - go test ./...
    when:
      event: [push, pull_request, tag, manual]

  publish:
    image: woodpeckerci/plugin-docker-buildx:6
    settings:
      repo: registry.example.com/ns/<name>
      registry: registry.example.com
      dockerfile: Dockerfile
      platforms: linux/arm64/v8
      auto_tag: true
      default_tag: rolling
      tags:
        - ${CI_COMMIT_SHA}
      logins:
        - registry: registry.example.com
          username:
            from_secret: registry_username
          password:
            from_secret: registry_password
    depends_on: [test]
    when:
      event: [push, tag, manual]
```

---

## 2) Continuous deploy: SHA + latest

```yaml
when:
  event: [push, pull_request, manual]
  branch: main

steps:
  test:
    image: golang:1.24   # or language image
    commands:
      - go test ./...
    when:
      event: [push, pull_request, manual]

  publish:
    image: woodpeckerci/plugin-docker-buildx:6
    settings:
      registry: registry.example.com
      repo: registry.example.com/ns/<name>
      dockerfile: Dockerfile
      platforms: linux/arm64/v8
      tags: ${CI_COMMIT_SHA},latest
      logins:
        - registry: registry.example.com
          username:
            from_secret: registry_username
          password:
            from_secret: registry_password
    depends_on: [test]
    when:
      event: [push, manual]
```

---

## 3) With Coolify deploy webhook

Runs after the publish steps that exist. The `depends_on` list below is a service image plus a UI image. Add `publish-website` when `website/` exists. An existing `publish-api` step stays in that list until a human asks to rename it. A step named `publish` is listed under that name instead. The value `skip` skips the call. Woodpecker rejects an empty stored value. A repository secret replaces a global secret of the same name. Both secret names must exist on a push or manual run, and their event list must include `push` and `manual`. The rule is `patterns/app-layout.md`.

```yaml
  coolify-deploy:
    image: curlimages/curl:latest
    commands:
      - |
        if [ -z "$${COOLIFY_PROJECT_UUID:-}" ] || [ "$${COOLIFY_PROJECT_UUID}" = "skip" ]; then
          echo "coolify_project_uuid is skip. Skipping Coolify deploy."
          exit 0
        fi
        curl -fsS -X POST "http://coolify.example.com:8000/api/v1/deploy?uuid=$${COOLIFY_PROJECT_UUID}&force=true" \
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

---

## 4) Multi-image library (auto_tag each)

```yaml
when:
  event: [push, pull_request, tag, manual]
  branch: main

steps:
  build-and-push-foo:
    image: woodpeckerci/plugin-docker-buildx:6
    settings:
      repo: registry.example.com/ns/foo
      registry: registry.example.com
      dockerfile: foo/Dockerfile
      platforms: linux/arm64/v8
      auto_tag: true
      logins:
        - registry: registry.example.com
          username:
            from_secret: registry_username
          password:
            from_secret: registry_password
    when:
      event: [push, tag, manual]
```

Add a shared test step if the repo has tests; otherwise document that images are
Dockerfile-only.

---

## 5) PR dry-run build (optional)

```yaml
  build-pr:
    image: woodpeckerci/plugin-docker-buildx:6
    settings:
      repo: registry.example.com/ns/<name>
      dockerfile: Dockerfile
      platforms: linux/arm64/v8
      dry_run: true
    when:
      event: [pull_request]
```

No registry login required if dry_run never pushes (confirm plugin version
behavior if login is still demanded).

---

## 6) Tag-only SemVer publish (stricter)

When main should not move rolling tags, only releases:

```yaml
  publish-release:
    image: woodpeckerci/plugin-docker-buildx:6
    settings:
      repo: registry.example.com/ns/<name>
      registry: registry.example.com
      auto_tag: true
      # omit default_tag rolling name if you do not want latest on release
      tags:
        - ${CI_COMMIT_SHA}
      logins:
        - registry: registry.example.com
          username:
            from_secret: registry_username
          password:
            from_secret: registry_password
    depends_on: [test]
    when:
      event: tag
      ref: refs/tags/v*
```

Pair with a separate main publish step if you still want continuous images.

---

## 7) Quarkus Dev Services test

The JVM test starts Postgres with Dev Services. The step has no Docker daemon. Mount the agent socket or Testcontainers fails with `NoSuchFileException (/var/run/docker.sock)` and Dev Services does not launch the datasource. Run the step as root. A native build that skips tests does not mount the socket. The image tag must match `tools.java` in `mise.toml`. The native build on the same image also passes `-Dquarkus.package.jar.enabled=false`. Without that flag Quarkus fails with `Outputting both native and JAR packages is not currently supported`.

```yaml
  build-service:
    commands:
      - ./gradlew build -x test -Dquarkus.native.enabled=true -Dquarkus.package.jar.enabled=false -Dquarkus.native.additional-build-args-append=-march=armv8-a
```

An existing step named `build-api` stays until a human asks to rename it.

```yaml
  test:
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
    when:
      event: [push, pull_request, manual]
```

---

## 8) Two or more Java native images

One workflow is one agent. Put each native compile in its own file under `.woodpecker/` and pin a different `role`. The JVM check sets only `native: "true"`. The deploy file `depends_on` those workflow names. The rule is the woodpecker skill, "More than one native build". Example files: `check.yml`, `native-api.yml`, `native-worker.yml`, and `deploy.yml`.

```yaml
# .woodpecker/native-api.yml
labels:
  native: "true"
  role: native-api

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

---

## 9) jf version file (`tags_file`)

Use this when `make release` writes version files and does not push a git tag. Events are `push`, `pull_request`, and `manual`. Do not list `tag`. jf pushes the commit and the tag separately. A tag event would build and deploy twice. A `branch: main` filter does not stop a tag push.

`check-release-version` reads the version file, requires stable SemVer, checks each Dockerfile `ARG` that must match, and writes `.tags`. The four lines are the commit SHA, `latest`, `X.Y.Z`, and `vX.Y.Z`. Add `.tags` to `.gitignore`. Publish sets `tags_file: .tags` and does not set `auto_tag`. A pull request runs the check and the test. Native build, publish, and Coolify run on push and manual only. Coolify is `POST` with `force=true`. UUID `skip` exits 0. Copy that step from section 3. A short copy is `patterns/woodpecker-jf.yml`.

If `CI_COMMIT_TAG` is set, `${CI_COMMIT_TAG#v}` must equal the version file. A module version file uses that path instead of root `VERSION`. The argument name is the one the Dockerfile already has (`ARG VERSION` below). Check every Dockerfile that bakes the version.

```yaml
# Events: push, pull_request, manual. No tag event.
# Image tags: SHA, latest, X.Y.Z, vX.Y.Z from VERSION.
# .tags is gitignored.
# Secrets: registry_username, registry_password,
#          woodpecker_coolify_api_token, coolify_project_uuid.

when:
  event: [push, pull_request, manual]
  branch: main

steps:
  check-release-version:
    image: alpine:3.22
    commands:
      - |
        set -eu
        version=$(cat VERSION)
        printf '%s\n' "$version" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
        grep -Fqx "ARG VERSION=$version" Dockerfile
        if [ -n "$${CI_COMMIT_TAG:-}" ]; then
          test "$${CI_COMMIT_TAG#v}" = "$version" || { echo 'Release tag disagrees with VERSION'; exit 1; }
        fi
        printf '%s\n' "$CI_COMMIT_SHA" latest "$version" "v$version" > .tags
    when:
      event: [push, pull_request, manual]

  test:
    image: golang:1.24
    commands:
      - go test ./...
    depends_on: [check-release-version]
    when:
      event: [push, pull_request, manual]

  publish:
    image: woodpeckerci/plugin-docker-buildx:6
    settings:
      repo: registry.example.com/ns/<name>
      registry: registry.example.com
      dockerfile: Dockerfile
      platforms: linux/arm64/v8
      tags_file: .tags
      logins:
        - registry: registry.example.com
          username:
            from_secret: registry_username
          password:
            from_secret: registry_password
    depends_on: [test]
    when:
      event: [push, manual]
```

The Coolify step is section 3. Keep `POST` and `force=true`.

---

## Shell dollar escaping reminder

| Want in container                         | Write in YAML commands                  |
|-------------------------------------------|-----------------------------------------|
| `${CI_COMMIT_SHA}` expanded by Woodpecker | `${CI_COMMIT_SHA}` in plugin `settings` |
| Shell `$(gofmt -l .)`                     | `$$(gofmt -l .)` in `commands`          |
| Shell `$COOLIFY_API_TOKEN`                | `$${COOLIFY_API_TOKEN}` in `commands`   |
