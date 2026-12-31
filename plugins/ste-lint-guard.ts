import { Plugin } from "@opencode/plugin"

// A session may run the STE linter this many times: once to see the violations,
// once to confirm the fix. Further runs are a loop, so they are refused.
const MAX_LINT_CALLS = 2

const EXEC_TOOLS = new Set(["shell", "execute", "bash"])
const counts = new Map<string, number>()

// Matches running the linter, not merely naming it. The skill invokes it as
// `python3 <path>ste-lint.py`, so that is the only shape counted. Mentioning the
// linter in a grep, a read, or a string does not count.
const INVOKE = /python3?\s+["']?[^\s"']*ste-lint\.py/

function isLintCall(event: any): boolean {
  if (!EXEC_TOOLS.has(event?.tool)) return false
  try {
    const parts: string[] = []
    for (const v of Object.values(event?.input ?? {})) {
      if (typeof v === "string") parts.push(v)
    }
    return INVOKE.test(parts.join("\n"))
  } catch {
    return false
  }
}

export default Plugin.define({
  id: "ste-lint-guard",
  async setup(ctx) {
    await ctx.tool.hook("execute.before", (event: any) => {
      if (!isLintCall(event)) return

      const key = String(event?.sessionID ?? "global")
      const n = (counts.get(key) ?? 0) + 1
      if (n > MAX_LINT_CALLS) {
        throw new Error(
          `ste-lint guard: this session already ran the linter ${MAX_LINT_CALLS} times. ` +
            `Do not run it again. Return the current text.`,
        )
      }
      if (counts.size > 500) counts.clear()
      counts.set(key, n)
    })
  },
})
