---
name: create-storyden-plugin
description: >
  Author a Storyden plugin: Go SDK over plugin RPC, YAML manifest, event
  subscriptions, least-privilege API access, config schema, supervised zip
  packaging, and optional external sidecar. Use when the user wants a Storyden
  plugin, EventThreadPublished handler, plugin manifest.yaml, STORYDEN_RPC_URL,
  supervised zip install, ntfy/discord-style integration, or runs
  /create-storyden-plugin.
metadata:
  short-description: "Author Storyden plugins (Go SDK + manifest)"
---

# /create-storyden-plugin: Author a Storyden plugin

You are writing a **Storyden plugin**: a normal Go program that Storyden runs
or connects to over JSON-RPC on a websocket. Do not fork Storyden. Do not poll
the REST API for changes that already have events.

**Writing style:** No em dashes and no en dashes.
no decorative ` - ` pauses in README, AGENTS, help, or skill-owned copy.

**Makefile / CI:** use `create-makefile` for the command surface. Use
`woodpecker` if the plugin also publishes a sidecar image. This skill owns
plugin RPC, manifest, events, access, and packaging.

**Canonical examples:**

| Kind                   | Path                                                                            |
|------------------------|---------------------------------------------------------------------------------|
| Standalone third-party | A small notifier: one event, one outbound HTTP call. Not the Discord connector. |
| Minimal upstream       | `github.com/Southclaws/storyden/sdk/examples/simple_go`                         |
| Official integration   | `github.com/Southclaws/storyden/plugins/discord-connector`                      |
| Robot LLM capability   | `github.com/Southclaws/storyden/plugins/openrouter-provider`                    |

Upstream source of truth: `https://github.com/Southclaws/storyden` (`lib/plugin/rpc`,
`sdk/go/storyden`, `plugins/`). Pin a current `github.com/Southclaws/storyden`
module version. Match its required Go version (1.26.4+ as of v1.26.15).

Event catalog: `references/events.md`. Permission catalog: `references/permissions.md`.

---

## Procedure

1. **Classify the plugin**
   - **Event listener:** reacts to host events (ntfy notifier, Discord announce)
   - **API bot:** uses `BuildAPIClient` to read/write Storyden (search, post, save links)
   - **Robot capability:** `robot.llm_provider` or `robot.tool_provider` in the manifest
   A plugin may be more than one of these.

2. **Pick events and permissions.** Subscribe only to events you handle. Request
   only permissions the HTTP API calls need. Never request `ADMINISTRATOR`
   unless the user explicitly wants a god-mode bot.

3. **Choose install mode** (support both unless the user forbids one):
   - **Supervised:** zip of `manifest.json` + static Linux binary. Storyden
     starts the process.
   - **External:** long-running sidecar. `STORYDEN_RPC_URL` includes a token
     prefixed `sdprt_`.

4. **Scaffold** a Go module. Default layout:

   ```text
   main.go                 RPC wiring, event registration, config apply
   manifest.yaml           Identity, events, access, config schema
   internal/<domain>/      Logic that does not import the Storyden SDK
   internal/storydenapi/   OpenAPI client wrappers (optional)
   tools/manifestjson/     YAML manifest to JSON for the zip
   .env.example            STORYDEN_RPC_URL only
   Makefile                help, check, build, package, run
   ```

5. **Write `manifest.yaml`.** See Manifest rules. `command` must match the
   packaged binary name (`./<binary>`).

6. **Wire the SDK** in `main.go`. See SDK wiring.

7. **Parse config from the host map**, not from plugin-specific env vars.
   `STORYDEN_RPC_URL` is the only required process env.

8. **Isolate domain logic** behind interfaces so unit tests do not need a live
   Storyden or the OpenAPI client.

9. **Makefile:** `create-makefile` Go playbook, plus `package` (linux zip) and
   `run` (external mode). Default `PACKAGE_ARCH` to the host. Offer `amd64` and `arm64`.

