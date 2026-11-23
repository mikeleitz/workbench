# shelf: public workbench shelf

**shelf-1 is done.** Do not start shelf-2, shelf-3, shelf-4, shelf-5, or shelf-6 unless a human names that milestone. Do not start shelf-7 unless a human asks to publish.

Sizes are agent session cost. See `CHANGELOG.md` and `changelog.jsonl`.

## Track

| ID      | Name               | Size | Status      |
|---------|--------------------|------|-------------|
| shelf-1 | Approve the plan   | S    | done        |
| shelf-2 | Northstar and menu | S    | not started |
| shelf-3 | Portable skills    | L    | not started |
| shelf-4 | Makefile skill     | L    | not started |
| shelf-5 | Ship patterns      | L    | not started |
| shelf-6 | Catalog pointer    | S    | not started |
| shelf-7 | GitHub publish     | S    | not started |

## Exits (shipped)

| ID      | Exit                                                                                                            |
|---------|-----------------------------------------------------------------------------------------------------------------|
| shelf-1 | `docs/agents/shelf-milestones.md` and an AGENTS.md pointer are in the repo. `make check` passes. No skills yet. |

## Exits (not started)

| ID      | Exit                                                                                                                                                                                         |
|---------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| shelf-2 | `docs/northstar.md` is filled. README lists the skills, links ai-milestoning, database-s3-backup, and simpleselfhost, and says the private lab stays on Gitea. The directory is `workbench`. |
| shelf-3 | `install.sh` copies the portable skills into an agent skills directory. SSO, voice, Tailwind, and the plainkit private rule are absent.                                                      |
| shelf-4 | `skills/create-makefile` can be followed on another machine. Office paths are examples.                                                                                                      |
| shelf-5 | `skills/woodpecker` and `patterns/` use example hosts. `make check` still passes.                                                                                                            |
| shelf-6 | `CATALOG.md` in grok-skill-files points at workbench for the public skills.                                                                                                                  |
| shelf-7 | The GitHub repo matches this tree. Do not start unless a human asks.                                                                                                                         |

## Defaults

1. Milestone rules, the size scale, and the changelog close-out stay in ai-milestoning. This repo links that project.
2. SSO, voice, Tailwind license notes, and the plainkit private rule stay on Gitea.
3. Live compose, DNS, proxy maps, and backup profiles stay on Gitea. Public patterns use example hosts.
4. `database-s3-backup` and `simpleselfhost` stay their own repos. This repo links them.
5. The local directory is renamed to `workbench` in shelf-2. This pass leaves the folder as `key-tools`.
