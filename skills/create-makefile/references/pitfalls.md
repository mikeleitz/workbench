# Makefile pitfalls and review checklist

Hard-won issues when authoring or reviewing project Makefiles.

---

## Recipe and shell

| Symptom                            | Cause                               | Fix                                         |
|------------------------------------|-------------------------------------|---------------------------------------------|
| `*** missing separator. Stop.`     | Spaces instead of tab before recipe | Retype recipe lines with a real tab         |
| `cd` does not stick                | Each line is a new shell            | `cd dir && cmd` or line continuations `\`   |
| `var` empty in shell               | Used `$var` instead of `$$var`      | Escape shell dollars: `$$var`               |
| Make ate your `$`                  | Shell arithmetic or regex           | Double every shell `$`                      |
| Wrong binary ran                   | Target name collides with a file    | Add to `.PHONY`                             |
| Bare `make` builds instead of help | First target is `build`             | `.DEFAULT_GOAL := help` or put `help` first |
| Help missing new target            | Static `@echo` list stale           | Prefer `##` awk help, or update echoes      |
| Empty help section                 | `##@ Notes` with no targets         | Use plain `#` comments, not `##@`           |
| `make test` no-op                  | File or dir named `test`            | `.PHONY: test`                              |
| Gate always green                  | `\|\| true` or `-` prefix           | Remove for `check`/`test`/`fmt-check`       |

---

## Docker / Compose

| Pitfall                                    | Better                                                                     |
|--------------------------------------------|----------------------------------------------------------------------------|
| Hardcoded `docker-compose` binary          | `docker compose` unless repo standard says otherwise                       |
| Wrong compose filename                     | Match repo: `compose.yml` vs `docker-compose.yml` vs `docker-compose.yaml` |
| Wrong service name in `run`                | Copy from YAML `services:` keys                                            |
| `preview` needs Coolify network            | Dedicated `docker-compose.preview.yaml` with no external nets              |
| Same default port for every app            | Distinct defaults plus an env override for each app                        |
| `docker compose down -v` in `clean`/`down` | Only when intentional; volumes often hold user data                        |
| Build context secrets                      | Never `ENV PASSWORD=` in Dockerfile called from make                       |
| No `pull_policy: always` on a service      | Coolify and Docker keep the image they already have                        |
| UI service named `web`                     | Service key is `ui`. `website` stays even when it shares the UI image      |

---

## Coolify deployment repos

| Pitfall                                                         | Better                                                                 |
|-----------------------------------------------------------------|------------------------------------------------------------------------|
| Treating deploy repo as app (add `build`/`test`)                | Compose+env only playbook; no fake gates                               |
| Forgetting `.env` in `.gitignore`                               | Always ignore secrets files                                            |
| `make down -v` default                                          | Keep volumes; optional explicit destructive target                     |
| Wrong compose filename (`compose.yml` vs `docker-compose.yaml`) | Match what is on disk                                                  |
| Ignoring compose `profiles:`                                    | Profile `backup` + `backup-to-s3`; Make wraps script                   |
| Assuming `make up` is the only prod path                        | Coolify deploy + Coolify cron for backup                               |
| Laptop-only backup schedule                                     | Coolify scheduled task → `scripts/cold-backup.sh`                      |
| Always-on backup with `INTERVAL`                                | One-shot `RUN_ONCE=true`, orchestrated stop/start                      |
| Stopping Postgres for `pg_dump`                                 | Stop **app** only; leave DB up                                         |
| Backup without restarting app on failure                        | `trap` start app; exit code still reflects backup                      |
| Copying hybrid `docker-up` names into pure deploy repos         | Short `up`/`down`/`logs`/`ps` is fine                                  |
| Committing filled `.env`                                        | `make env` from example only; secrets stay local/Coolify               |
| Flat S3 keys for multi-app buckets                              | `APPLICATION_NAME/yyyy-MM-dd-HH-mm-ss/name.ext` via database-s3-backup |
| Service name `db-backup-to-s3` drift                            | Prefer **`backup-to-s3`**                                              |

Pattern: templates section 1b (Makefile, `scripts/cold-backup.sh`, README).
Host names, DNS, and proxy labels stay out of the public copy.
---

## Discoverability

| Pitfall                         | Better                                                |
|---------------------------------|-------------------------------------------------------|
| README only lists raw commands  | Document `make help` + main gates                     |
| AGENTS.md ignores Makefile      | Point agents at `make check` / `make help`            |
| Target named `all` as default   | Use `help` as default; `all` optional alias for build |
| Internal helper cluttering help | Omit `##` on private targets                          |
| 40 targets, no sections         | Use `##@` groups (General, Build, Docker, …)          |

---

## Safety

| Pitfall                                    | Better                                                            |
|--------------------------------------------|-------------------------------------------------------------------|
| `rm -rf $(DIR)` with empty `DIR`           | Guard: `test -n "$(DIR)" && rm -rf "$(DIR)"`                      |
| `env` overwrites `.env`                    | Copy only if missing                                              |
| `clean` deletes `src/`                     | Only artifacts; list paths explicitly                             |
| Destructive target looks normal            | Name it `*-clean`, `*-reset`, warn in help                        |
| Native/prod hidden in `build`              | Separate `build-native` / `verify-prod-smoke`                     |
| Java native work stopped after a JVM build | Run the laptop native build. The rule is `patterns/app-layout.md` |
| Legacy tagging `release` on a dirty tree   | Fail if `git status --porcelain` is non-empty                     |
| jf `release` refuses a dirty tree          | Allow it. jf commits after the target returns                     |
| Legacy `release` retags an existing tag    | Fail if `git rev-parse <tag>` succeeds                            |
| jf `release` creates a git tag             | Do not. Write version files only                                  |
| Legacy `commit` with an empty message      | Require trailing words or `MSG=`                                  |
| Next SemVer hardcoded in the Makefile      | jf: `VERSION` file. Legacy: git tag via `make release vX.Y.Z`     |

