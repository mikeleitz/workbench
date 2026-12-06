# workbench

Scripts, agent skills, pasteable prompts, and homelab ship patterns worth copying. Take one piece.

`make help` lists targets.

`make release VERSION=X.Y.Z` writes `VERSION` only. It does not commit, tag, or push.

```bash
printf '%s\n' "message" | jf git commit -r minor
```

Northstar: `docs/northstar.md`. Track: `docs/agents/shelf-milestones.md`.

## Skills and patterns

Each skill is a directory under `skills/`. `install.sh` copies one or all of them into an agent skills directory. The default destination is `~/.grok/skills`.

```bash
./install.sh
./install.sh mise
./install.sh -d "$HOME/agent-skills" static-website triptik
```

| Skill                  | What you copy it for                                                               |
|------------------------|------------------------------------------------------------------------------------|
| static-website         | A complete static site in plain HTML, CSS, and JS                                  |
| mise                   | Pin language and tool versions in the repo                                         |
| create-storyden-plugin | A Storyden plugin: Go SDK, manifest, events, and a supervised zip                  |
| triptik                | A pocket walking-tour map in the old AAA Triptik shape                             |
| create-makefile        | A Makefile with `make help`, `make check`, and a release that writes version files |
| woodpecker             | A Woodpecker pipeline that tests before it publishes, with image tags from git     |

`patterns/` holds the app layout, a compose skeleton, and Woodpecker examples. Hosts in those files are examples.

## Prompts

Pasteable prompts for a general assistant. These are not agent skills. `install.sh` does not copy them.

| Prompt                                                    | What you copy it for                                                                                                        |
|-----------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------|
| [clean-marketing-email](prompts/clean-marketing-email.md) | Clean marketing email from your inbox. The assistant shows senders in batches and only unsubscribes from the ones you pick. |

## Also public

| Repo                                                                                  | What it is                                              |
|---------------------------------------------------------------------------------------|---------------------------------------------------------|
| [ai-milestoning](https://github.com/mikeleitz/ai-milestoning)                         | Milestone rules, the size scale, and `just ai`          |
| [database-s3-backup](https://github.com/mikeleitz/database-s3-backup)                 | PostgreSQL backups to an S3-compatible endpoint         |
| [simpleselfhost](https://github.com/mikeleitz/simpleselfhost)                         | Files for the Simple Self Host notes                    |

## What stays private

The live lab stays on private Gitea: compose for the office, DNS, proxy maps, and backup profiles. So do the SSO notes, the voice skill, the Tailwind license notes, and the plainkit private rule.

## License

[MIT](LICENSE). Copyright (c) 2026 Leitz.
