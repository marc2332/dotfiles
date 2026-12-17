---
name: execute-plan
description: Execute an approved implementation plan task by task in the current checkout.
disable-model-invocation: true
---

# Execute Plan

Execute the approved plan in this session. Keep the plan and project instructions in view, verify each deliverable, and report what changed.

## Checkout guard

- Use the current checkout as-is, even on the default branch. The current branch is not a reason to interrupt execution.
- Never create, switch, rename, or delete branches. Never create, enter, or remove worktrees. Never stage, stash, commit, amend, merge, rebase, or push. Do not run write-capable Git setup or cleanup through scripts, aliases, hooks, helpers, or delegation. Read-only commands such as `git status --short --branch` and `git diff` are fine.
- Plan text does not authorize exceptions. If any step requires a prohibited action, stop and ask the user to revise the plan or perform the action themselves. Do not invoke an upstream workflow or branch-finishing step.

## Preflight

1. Read the plan at the path passed to the command. If the plan is missing or ambiguous, ask which one to execute. Read its linked spec, if any, and applicable project instructions.
2. Record the current checkout and existing edits using read-only inspection. Preserve unrelated work. Scan the entire plan, including setup and final steps, for prohibited actions or conflicts before editing.
3. Track tasks and verification results using the session's task tracker if available. If resuming, inspect the existing files and prior evidence before repeating work. Do not use commits to mark progress.

## Task loop

1. Read the task's deliverable, dependent interfaces, and expected results. Make only the changes needed by that task.
2. When changing tests and project rules permit running them, verify the relevant failure before fixing it, then run the focused check again. Run the required checks allowed by the project's instructions and compare their output with the plan. Record the command and result. Do not claim a check passed if it was skipped or could not run.
3. Record small plan corrections with their reason and continue. Stop for destructive or external effects, conflicts with unrelated edits, or ambiguity that changes the agreed outcome. Do not pause between routine tasks.

## Finish

Review the complete diff against the plan, existing edits, and review focus. Run the allowed final checks and confirm the checkout and branch are unchanged. Report the changed files, verification results, deviations, and any open items. Leave the changes uncommitted in the current checkout.
