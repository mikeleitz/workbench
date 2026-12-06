# Northstar

## Vision

A public shelf of the scripts, agent skills, pasteable prompts, and ship patterns worth copying, so a stranger can take one piece and leave the rest.

## Purpose

Show the reusable tools from this homelab and agent setup, including pasteable prompts a stranger can give to an assistant, and point at the tools that already have their own public repos.

## Boundaries

Skills and sanitized patterns belong here. Pasteable prompts belong in `prompts/`. They are not agent skills, and `install.sh` does not copy them. The milestone rules, the size scale, and the changelog close-out stay in [ai-milestoning](https://github.com/mikeleitz/ai-milestoning). [database-s3-backup](https://github.com/mikeleitz/database-s3-backup) and [simpleselfhost](https://github.com/mikeleitz/simpleselfhost) stay their own repos. SSO, voice, Tailwind license notes, the plainkit private rule, and the live lab stay on private Gitea. This repo does not publish those.

## Problem

The pieces other people can use sit in a private catalog or in product repos. The public GitHub profile has no front door for them.

## Use cases

- Copy one agent skill into a skills directory.
- Copy a Makefile, Woodpecker, or compose pattern onto another machine.
- Paste a prompt from `prompts/` into an assistant.
- Follow a link to ai-milestoning, database-s3-backup, or simpleselfhost.
