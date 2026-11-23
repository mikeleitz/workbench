# workbench

**shelf-1 is done.** Do not start shelf-2, shelf-3, shelf-4, shelf-5, or shelf-6 unless a human names that milestone. Do not start shelf-7 unless a human asks to publish.

Track: `docs/agents/shelf-milestones.md`.

Northstar document: `docs/northstar.md` (shelf-2).

`make help` lists targets.

`make release VERSION=X.Y.Z` writes root `VERSION` only. It does not commit, tag, or push.

```bash
printf '%s\n' "message" | jf git commit -r minor
```

Session sizes for named milestones live in `CHANGELOG.md` and `changelog.jsonl`.
