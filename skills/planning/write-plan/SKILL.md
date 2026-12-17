---
name: write-plan
description: Turn an agreed design or request into a task-by-task implementation plan.
disable-model-invocation: true
---

# Write Plan

Write for an engineer who knows the language but has not seen this codebase or request. Record decisions about interfaces, behavior, and verification. Leave routine implementation details to the executor.

## Scope

1. Read the request, design if supplied, project instructions, and relevant code. Separate independent deliverables. Ask only about gaps that would materially change the plan.
2. Map the files and their responsibilities before splitting the work into tasks. Order tasks by dependency and make each deliverable independently checkable where practical.
3. Stay in the current checkout, including on the default branch. Do not create or switch branches, manage worktrees, stage files, commit, or push. Do not add such steps to the plan. If the task requires one of those actions, stop and ask. Do not start implementation.

## Plan format

Save to `docs/plans/YYYY-MM-DD-<topic>.md` unless the user or project provides another location. Include:

- **Goal:** one sentence describing the result.
- **Design:** link to the spec if there is one, with a short summary of the approach.
- **Global constraints:** project rules, exact requirements, and what is out of scope.
- **Review focus:** the most likely edge cases, regressions, or gaps in verification.
- **Tasks:** numbered deliverables with exact paths and the interfaces each task consumes or produces. Use `- [ ]` for small, ordered steps. Include concrete behavior to verify and commands with expected results. Where tests are appropriate under project rules, specify the failing case, the change, and the focused passing check.
- **Final verification:** the smallest useful checks for the combined change, with expected results.

## Self-review and handoff

Check the plan against the request. Confirm that shared names and types agree across tasks, important edge cases have a check, and no step changes Git state or depends on an unavailable tool. Fix gaps before handing off.

Link the plan and stop. Tell the user they can review it and run `/skill:execute-plan <path>` when ready. Do not load execution yourself.
