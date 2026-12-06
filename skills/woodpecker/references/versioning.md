# Woodpecker image versioning

## Goals

1. Every published image is traceable to a git commit.
2. Rolling tags exist for continuous deploy (Coolify, compose).
3. Release tags exist for human-facing freeze points (SemVer).
4. CI YAML does not contain application version constants.

## Source of truth

| Kind                       | Authority                                                                                      |
|----------------------------|------------------------------------------------------------------------------------------------|
| Code identity              | git commit SHA                                                                                 |
| Product release            | jf: committed version file. Legacy: annotated git tag `vMAJOR.MINOR.PATCH`                     |
| Container floating pointer | `latest` / `rolling` / `edge`                                                                  |
| Container release pointer  | jf: `X.Y.Z` and `vX.Y.Z` from the version file via `tags_file`. Legacy: SemVer from `auto_tag` |

## Two publish models

Match the Makefile. Do not mix them.

| Model             | Version source         | Workflow events                            | Image tags                                                                               |
|-------------------|------------------------|--------------------------------------------|------------------------------------------------------------------------------------------|
| jf                | Committed version file | `push`, `pull_request`, `manual`. No `tag` | `.tags`: SHA, `latest`, `X.Y.Z`, `vX.Y.Z`. Publish uses `tags_file` and omits `auto_tag` |
| Legacy `auto_tag` | Annotated git tag      | includes `tag`                             | `auto_tag` expands `X.Y.Z`, `X.Y`, and `X` from the tag. Leading `v` is stripped         |
| SHA + rolling     | None                   | `push` and `manual` for publish            | SHA and a rolling name. No SemVer                                                        |

A jf pull request runs the version check and the tests. It does not publish. The branch push publishes those four tags even when the version is unchanged, so `jf git commit -r none` republishes through its new commit. Moving only a git tag does not run the pipeline. Full YAML: `references/templates.md` section 9. Short copy: `patterns/woodpecker-jf.yml`.

## Event to tags matrix (jf)

Assume `tags_file: .tags` and no `auto_tag`. `.tags` is gitignored.

| Trigger          | Runs tests? | Pushes image? | Tags applied                              |
|------------------|-------------|---------------|-------------------------------------------|
| PR               | yes         | no            | (none)                                    |
| Push `main`      | yes         | yes           | `<full sha>`, `latest`, `X.Y.Z`, `vX.Y.Z` |
| Manual           | yes         | yes           | same as push                              |
| Git tag `vX.Y.Z` | no          | no            | The workflow does not list `tag`          |

## Event → tags matrix (legacy auto_tag)

Assume private repo `registry.example.com/ns/app` and
`auto_tag: true`, `default_tag: rolling`, plus `tags: [${CI_COMMIT_SHA}]`.

| Trigger          | Runs tests? | Pushes image? | Tags typically applied                       |
|------------------|-------------|---------------|----------------------------------------------|
| PR               | yes         | no            | (none)                                       |
| Push `main`      | yes         | yes           | `rolling`, `<full sha>`                      |
| Manual           | yes         | yes           | same as push (when configured)               |
| Git tag `v2.3.1` | yes         | yes           | `2.3.1`, `2.3`, `2`, `rolling`, `<full sha>` |

### Important nuance: `v` prefix

plugin-docker-buildx **auto_tag SemVer** tags are usually **`2.3.1`**, not
`v2.3.1`. Git keeps the `v`; Docker often drops it.

If Coolify must pull `v2.3.1` exactly, add the raw git tag on tag events only
(for example include `${CI_COMMIT_TAG}` in `tags` for tag pipelines, or use the
docker-tags plugin). That limit is the `auto_tag` model. A jf pipeline writes
both `X.Y.Z` and `vX.Y.Z` into `.tags` on the branch push.

## auto_tag behavior (buildx plugin)

From plugin docs (summary):

- `auto_tag: true` generates tags from branch/tag context.
- On default branch (and tag events): applies `default_tag` (default name
  `latest` unless overridden).
- On SemVer tag events: also adds `x`, `x.x`, `x.x.x`.
- Explicit `tags` / `tag` values are **merged** with auto tags.
- Non-default branch without tag: automated tags may be skipped (explicit
  `tags` still apply if set).

Pin the plugin major (`woodpeckerci/plugin-docker-buildx:6`) so this behavior
does not jump unexpectedly.

