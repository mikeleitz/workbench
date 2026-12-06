---
name: mise
description: >
  Pin development tool and SDK versions with mise (mise.toml plus lockfile)
  in every repo that uses a mise-versionable toolchain. Wire IntelliJ and
  Neovim to those versions instead of IDE or OS defaults, and make Woodpecker
  test steps install and run through mise where possible. Use when adding
  mise.toml, pinning Go Java Node Python Gradle restic, IDE SDK mismatch,
  Woodpecker language images, toolchain versions, or /mise.
metadata:
  short-description: "Pin tool versions with mise"
---

# /mise: Pin tool and SDK versions with mise

mise is the **project source of truth** for language runtimes and other
versionable dev tools (Go, Java, Node, Python, Gradle, restic, Terraform,
and anything in the [mise registry](https://mise.jdx.dev/registry.html)).

If a repo uses at least one tool mise can version, the repo **gets a
`mise.toml`**. IntelliJ, Neovim, the local shell, and Woodpecker test
steps follow that file. They do not pick Homebrew, the OS, or an IDE
download on their own.

**This is not app/image versioning.** Product and image versions stay with
the repo release. A jf repo publishes image tags from the committed version
file. A legacy repo uses Woodpecker `auto_tag` on the git tag. See the
woodpecker skill in this shelf (`skills/woodpecker`).
mise owns **toolchain** versions.

**This is not a second task runner.** Makefiles stay the human command
surface (the create-makefile skill, `skills/create-makefile`). Do not migrate `make check`
into `[tasks]` unless the user asks.

**Writing style:** No em dashes and no en dashes in comments or help text.

**Official docs:**

- Getting started: https://mise.jdx.dev/getting-started.html
- Configuration: https://mise.jdx.dev/configuration.html
- Lockfile: https://mise.jdx.dev/dev-tools/mise-lock.html
- IDE: https://mise.jdx.dev/ide-integration.html
- CI: https://mise.jdx.dev/continuous-integration.html
- Registry: https://mise.jdx.dev/registry.html

**Machine defaults to set once:**

| Piece                      | Where                                                    |
|----------------------------|----------------------------------------------------------|
| Global tools               | `~/.config/mise/config.toml`                             |
| Login / GUI shims          | `eval "$(mise activate zsh --shims)"` in `~/.zprofile`   |
| Interactive hook-env       | `eval "$(mise activate zsh)"` in `~/.zshrc`              |
| Neovim shims + `JAVA_HOME` | `~/.config/nvim/lua/plugins/mise.lua`                    |
| IntelliJ plugin            | Marketplace "Mise" (plugin id `24904-mise`)              |

Project files override the global config. Do not copy global `"latest"`
into a repo.

---

## Procedure

1. **Decide if the repo needs mise.** If any real toolchain is in the
   registry (or a supported backend), add mise. Skip only the cases in
   When to skip.

2. **Survey version sources already in the tree:**
   - Language manifests: `go.mod` (`toolchain` / `go` line),
     `package.json` `engines`, Gradle Java toolchain, `pyproject.toml`,
     `Cargo.toml`
   - CI: `.woodpecker.yml` `image:` tags (`golang:1.24`, Mandrel, …)
   - Dockerfiles (`FROM golang:…`) as a clue, not as the mise source
   - Idiomatic files (`.nvmrc`, `.java-version`, `.tool-versions`)
   - Global `~/.config/mise/config.toml` (personal default only)

3. **Write `mise.toml` at the repo root.** Pin the series the project
   actually needs. Enable the lockfile setting. Run `mise install` then
   `mise lock` (or `mise use` which writes config and installs).

4. **Commit `mise.toml` and `mise.lock`.** Gitignore local overrides.
   Optionally commit `bin/mise` (install wrapper) for Woodpecker.

5. **Point Woodpecker test/gate steps at mise** when the step runs the
   language toolchain. Leave docker-buildx and curl deploy steps alone.

6. **Wire IDEs.** IntelliJ: Mise plugin + project SDK from `mise.toml`.
   Neovim: shims already on PATH via the nvim plugin; do not add a
   per-repo nvim config.

7. **Document in `AGENTS.md` / README:** versions live in `mise.toml`;
   `mise install` after clone; `make check` (or equivalent) is the gate.

8. **Verify** from the repo root (checklist below). Report which tools
   were pinned, what CI changed, and any IDE follow-up.

---

## When to skip

Skip a `mise.toml` when **none** of the repo's tools are versionable by
mise in a useful way:

- Coolify deployment repo: compose + env only, no app source
- Docs-only or markdown-only trees
- Pipeline that is only `plugin-docker-buildx` / curl, no language gate
- Tool is an OS package or Homebrew cask mise cannot replace cleanly
  (example: a profile wrapper installed by the OS package manager; restic itself
  **is** a mise tool)

If one tool qualifies, add mise for that tool. Do not wait for a second.

---

## First principles

1. **One toolchain source per repo.** `mise.toml` (plus `mise.lock`) is
   the pin. Woodpecker language images, IntelliJ SDKs, and nvim runtimes
   follow it. Do not leave `golang:1.24` in CI and `go = "1.22"` in mise.

2. **If mise can version it, mise versions it.** Languages, JDKs, Node,
   Gradle, CLIs in the registry. Confirm with `mise registry <name>`.

3. **Project pins are conservative. Global may float.** Repos pin a
   series (`"1.24"`, `"22"`, `"temurin-21"`). Do not write `latest` into
   a committed `mise.toml`. Global `~/.config/mise/config.toml` may use
   `latest` for personal defaults.

4. **IDEs consume mise. They do not own versions.** IntelliJ must not
   Download JDK / vendor a second Go SDK. Neovim must not let Mason
   install a competing `go` / `node` / `python` / `java` runtime.

5. **CI test steps use the same pin as local.** Prefer `mise exec --`
   (or `./bin/mise exec --`) over a language image whose tag is a second
   source of truth.

6. **Product versions stay with the release.** mise does not replace the
   version file, SemVer tags, `tags_file`, or image `auto_tag`.

7. **Make remains the command surface.** `make check` should work in a
   mise-activated shell. CI wraps that with `mise exec` so the image
   does not need an interactive hook.

8. **Specialized builder images stay specialized.** Quarkus native /
   Mandrel steps may keep
   `ubi-quarkus-mandrel-builder-image:…`. Still declare the matching
   `java` (and `gradle` if used) in `mise.toml` for local and JVM gates.

---

## Hard rules

### Must

| #  | Rule                                                                                  |
|----|---------------------------------------------------------------------------------------|
| 1  | Add root `mise.toml` when any repo tool is mise-versionable                           |
| 2  | Pin a version series, not `latest`, in committed project config                       |
| 3  | Set `[settings] lockfile = true`, commit `mise.lock` with `mise.toml`                 |
| 4  | Gitignore `mise.local.toml`, `mise.local.lock`, and `.mise/`                          |
| 5  | Woodpecker **test/gate** steps that compile or test use mise (or match the pin)       |
| 6  | After clone, `mise trust` (CI) then `mise install --locked`                           |
| 7  | IntelliJ project SDK / Gradle JVM come from mise (plugin or explicit mise path)       |
| 8  | Document the pin in `AGENTS.md` or README                                             |
| 9  | Keep Makefile gates; run them under mise in CI                                        |

### Must not

| #  | Anti-pattern                                                                          |
|----|---------------------------------------------------------------------------------------|
| 1  | `latest` in a committed project `mise.toml`                                           |
| 2  | Second pin in Woodpecker (`image: golang:1.24`) that disagrees with `mise.toml`       |
| 3  | Letting IntelliJ download a JDK or set a Homebrew SDK while mise has the tool         |
| 4  | Per-repo nvim config that duplicates `~/.config/nvim/lua/plugins/mise.lua`            |
| 5  | Replacing `make check` with mise `[tasks]` unprompted                                 |
| 6  | Adding mise to Coolify compose-only stacks                                            |
| 7  | Committing `mise.local.toml` or `.mise/` installs                                     |
| 8  | Copying global Mandrel / Android SDK pins into a repo that does not use them          |
| 9  | Using the `jdxcode/mise` Docker Hub image (upstream marks it internal)                |

---

## Project `mise.toml`

Prefer `mise.toml` at the repo root (not `.tool-versions`, not only
`.nvmrc`). Optional schema comment for editors:

```toml
#:schema https://mise.jdx.dev/schema/mise.json

[settings]
lockfile = true

[tools]
go = "1.24"
```

Create and install together:

```sh
mise use go@1.24          # writes mise.toml and installs
mise lock                 # resolve + checksums into mise.lock
mise install --locked
```

Inspect:

```sh
mise config ls
mise ls --current
mise which go
mise exec -- go version
```

### What to pin (detect, then add)

| Repo signal                           | mise tool    | Pin shape                                   |
|---------------------------------------|--------------|---------------------------------------------|
| `go.mod`                              | `go`         | `"1.24"` (match `go` / `toolchain`)         |
| `package.json`                        | `node`       | `"22"` or `"22.12"`                         |
| npm/pnpm/yarn as the package CLI      | `npm`/`pnpm` | series used by the lockfile                 |
| `build.gradle*`, `pom.xml`            | `java`       | vendor-qualified (`temurin-21`, Mandrel)    |
| Gradle wrapper present                | `java`       | required; pin `gradle` only without wrapper |
| `pyproject.toml`, `requirements*.txt` | `python`     | `"3.13"`                                    |
| `Cargo.toml`                          | `rust`       | `"1.85"` or the edition's rustc             |
| `*.tf`                                | `terraform`  | `"1.9"`                                     |
| restic mentioned / used               | `restic`     | `"0.18"` (not `latest`)                     |

Confirm shorthand with `mise registry <name>` before writing. Java needs
a **vendor prefix** (`temurin-21`, `mandrel-25.0.3.0-Final+java25`).
Bare `java = "21"` uses mise's shorthand vendor (openjdk).

Read `go.mod` / Gradle toolchain / `engines` first. Align the pin with
what the code already requires. Do not "upgrade" the language in the
same change unless the user asked.

### Lockfile

```toml
[settings]
lockfile = true
```

```sh
mise lock
mise lock --platform linux-arm64,linux-x64,macos-arm64   # when CI arch differs from the laptop
mise install --locked
```

When CI is **linux/arm64** and the laptop is not, include that platform
in the lockfile or CI will resolve unlocked on first run.

Commit `mise.lock`. After changing `[tools]`, regenerate the lockfile
and run the project gate before committing.

### Gitignore

```gitignore
mise.local.toml
mise.local.lock
.mise/
```

Do **not** ignore `mise.toml` or `mise.lock`. If you commit
`bin/mise` from `mise generate install-script -l -w`, keep ignoring
`.mise/` (localized installs and cache).

### Local overrides

Personal extras go in `mise.local.toml` (gitignored). Do not put required
team/CI tools there.

### Idiomatic version files

Do not add `.nvmrc` / `.java-version` / `.tool-versions` as a second pin.
If one already exists, either:

- migrate the version into `mise.toml` and remove the old file, or
- leave it only when a non-mise teammate still needs it, and keep the
  values identical.

---

## IntelliJ (and other JetBrains IDEs)

**Goal:** Project SDK, Gradle JVM, Go SDK, and Node interpreter are the
mise installs for this repo. Not a bundled JetBrains runtime, not
Homebrew, not `/usr/bin`.

### Plugin (required)

Install **Mise** from the Marketplace (plugin id `24904-mise`,
https://github.com/134130/intellij-mise). It can:

- Set project SDKs from `mise.toml` for `java`, `go`, `node`, `deno`,
  `ruby` (Python: `uv` only)
- Inject mise `[env]` into supported run configurations
- List and run mise tasks

After opening a repo with `mise.toml`: trust the project if prompted,
confirm Settings → Tools → Mise, then check Project Structure → SDK.

### GUI PATH (required for non-terminal launches)

JetBrains apps started from macOS do **not** load `~/.zshrc`. Shims must
be on the **login** PATH.

Canonical line for `~/.zprofile`:

```sh
eval "$(mise activate zsh --shims)"
```

If `mise` is not on PATH yet:

```sh
eval "$($HOME/.local/bin/mise activate zsh --shims)"
```

Restart IntelliJ after changing `~/.zprofile`. A full logout may be
needed if the desktop session cached the old PATH.

If shims are already in `~/.zprofile`, do not edit the user's shell rc
unless the user asked or the mismatch is the task. Restart IntelliJ after PATH changes.

### Manual fallback if the plugin misses a tool

```sh
mise where java
mise where go
mise which node
```

On macOS, some JDKs live at `$(mise where java)/Contents/Home`. Point
IntelliJ at that `Home` directory (the one that contains `bin/java`).

Gradle:

```properties
org.gradle.java.installations.fromEnv=JAVA_HOME
```

Run Gradle through mise so `JAVA_HOME` is set:

```sh
mise exec -- ./gradlew test
```

Stop an old Gradle daemon after changing JDKs: `mise exec -- ./gradlew --stop`.

### Must not (IntelliJ)

- Enable "Download JDK" when mise already has Java for the project
- Commit machine-specific JDK table paths that point at Homebrew or
  `~/Library/Java`
- Use a Project SDK named something like "1.8" / "Homebrew OpenJDK"
  while `mise.toml` pins another series

---

## Neovim

**Goal:** LSP, formatters, and `:terminal` use mise shims for runtimes.
Mason may install **language servers** (`gopls`, `lua_ls`). It must not
install a second **Go / Node / Python / Java runtime**.

Example user config (`~/.config/nvim/lua/plugins/mise.lua`):

```lua
vim.env.PATH = vim.env.HOME .. "/.local/share/mise/shims:" .. (vim.env.PATH or "")

local home = vim.fn.trim(vim.fn.system("mise where java 2>/dev/null"))
if home ~= "" then
  if vim.fn.isdirectory(home .. "/Contents/Home") == 1 then
    home = home .. "/Contents/Home"
  end
  if vim.fn.executable(home .. "/bin/java") == 1 then
    vim.env.JAVA_HOME = home
  end
end

return {}
```

Do **not** copy this into a repo. Fix the user nvim config only when
the user asked or shims are missing.

Checks from a repo directory:

```sh
mise which go
mise exec -- go version
```

Inside nvim: `:echo $PATH` should start with `~/.local/share/mise/shims`.
`:echo $JAVA_HOME` should be the mise JDK when Java is configured.

If `gopls` or `jdtls` still uses the wrong runtime, the language server
was started before shims were on PATH. Restart the LSP (or nvim) from
the project directory after `mise install`.

Optional: Treesitter highlighting for `mise.toml` run blocks is in the
[neovim cookbook](https://mise.jdx.dev/mise-cookbook/neovim.html). Not
required for version control.

---

## Woodpecker

Full pipeline shape, publish tags, and secrets stay in
the woodpecker skill (`skills/woodpecker`). This section only covers **toolchain
install in test/gate steps**.

### Where mise applies

| Step kind                        | Use mise?                                                                                              |
|----------------------------------|--------------------------------------------------------------------------------------------------------|
| `test` / `check` / JVM `gradlew` | Yes. Dev Services Postgres also mounts the Docker socket (woodpecker skill)                            |
| Native Quarkus / Mandrel builder | No mise. Keep the Mandrel image. Set docker user `root` and disable the JAR package (woodpecker skill) |
| `plugin-docker-buildx`           | No                                                                                                     |
| Coolify curl deploy              | No                                                                                                     |
| Coolify compose-only repo        | No pipeline, no mise                                                                                   |

### Preferred: wrapper + `mise exec`

Generate once on a machine that has mise:

```sh
mise generate install-script -l -w
```

Commit `bin/mise`. Keep `.mise/` gitignored.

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

Add OS packages the toolchain needs (example: `gcc` / `libc6-dev` if a
tool compiles from source). Go, Node, and most JDKs are prebuilt.

Pin the wrapper's mise release by regenerating `bin/mise` deliberately,
or set `MISE_VERSION` in the step environment.

Woodpecker YAML: shell `$(…)` and `$VAR` need `$$` in `commands:`.

### Acceptable: install mise in the step (no wrapper)

Tiny repos that should not grow a `bin/` tree:

```yaml
  test:
    image: debian:bookworm-slim
    environment:
      MISE_INSTALL_PATH: /usr/local/bin/mise
    commands:
      - apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar git make
      - curl -fsSL https://mise.run | sh
      - mise trust
      - mise install --locked
      - mise exec -- make check
```

Prefer setting `MISE_VERSION` so the installer is not floating `latest`.

### Acceptable fallback: language image that **matches** the pin

When bootstrap is too heavy or the agent cannot install mise, keep a
language image whose tag equals `mise.toml`:

```yaml
  # Must match tools.go in mise.toml
  test:
    image: golang:1.24
```

Put that comment on the image line. If the pin moves, the image tag
moves in the same change. This is a last resort, not the default for
new pipelines.

### Must not (Woodpecker)

- `image: golang:1.25` while `mise.toml` has `go = "1.24"`
- Interactive `mise activate` in CI
- The Hub image `jdxcode/mise` (upstream: internal, do not use)
- Forcing mise into docker-buildx or Mandrel native builder steps

### Cache (optional)

If the agent allows host or named volumes, cache mise installs the same
way a build cache is mounted on the agent. Example:

```yaml
    environment:
      MISE_DATA_DIR: /mise
      MISE_CACHE_DIR: /mise/cache
    volumes:
      - /var/cache/woodpecker/mise:/mise
```

A cache is an optimization. `mise install --locked` must still succeed
with an empty cache.

Copy-paste snippets: `references/templates.md`.

---

## Stack playbooks

### Go

```toml
[settings]
lockfile = true

[tools]
go = "1.24"
```

Match `go 1.24` / `toolchain go1.24.x` in `go.mod`. Woodpecker test:
`mise exec -- make check` (fmt, vet, test). IntelliJ/GoLand: Mise plugin
sets the Go SDK. nvim `gopls` uses shim `go`.

### Gradle / Quarkus

```toml
[tools]
java = "mandrel-25.0.3.0-Final+java25"
```

Use the same Mandrel/Java series the Woodpecker builder image already
pins. JVM `./gradlew` gates can use
mise. Native image steps keep
`ubi-quarkus-mandrel-builder-image:…`. The native Gradle command sets
`quarkus.package.jar.enabled` to false. Before work on that native
component is done, build it on the laptop. The command is in
`patterns/app-layout.md`. A test that starts Postgres with
Dev Services mounts the Docker socket. Both CI steps are in the woodpecker
skill. IntelliJ: Mise plugin for the project JDK; do not download a
second JetBrains JDK.

### Node

```toml
[tools]
node = "22"
```

Prefer the major (or major.minor) the repo's lockfile and `engines`
support. Do not treat `engines.node = ">=22"` as a mise version; pick
an explicit 22 series.

### Python

```toml
[tools]
python = "3.13"
```

Application deps stay in `uv.lock` / `requirements.txt`. mise pins the
interpreter only.

### CLI-only (restic, terraform, jq)

Pin the CLI the repo wraps. A profile wrapper can stay an OS package.
The tool it wraps belongs in `mise.toml`.

---

## Heuristics for agents

1. **Read before write.** Open `mise.toml`, `go.mod`, Gradle Java,
   Woodpecker `image:`, and `~/.config/mise/config.toml`.

2. **Skip Coolify compose-only.** No fake toolchain.

3. **Do not upgrade languages** while adding mise unless asked. Copy the
   version the repo already builds with.

4. **Touch Woodpecker test steps** in the same change as `mise.toml`
   when a pipeline exists. Leave publish plugin steps alone.

5. **Do not rewrite nvim or zsh** for a normal repo add. Point at the
   existing machine config. Edit those files only when the task is IDE
   or shell setup.

6. **Report the pin matrix:** tool → version → local command → CI
   image/step.

7. **If `mise registry` has no shorthand,** use an explicit backend
   (`aqua:`, `github:`) only when the user needs that tool pinned.

8. **Trust:** CI runs `mise trust` (or `./bin/mise trust`) on the
   committed config. Do not disable paranoid checks globally.

---

## Verification checklist

- [ ] `mise.toml` exists at repo root (or skip reason recorded)
- [ ] No `latest` in committed `[tools]`
- [ ] `mise.lock` committed; `mise install --locked` works
- [ ] `mise ls --current` shows the intended versions from the repo
- [ ] `mise exec -- make check` (or the real gate) passes
- [ ] `mise.local.toml` and `.mise/` gitignored
- [ ] Woodpecker test step uses mise **or** an image tag that matches
      the pin, with a comment
- [ ] Publish/Mandrel/deploy steps unchanged unless they had a wrong
      language pin
- [ ] `AGENTS.md` / README mention `mise install` and `mise.toml`
- [ ] IntelliJ: plugin present; SDK is mise, not Homebrew/OS
- [ ] nvim: shims on PATH via user config; no per-repo nvim file
- [ ] No em/en dashes in comments you added

---

## Related skills and references

| Resource                               | Use                                          |
|----------------------------------------|----------------------------------------------|
| `references/templates.md`              | `mise.toml`, gitignore, Woodpecker snippets  |
| `skills/woodpecker`                    | Pipeline shape, image tags, secrets          |
| `skills/create-makefile`               | `make check` and other targets               |
| `~/.config/mise/config.toml`           | Personal global tools (do not copy blindly)  |
| `~/.config/nvim/lua/plugins/mise.lua`  | Example nvim shim and JAVA_HOME setup        |

When the user says "add mise", "pin the JDK", "IntelliJ is using the
wrong Go", "Woodpecker golang image", "toolchain versions", or runs
`/mise`, follow this skill end to end.
