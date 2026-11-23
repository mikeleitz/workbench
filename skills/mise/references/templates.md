# mise templates

Copy the closest snippet and replace tool names and versions from the
repo's existing manifests. Do not leave `latest` in committed project
files.

---

## Root `mise.toml` (Go)

```toml
#:schema https://mise.jdx.dev/schema/mise.json

[settings]
lockfile = true

[tools]
go = "1.24"
```

```sh
mise use go@1.24
mise lock --platform linux-arm64,linux-x64,macos-arm64
mise install --locked
```

---

## Root `mise.toml` (Quarkus / Mandrel)

Match the Woodpecker Mandrel builder tag already in the repo.

```toml
#:schema https://mise.jdx.dev/schema/mise.json

[settings]
lockfile = true

[tools]
java = "mandrel-25.0.3.0-Final+java25"
```

JVM gates: `mise exec -- ./gradlew test` (or `make check`).
Native steps: keep `ubi-quarkus-mandrel-builder-image:25.0.3.0-Final-java25`, set `backend_options.docker.user` to `root`, and set `quarkus.package.jar.enabled` to false.
A Dev Services Postgres test also mounts `/var/run/docker.sock` and sets `DOCKER_HOST`. See the woodpecker skill, templates section 7.

---

## Root `mise.toml` (Node)

```toml
#:schema https://mise.jdx.dev/schema/mise.json

[settings]
lockfile = true

[tools]
node = "22"
```

---

## Gitignore additions

```gitignore
mise.local.toml
mise.local.lock
.mise/
```

---

## Woodpecker test: committed wrapper (preferred)

Generate:

```sh
mise generate install-script -l -w
```

Commit `bin/mise`. Ignore `.mise/`.

```yaml
  test:
    image: debian:bookworm-slim
    commands:
      - apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar git make
      - ./bin/mise trust
      - ./bin/mise install --locked
      - ./bin/mise exec -- make check
    when:
      event: [push, pull_request, tag, manual]
```

If the repo has no Makefile, replace `make check` with the same commands
Woodpecker already ran (`go test ./…`, `./gradlew test`, …).

---

## Woodpecker test: installer in the step

```yaml
  test:
    image: debian:bookworm-slim
    environment:
      MISE_INSTALL_PATH: /usr/local/bin/mise
      # Pin a known mise release; bump deliberately.
      # MISE_VERSION: v2026.9.8
    commands:
      - apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar git make
      - curl -fsSL https://mise.run | sh
      - mise trust
      - mise install --locked
      - mise exec -- make check
    when:
      event: [push, pull_request, tag, manual]
```

---

## Woodpecker test: language image fallback

Only when mise cannot be installed on the agent. Tag **must** equal
`mise.toml`. Update both in the same commit.

```yaml
  # Must match tools.go in mise.toml
  test:
    image: golang:1.24
    commands:
      - test -z "$$(gofmt -l .)" || (echo "gofmt needed:" && gofmt -l . && exit 1)
      - go vet ./...
      - go test ./...
    when:
      event: [push, pull_request, tag, manual]
```

---

## AGENTS.md blurb

```markdown
## Tool versions

Toolchain versions are pinned in `mise.toml` (lockfile: `mise.lock`).

```bash
mise install
mise exec -- make check
```

Do not install Go, Java, Node, or Python from Homebrew or the IDE when
mise already provides them. IntelliJ uses the Mise plugin. Neovim uses
mise shims from the user nvim config.
```
