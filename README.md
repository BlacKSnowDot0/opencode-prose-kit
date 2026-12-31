# opencode-prose-kit

Two prose skills, one plugin, and one instruction sentence for OpenCode. Ready to install.

## Install

```
./install.sh
```

Idempotent, safe to re-run, prints every action it takes. No restart needed.

## Install with an agent

Copy one of these into a session on the target machine. Both are written to the agent.
Both install into `~/.config/opencode`, which affects every project on that machine.

**Install or repair**

```
Install the OpenCode prose kit from https://github.com/BlacKSnowDot0/opencode-prose-kit

Complete every step yourself by running the commands directly. Do not ask me to run
anything.

1. Clone the repo to /tmp/opencode-prose-kit, or run `git -C /tmp/opencode-prose-kit
   pull` if it is already there.
2. Run /tmp/opencode-prose-kit/install.sh
3. Run /tmp/opencode-prose-kit/install.sh --check. If it does not print "clean", run
   install.sh again and re-check.
4. Report what was installed, what was skipped, and every warning the installer printed.

Do not edit files in the kit or under ~/.config/opencode to make the install fit. If
something outside the kit blocks it, say what in your report.
```

**Remove**

```
Remove the OpenCode prose kit.

Complete every step yourself by running the commands directly. Do not ask me to run
anything.

1. Clone https://github.com/BlacKSnowDot0/opencode-prose-kit to /tmp/opencode-prose-kit
   if it is not already there.
2. Run /tmp/opencode-prose-kit/install.sh --uninstall
3. Report what was removed.

Do not delete anything else under ~/.config/opencode.
```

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
Both are vendored with local modifications.