---

## Git helpers (`commit` / `release`)

| Pitfall                                                                         | Better                                                                                                                          |
|---------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------|
| New repo uses section 8 `make release` to tag                                   | Empty repo uses section 0. `make release VERSION=X.Y.Z` writes files only                                                       |
| Help says `patch` and `make check` greps for `minor`                            | One publish level. Templates section 0 picks it. Replace the sample word in the help footer and the greps                       |
| Dirty-tree test wiped the new README                                            | `git checkout` restored an empty file from `HEAD`. Copy the file aside and copy it back                                         |
| `make commit fix bug` tries to build `fix`                                      | Scope `MAKECMDGOALS` swallow with `foreach` + `eval` to commit/release only                                                     |
| Global `%: ; @:`                                                                | Hides typos for every target; never use as default                                                                              |
| Message lost / wrong words                                                      | Prefer `MSG="…"` when automation or special chars                                                                               |
| `git push` of all remotes on release                                            | `git push origin <tag>` only                                                                                                    |
| Lightweight tags only                                                           | Prefer `git tag -a` for release metadata                                                                                        |
| Expect image tag `v1.2.3` from git `v1.2.3`                                     | Legacy `auto_tag` usually strips `v`, so the image tag is `1.2.3`. A jf pipeline writes both `X.Y.Z` and `vX.Y.Z` into `.tags`. |
| Agent runs `make commit`, a tagging `release`, or `jf git commit -r` unprompted | Those push. Implement the jf target. Do not push without a request                                                              |
| Local gate differs from CI gate                                                 | Align `make check` with Woodpecker `test` step                                                                                  |

See also: `skills/woodpecker` for CI tag matrix.

---

## Consistency (monorepo)

| Pitfall                                      | Better                                             |
|----------------------------------------------|----------------------------------------------------|
| Repo A: `make start`, Repo B: `make preview` | Shared vocabulary for the same idea                |
| Repo A port 8080, Repo B also 8080           | Non-colliding defaults + override env vars         |
| Sibling apps invent unique publish targets   | Keep the shared-library publish target name stable |
| Website documents only `npm run`             | Add `make build` / `make preview` like siblings    |

---

## Performance and UX

| Pitfall                                 | Better                                                        |
|-----------------------------------------|---------------------------------------------------------------|
| No output for 5 minute native build     | `@echo "==> NATIVE BUILD (slow)..."`                          |
| `install` every `build` always          | Cache-friendly tools; or document when reinstall needed       |
| `preview` rebuilds the world every time | Split `build` and `preview`; let user re-run build            |
| Preview user buttons on production      | `make preview` only. A packaged run ignores the switch        |
| Help dumps implementation detail        | One line per target; put deep notes in `#` comments or README |

---

## Writing / style

- No U+2014 em dash, U+2013 en dash in help or header prose.
- No decorative ` - ` pauses; use period or colon.
- Target descriptions: imperative short phrase (`Run tests`, `Stop preview`).
- Keep help scannable: ~40 to 60 chars per description.

---

## Review checklist (PR or agent self-check)

1. Does bare `make` show every public target?
2. Is `.PHONY` complete for non-file targets?
3. Do `check`/`test` fail closed?
4. Are compose file paths and service names real, and does every service set `pull_policy: always`?
5. Is `clean` non-destructive to source and secrets files?
6. Are env overrides documented in help?
7. Do sibling repos share names where concepts match?
8. Was `make` and the primary gate actually run after the edit?
9. Is the binary/output path gitignored?
10. Are help strings free of em/en dashes?
11. If legacy `commit` / tagging `release` exist: help shows usage; dirty and missing-arg cases fail closed? If jf `release` exists: missing and bad `VERSION` leave files unchanged, a repeat is a no-op, and the script does not commit, tag, or push?
12. If Woodpecker publishes SemVer: release tag shape matches CI (`vX.Y.Z`)?
13. If this change touches a Java native component, did that native build succeed on the laptop?

---

## Debugging commands

```sh
# Show expanded recipes without running
make -n check

# Print database of variables and rules (noisy)
make -p -f Makefile 2>/dev/null | less

# Force rebuild of a supposed file target
make -B build

# Which make binary
make --version
```

---

## Examples to copy

| Example                                                               | Style               | Notes                                            |
|-----------------------------------------------------------------------|---------------------|--------------------------------------------------|
| [database-s3-backup](https://github.com/mikeleitz/database-s3-backup) | awk `##` + sections | Go gate, compose, and the Git section            |
| templates section 0                                                   | awk `##`            | Empty repo. `make release` writes `VERSION` only |
| templates section 1b                                                  | awk `##`            | Compose-only Coolify deploy and cold backup      |
| templates section 2                                                   | awk `##`            | Static site with no Node, plus a preview port    |

Prefer **awk self-doc** for new Makefiles unless matching a tiny sibling that still uses `@echo`.

For image-publishing app services, prefer the database-s3-backup Git section.
For Coolify deployment stacks, prefer templates section 1b (Make, cold backup, and the Coolify schedule in the README).
