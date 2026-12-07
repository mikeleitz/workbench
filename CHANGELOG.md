# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Each notable bullet ends with the size, the token figure, and the
measured close-out. The same numbers live in `changelog.jsonl`.

## [Unreleased]

### Added

- Record the shelf release plan and the jf release surface. `make release` writes `VERSION` only.
  (size S, tokens 967719, cost $0.29, calls 14, diff 6 files, +150 -0)
- Fill the northstar and the public menu, and rename the directory to workbench.
  (size S, tokens 2191318, cost $0.54, calls 24, diff 4 files, +69 -18)
- Add the portable skills and `install.sh`. meetup-prep stays private because it names personal projects.
  (size L, tokens 2191318, cost $0.54, calls 24, diff 21 files, +3750 -15)
- Add `skills/create-makefile`. Office paths are examples.
  (size L, tokens 2191318, cost $0.54, calls 24, diff 5 files, +1795 -4)
- Add `skills/woodpecker` and `patterns/`. Hosts are examples.
  (size L, tokens 2191318, cost $0.54, calls 24, diff 8 files, +1226 -4)
- Point the private skill catalog at workbench for the public skills.
  (size S, tokens 2191318, cost $0.54, calls 24, diff 2 files, +7 -7)
- License the shelf under MIT. The Lickety Script notice uses the same text.
  (size XS, tokens 1165003, cost $0.28, calls 21, diff 4 files, +44 -11)
- Add a pasteable inbox cleanup prompt under `prompts/`. It is not an agent skill, and `install.sh` does not copy it.
  (size XS, tokens 15000, est, diff 3 files, +58 -4)

### Changed

- An empty repo uses one publish level. The human's word wins, then the level sibling repos already document, then `minor`. Help, `AGENTS.md`, `README.md`, and `make check` share that command. A name-only repo still gets a northstar, and a dirty-tree check restores files from a copy.
  (size S, tokens 4109865, cost $0.88, calls 39, diff 3 files, +103 -25)
- A Quarkus `.dockerignore` that starts with `*` must re-include `VERSION` when the Dockerfile copies that file. Otherwise the image build fails with `/VERSION` not found.
  (size XS, tokens 12976353, cost $2.83, calls 103, diff 1 file, +2 -0)
- Teach the public Woodpecker skill both release models, with example hosts. Add `patterns/woodpecker-jf.yml`. Coolify deploy examples use POST. The Makefile and mise skills point at the same split.
  (size M, tokens 6735153, cost $1.39, calls 54, diff 10 files, +352 -116)