## Pattern A: continuous deploy

```yaml
tags: ${CI_COMMIT_SHA},latest
```

- Coolify watches `latest` or redeploys on webhook after push.
- Rollback: redeploy image digest or SHA tag.
- SemVer optional.

## Pattern B: auto_tag + namespaced latest (homelab services)

```yaml
auto_tag: true
default_tag: rolling
tags:
  - ${CI_COMMIT_SHA}
```

- Rolling name can stay unique if many images share a registry UI.
- Releases: `git tag -a vX.Y.Z && git push origin vX.Y.Z`.

## Pattern C: multi-image library

Each buildx step has its own `repo:` and usually `auto_tag: true`.
Do not share one hardcoded version list across unrelated images.

## Pattern D: dual registry (Woodpecker private + GHCR public)

Allowed if both:

1. Build the same commit.
2. Document which consumers use which registry.
3. Prefer the same SemVer rules when both publish releases.

Do not let only one side get version tags.

## Release checklist (jf)

1. `make release VERSION=X.Y.Z` writes the version files. It may run on a dirty tree. It does not commit or tag.
2. A human publishes with `printf '%s\n' "message" | jf git commit -r patch` (or `minor` / `major`).
3. With no stable version tags, the first `-r patch` prepares `0.0.1`. If the version file is already ahead, tag the current version first. Do not create that tag unless a human asks.
4. Confirm the **push** pipeline: version check green, test green, publish green. The tag event does not run.
5. Confirm the registry shows the SHA, `latest`, `X.Y.Z`, and `vX.Y.Z`.
6. Point Coolify or compose at `latest` to track main, or at `X.Y.Z` to freeze.

## Release checklist (legacy auto_tag)

1. Working tree clean (`git status --porcelain` empty).
2. `make check` or CI-equivalent green on the commit to tag.
3. `git tag -a vX.Y.Z -m vX.Y.Z` (or `make release vX.Y.Z`).
4. `git push origin vX.Y.Z` (tag push; annotated tags preferred).
5. Confirm Woodpecker **tag** pipeline: test green, publish green.
6. Confirm registry shows `X.Y.Z` (and rolling tag if expected).
7. Point Coolify/compose at SemVer for freezes, or rolling for tracking main.

## Makefile helpers

Two models. Do not mix them in one `release` target.

jf (default for a new repo):

- `make release VERSION=X.Y.Z` writes version files only. A dirty tree is allowed. No commit, tag, or push.
- A human publishes with `printf '%s\n' "message" | jf git commit -r patch`.
- Woodpecker reads the committed version file on the branch push.

Legacy:

- `make commit <msg>`: add, commit, push
- `make release vX.Y.Z`: refuse a dirty tree, annotated tag, push the tag only
- Woodpecker reacts to that tag event through `auto_tag`

Woodpecker does not run those Make targets.

## Anti-patterns

| Bad                                 | Why                            | Good                                                 |
|-------------------------------------|--------------------------------|------------------------------------------------------|
| `tags: [app-v1.0.1]` in YAML        | Every build lies about version | git tag + auto_tag, or a jf version file + tags_file |
| PR pushes `latest`                  | Unmerged code becomes prod     | test only on PR                                      |
| Only `latest`                       | No rollback handle             | always add SHA or SemVer                             |
| Retagging `v1.2.3` to new commit    | Breaks immutability            | bump patch tag                                       |
| Different SemVer on GHCR vs private | Ops confusion                  | same tag event rules                                 |

## Coolify / compose consumption

| Need                  | Pull                                                                                                                |
|-----------------------|---------------------------------------------------------------------------------------------------------------------|
| Always newest main    | `…:rolling` or `…:latest`                                                                                           |
| Pin incident freeze   | `…:<full sha>` or digests                                                                                           |
| Known product release | `…:2.3.1` or `…:v2.3.1`. jf writes both on the branch push. Legacy `auto_tag` writes `2.3.1` after git tag `v2.3.1` |

After changing tag scheme, update Coolify service image field once; do not leave
it on a dead hardcoded tag from an old pipeline.

Coolify only pulls a newer tag when the compose service sets `pull_policy: always`. Without that field, Docker keeps the image it already has. Set it on every service, including databases.

```yaml
services:
  service:
    image: registry.example.com/ns/app-service:latest
    pull_policy: always
```
