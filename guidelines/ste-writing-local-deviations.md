# ste-writing: local deviations from upstream

Source: github.com/mdlamar/ASD-STE100, `skill/ste-writing/SKILL.md` and
`scripts/ste-lint.py` (CC0 1.0). Reapply after any upstream update. Verify with
`diff` against the upstream files.

## Removed

- The paragraph about the `ste-relay` plugin and the Claude Code equivalent. It named a
  plugin that is not installed and a different harness. The plugin targets the OpenCode V1
  plugin API and does not load on V2.
- The fallback that told the reader to run `./install.sh` when the linter is missing.

## Changed in SKILL.md

- The linter runs from the skill's own base directory (`scripts/ste-lint.py`) instead of a
  binary on PATH. This keeps the skill portable and needs no environment setup.
- Sentence length: `Max 20 words.` Upstream allowed 25 for descriptive sentences, but the
  linter flags any sentence over 20. The prose rule now matches the tool.
- Self-lint no longer repeats the sentence-length rule. It lived in the rules, the
  self-lint list, and the linter.
- Linter framing: it checks form only, and a passing score is a floor on form rather than
  evidence of quality. Rewording to dodge a pattern is disallowed.

## Changed in scripts/ste-lint.py

Upstream always printed a score and exited 0, so there was always a number to minimise.
The script now prints `PASS` or `FAIL` and exits 0 below 2.0 violations per 100 words,
1 otherwise. Text under 40 words always passes, because the per-100-word rate is noise at
that length. This makes the check self-terminating.

## Measured reasons

Twelve sessions with the original linter: runs that loaded the skill read the linter
source, then looped to reach 0 violations. One spent 21 turns and 11 lint calls. The
result had the fewest words of any run and the highest filler density. Form compliance and
prose quality moved in opposite directions.

Twelve more sessions after adding a prose instruction to stop looping: it did not hold.
Cells still ran 6, 7, and 11 lint calls. The linter's violation list is a concrete
worklist, and a negative constraint in a file loses to it. That is why the threshold moved
into the tool.

Twelve more sessions with the threshold in the tool: the worst cell fell from 11 lint calls
to 5, and total cost from $0.374 to $0.270. Looping did not stop. That is why the plugin
exists.

## Plugin

`~/.config/opencode/plugins/ste-lint-guard.ts` refuses a third `ste-lint` invocation per
session. Two calls are allowed: one to read the violations, one to confirm the fix. It
keys on `event.sessionID`, which the V2 `execute.before` tool hook provides. Verified live:
a third call is refused with a tool error, and a second session is unaffected.
