# Authoring model-visible instruction text

Applies to skills, AGENTS.md, system prompts, and tool descriptions.

## Rules

1. Write only what stays true after the authoring session ends. Exclude the current task, decisions, install state, version stamps, and references to one machine.
2. Never patch a third-party artifact to fit the local environment. Install it unmodified, wrap it, or skip it.
3. State minimal requirements. Exclude overviews and descriptions of what the subject is.
4. Do not restate rules that a linter, formatter, or compiler already enforces. Do not inline procedures for rare tasks; put those in a skill or a document.
5. Give each fact one home. Link instead of repeating.
6. Give the code precedence over prose. The user-level instruction file carries one sentence that says existing code wins when documentation and code disagree, and that the agent reports each inconsistency it finds.
7. Match the check to the failure. Use a linter for form. Use the test in rule 1 for unresolvable references. Use a paired with-and-without trial for behavior.
8. Review model-visible text in a fresh session that does not inherit the authoring conversation. Measure cost, not only task success.

## Tests

- Unresolvable reference: could a reader with no access to the authoring session resolve every reference and verify every claim?
- Portability: would the upstream author accept this diff?
- Bloat: is the file under 200 lines?
- Duplication: does any rule appear twice?
- Behavior: does a paired trial with and without the file change the outcome?