10. **Docs:** README (install both modes, config table) and AGENTS.md (layout,
    `make check`, event-handler error policy).

11. **Verify:**
    ```sh
    make
    make check
    make package
    unzip -l <plugin>.zip   # manifest.json + binary named in command
    ```

12. **Report** plugin id, events, permissions, install mode, and zip/image path.

---

## How plugins work

Storyden is the host. The plugin is a child (supervised) or a sidecar (external).

```text
Storyden  --websocket JSON-RPC-->  plugin
          <-- get_config / access_get / robot_run --
          -- configure / event / ping / robot_* -->
plugin    --HTTP-->  Storyden /api  (optional, via BuildAPIClient)
plugin    --HTTP-->  external services (ntfy, Discord, ...)
```

`sdk.New` requires `STORYDEN_RPC_URL`. External tokens use prefix `sdprt_`.
The SDK retries external disconnects. Supervised plugins exit when the host
drops the connection.

Thread permalinks use `/t/{slug}` (same as discord-connector).

---

## Manifest rules

Required: `id`, `name`, `author`, `description`, `version`, `command`.

| Field                  | Rule                                                                                   |
|------------------------|----------------------------------------------------------------------------------------|
| `id`, `author`         | `^[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?$`                                           |
| `name`                 | Display only. 1 to 100 characters.                                                     |
| `command`              | Supervised launch. Static binary path `./<name>`. Scripts need `args`.                 |
| `events_consumed`      | Exact event type names from `references/events.md`. Unknown names fail validation.     |
| `access`               | Optional bot account. `handle`, `name`, `permissions[]`.                               |
| `configuration_schema` | Optional. Fields are `string`, `number`, or `boolean`, each with id/label/description. |
| `capabilities`         | Optional. `robot.llm_provider` or `robot.tool_provider`.                               |

Distribute a **statically compiled** Go binary (`CGO_ENABLED=0`). Do not ship
Python/Node for other people's Storyden hosts. The host `$PATH` is not a
contract.

`make package` must emit `manifest.json` (JSON, not YAML) next to the binary.
Keep YAML as the source. Convert at package time.

---

## SDK wiring

Import:

```go
sdk "github.com/Southclaws/storyden/sdk/go/storyden"
"github.com/Southclaws/storyden/lib/plugin/rpc"
```

Minimum `main`:

1. `signal.NotifyContext` for SIGINT.
2. Optional `godotenv.Load(".env")`.
3. `pl, err := sdk.New(ctx)`.
4. Register `OnConfigure` and `On*` event methods that match `events_consumed`.
5. Goroutine: retry `pl.GetConfig` until connected, then apply config.
6. `pl.Run(ctx)`. Treat `context.Canceled` as a clean shutdown.

**Configure:** `OnConfigure` receives `map[string]any`. Parse and validate.
On invalid config, clear runtime state and return the error (host `ok: false`).
On success, build clients and store them under a mutex.

**HTTP API:** `pl.BuildAPIClient(ctx)` after access is provisioned. Needs
`access` in the manifest. Derive the public site origin by stripping `/api`
from the API base URL, unless config supplies `public_base_url`.

**Robots:** `OnRobotModelProviderListModels`, `OnRobotModelProviderGenerate`,
`OnRobotToolCall`, `pl.RunRobot`. Copy patterns from `openrouter-provider` /
`robot-invoke`.

Generated handlers live in `sdk/go/storyden/handlers.go`. If an event exists
there, use that method. Do not register raw type strings unless you are ahead
of the SDK.

---

## Event handler policy

| Situation                         | Return                                    |
|-----------------------------------|-------------------------------------------|
| Plugin not configured             | `nil` (log and skip)                      |
| Optional enrichment failed        | still perform the side effect if possible |
| Side effect failed (HTTP publish) | wrapped error                             |

