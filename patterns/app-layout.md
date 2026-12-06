# Application layout

One repo holds the service, the UI, and the static website. Each one that exists is its own artifact. One compose file deploys them.

Use only the directories the product has.

| Directory  | What it holds                                                        |
|------------|----------------------------------------------------------------------|
| `service/` | The service. Its own image. It does not serve the UI or the website. |
| `ui/`      | The webapp. Its own image.                                           |
| `website/` | The static website. Its own image, in this same repo.                |

A product with no webapp has no `ui/`. A product with no static site has no `website/`.

Do not serve the UI from the service image. Do not bake the website into the UI image. Do not put the website in a second repo.

A new application uses these directories. When you add a UI to a service, add `ui/` and its image. When you add a static site, add `website/` and its image in this repo. An unrelated edit does not move an existing tree. A human asking to separate the UI or the website does.

An existing repo that already uses `api/` as the service directory keeps that directory and the compose key `api` until a human asks to rename it. An existing pipeline step named `build-api` or `publish-api` stays until a human asks to rename it. New applications use `service/`, `build-service`, and `publish-service`.

A Coolify config repo is compose and env only, with no application source. It is not this layout. Leave it on the Coolify deploy playbook in `skills/create-makefile`, with no Woodpecker pipeline.

The compose skeleton is `patterns/compose.yaml`. A short git-tag pipeline is `patterns/woodpecker.yml`. The jf version-file pipeline is `patterns/woodpecker-jf.yml`. Hosts in these files are examples (`registry.example.com`, `coolify.example.com`).

## Who builds the images

| Repo shape                                  | Builder                                                                                                    |
|---------------------------------------------|------------------------------------------------------------------------------------------------------------|
| Any Java native image                       | Woodpecker builds every image in the repo, pushes each one to the registry, and Coolify deploys by webhook |
| More than one of `service`, `ui`, `website` | Woodpecker builds every image, pushes each one to the registry, and Coolify deploys by webhook             |
| No Java, only `website` or only `ui`        | Coolify builds that one artifact with Nixpacks. No Woodpecker image pipeline                               |
| One service, not a Java native image        | Woodpecker publishes that image to the registry                                                            |
| Compose and env only, no app source         | No Woodpecker pipeline. Coolify runs the compose                                                           |

An existing `api/` directory counts as the service in that table.

Java native means a Quarkus or Mandrel native image. Woodpecker builds it and pushes it to the registry. Coolify Nixpacks does not build it. When the repo has that image, the same pipeline also builds every other image in the repo.

## Laptop native build

If the repo ships a Java native image, a change to that component is not done until the native build succeeds on the laptop. Java sources, resources, Gradle, and native image config count. UI, website, and docs-only edits do not.

Run `make build-native` when that target exists. That target is the laptop build, including when it produces a host binary.

Otherwise, from the Gradle module:

```sh
./gradlew build -Dquarkus.native.enabled=true -Dquarkus.package.jar.enabled=false -Dquarkus.native.container-build=true
```

On macOS, that fallback sets `quarkus.native.container-build` to true so the binary is Linux and can start in the image. A Mac binary will not. The build needs Docker and about 8 GB. On a Linux laptop, omit `container-build`. The Woodpecker agent is Linux and must not set it. Keep extra native args the repo already uses, such as `-march`, when the build CPU matches.

A JVM test, or a build with `quarkus.native.enabled=false`, is not this build. Do not call the work complete while the native build is still running or has failed. The CI command is in `skills/woodpecker`.

A multi-part repo is more than one of `service`, `ui`, and `website`. An existing `api/` directory counts as `service`. Woodpecker publishes every image to the registry. The pipeline then calls the Coolify deploy webhook. The webhook waits until every publish step has finished.

Nixpacks is only for a lone `website` or a lone `ui` when the repo has no Java.

## Compose

Compose service keys match the directories that exist: `service`, `ui`, and `website`. An existing `api/` directory keeps the key `api`. The UI service is `ui`. The website service is `website`.

Each directory has its own image. `ui` and `website` do not share an image.

Every service sets `pull_policy: always`. Without that field, Coolify and Docker keep the image they already have and do not look for a newer tag. That includes databases and any other pulled image.

`docker compose up -d` with `pull_policy: always` pulls the named image and skips `build`. `up -d --build` builds. Local `make up` sets local image names and passes `--build`. Coolify runs `up -d` without those overrides, so it pulls the registry tags. Leave `build` in the file when local `make up` still needs it. Do not tag that local build with the registry name.

Coolify attaches a domain to the service key. The app domain is on `ui`. The site domain is on `website`. One public host can send page paths to `ui` and the service's HTTP paths to `service`, so a session cookie stays on that host. Renaming a key that already has a domain is a human decision.

```yaml
services:
  db:
    image: postgres:16-alpine
    pull_policy: always
  service:
    image: ${APP_SERVICE_IMAGE:-registry.example.com/ns/app-service:latest}
    pull_policy: always
  ui:
    image: ${APP_UI_IMAGE:-registry.example.com/ns/app-ui:latest}
    pull_policy: always
  website:
    image: ${APP_WEBSITE_IMAGE:-registry.example.com/ns/app-website:latest}
    pull_policy: always
```

Copy-paste file: `patterns/compose.yaml`.

## Woodpecker names

Publish one step per image this pipeline actually pushes.

| Step              | When                                                        |
|-------------------|-------------------------------------------------------------|
| `build-service`   | The native service compile is separate from the image build |
| `publish-service` | The service image is published                              |
| `publish-ui`      | The UI image is published                                   |
| `publish-website` | The `website/` directory exists                             |

An existing step named `build-api` or `publish-api` stays until a human asks to rename it.

The Coolify deploy step `depends_on` every publish step that exists. A service plus a UI depends on `publish-service` and `publish-ui`. Add `publish-website` when `website/` exists.

Two or more Java native images are separate workflow files so each compile runs on its own agent. The labels are in `skills/woodpecker`.

## Coolify webhook

The deploy step runs on push and manual. Pull requests do not run it.

If `COOLIFY_PROJECT_UUID` is empty or the value `skip`, print a skip line and exit 0. Do not call Coolify.

Woodpecker 3.18 resolves `from_secret` while it compiles a step whose `when` matches. A missing secret name fails the whole pipeline before any step runs. `when` cannot see secrets. `failure: ignore` does not catch a compile error. Creating a secret with an empty value is rejected. Create both secret names: `coolify_project_uuid` and `woodpecker_coolify_api_token`. Set the UUID to `skip` to skip the webhook.

A repository secret replaces an organization secret of the same name. An organization secret replaces a global secret. Set `skip` at the wider scope and put the real UUID on the repository that should deploy.

The secret's event list must include `push` and `manual`. A list that omits `manual` fails a manual run before the step starts. A pull request is safe when the deploy step's `when` excludes `pull_request`, because a filtered-out step does not resolve its secrets.

Use `$$` so Woodpecker does not preprocess `$`. The example host is `http://coolify.example.com:8000`. The copy-paste step is in `skills/woodpecker/references/templates.md` section 3. A short git-tag pipeline is `patterns/woodpecker.yml`. The jf version-file pipeline is `patterns/woodpecker-jf.yml`.
