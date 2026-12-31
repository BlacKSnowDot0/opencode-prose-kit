# opencode-prose-kit

Two prose skills, one plugin, and one instruction sentence for OpenCode. Ready to install.

## Install

```
./install.sh
```

Idempotent, safe to re-run, prints every action it takes. No restart needed.

## What it installs

| Path | What |
|---|---|
| `skills/ste-writing/` | ASD-STE100 writing skill with a deterministic linter |
| `skills/anti-slop-writing/` | anti-slop skill for prose that needs a voice |
| `plugins/ste-lint-guard.ts` | refuses a third linter run per session |
| global instruction file | one sentence: existing code beats documentation |

The instruction sentence is **appended, never overwritten**. If `~/.claude/CLAUDE.md`
exists and no global `AGENTS.md` does, the sentence goes into the `CLAUDE.md` instead.
Creating an `AGENTS.md` there would silently disable it.

## Other modes

```
./install.sh --check      # report drift, change nothing, exit 1 if not clean
./install.sh --uninstall  # remove our files and only our sentence
```

## Requirements

OpenCode 2 for the plugin; on v1 it is skipped with a warning. Python 3 for the linter.

## Licenses

`skills/ste-writing` is CC0 1.0, from [mdlamar/ASD-STE100](https://github.com/mdlamar/ASD-STE100).
`skills/anti-slop-writing` is MIT, from [MariusAure/anti-slop-writing](https://github.com/MariusAure/anti-slop-writing).
Local modifications to both are recorded in `guidelines/ste-writing-local-deviations.md`.