Do not crash the process from a single event. Do not fail the handler because
`ThreadGet` 404'd. Still notify/post with the IDs you have.

Parse config booleans as `bool`, `"true"`/`"false"`, or JSON numbers. The host
map is not guaranteed to be typed.

---

## Tests

Domain packages (`internal/config`, HTTP clients, formatters) must have tests
with `httptest` and fakes. Do not unit-test `main.go` against a live Storyden
unless the user asked for an integration harness.

`make check` is `gofmt -l` empty, `go vet ./...`, `go test ./...`.

---

## Packaging

```text
zip:
  manifest.json
  <binary>          # name equals manifest command without ./
```

Build the zip binary with `CGO_ENABLED=0 GOOS=linux GOARCH=<host>`. Offer
`PACKAGE_ARCH=arm64` and `PACKAGE_ARCH=amd64`.

External sidecar: Dockerfile, `STORYDEN_RPC_URL`, `ENTRYPOINT` the same binary.
Image publish is optional. If present, follow the woodpecker skill.

---

## Hard rules

### Must

| #   | Rule                                                                                      |
|-----|-------------------------------------------------------------------------------------------|
| 1   | Go plugin using `sdk/go/storyden`. Other languages only if the user insists.              |
| 2   | `manifest.yaml` validates (`id`/`author` pattern, known events, typed config fields).     |
| 3   | `events_consumed` matches registered `On*` handlers.                                      |
| 4   | Permissions are least-privilege for actual API calls.                                     |
| 5   | Config from `OnConfigure` / `GetConfig`. Only process env is `STORYDEN_RPC_URL`.          |
| 6   | Unconfigured plugins skip work and return nil.                                            |
| 7   | Supervised zip is JSON manifest + static Linux binary. `command` matches the binary name. |
| 8   | `make check` and `make package` exist and work.                                           |
| 9   | Thread links use `/t/{slug}`.                                                             |

### Must not

| #   | Anti-pattern                                                                  |
|-----|-------------------------------------------------------------------------------|
| 1   | Polling REST for thread/reply creation when `EventThreadPublished` exists     |
| 2   | Forking Storyden to add a hook                                                |
| 3   | `ADMINISTRATOR` by default                                                    |
| 4   | Shipping Python/Node for a plugin you expect others to install                |
| 5   | Putting ntfy/Discord secrets in process env when they belong in plugin config |
| 6   | Importing the Storyden SDK into formatters or third-party HTTP clients        |
| 7   | Returning handler errors for "not configured"                                 |
| 8   | Inventing event names. Use the catalog.                                       |

---

## Heuristics

1. Start from a small notifier for a third-party repo, not from copying
   the whole discord-connector (it is a Discord bot plus Storyden).
2. Event payloads are IDs. Fetch title/slug/author via the API when the
   notification needs them.
3. Prefer `EventThreadPublished` over create-then-filter for public discussions.
   Replies: `EventThreadReplyCreated` (stays published) and
   `EventThreadReplyPublished` (left review). They do not double-fire on the
   happy path.
4. After `go get` of the Storyden module, compile before assuming OpenAPI field
   shapes (`Replies` is a paginated struct, not a pointer slice).
5. Binary size is large. The SDK lives in the Storyden module. That is expected.
6. Do not `make commit` / `make release` unless the user asked.

---

## Verification checklist

- [ ] `make` prints help
- [ ] `make check` passes
- [ ] `make package` zip contains `manifest.json` and the binary from `command`
- [ ] Manifest `id`/`author` match the pattern
- [ ] Every `events_consumed` entry has an `On*` handler
- [ ] Config parse rejects empty required fields
- [ ] Unconfigured path returns nil
- [ ] README documents supervised zip and external `STORYDEN_RPC_URL`
- [ ] No em/en dashes in docs or help

When the user says "Storyden plugin", "plugin zip", "notify on new thread",
"STORYDEN_RPC_URL", or runs `/create-storyden-plugin`, follow this skill.
