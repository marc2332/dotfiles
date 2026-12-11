---
name: rebase
description: Immediately rebase the current Git branch or GitHub PR stack. Stash and restore local edits, resolve conflicts, and leave the result local for the user to push.
---

# Rebase

## Preflight

- Invocation is the request to start. Run the preflight and proceed directly to the rebase without asking for confirmation or presenting a plan and waiting. A bare invocation needs no arguments.
- Identify the current branch, working tree state, and remotes. Resume an in-progress rebase if it clearly belongs to the branch or stack being rebased. For a new rebase, stop on detached HEAD or an unrelated operation in progress. A dirty working tree alone is not a blocker. Use the stash workflow below.
- Keep the rebase local. Never run a command that pushes or updates GitHub state. The user must run any push themselves after reviewing the result.
- On GitHub, run `gh stack view --json` to check local stack membership. An explicit not-in-a-stack result only rules out local tracking. If the branch has a GitHub PR, identify the exact head repository and branch, then use `gh stack checkout <pr-url>` to discover and adopt any remote-only stack. Recheck the checkout and stack afterward. Proceed as standalone only when there is no stack match. Missing tooling, auth failures, and ambiguous or failed lookups are not evidence of non-membership. For non-GitHub repositories, use the standalone workflow.

## GitHub stack

1. Use the stack's configured trunk and order. If the user names a different base, stop and clarify rather than changing the stack topology or rebasing one layer with plain Git.
2. Do not run `gh stack sync`, since it can push the whole stack and update its GitHub stack links. Run `gh stack rebase` to fetch the latest base and cascade through the stack.
3. Resolve conflicts in the worktree reported by the command and use `GIT_EDITOR=true gh stack rebase --continue` after each round. Do not substitute `git rebase --continue` for the stack command.
4. After verification, tell the user they can run `gh stack push` themselves to publish the active branches in the stack.

## Standalone branch

1. Resolve the base repository and its remote from the checkout. For a GitHub PR, prefer the PR's base repository rather than the head fork. For a typical clone, use `origin`. Use the branch the user named, or query the selected remote with `git ls-remote --symref <remote> HEAD` and use the branch that `HEAD` points to. Do not guess `main` or use the PR's target branch as the default. Fetch the selected base and rebase onto the freshly fetched ref. If the branch is already the base, report that there is nothing to rebase.
2. If the feature branch has a remote counterpart, fetch it as well and record its tip for the push handoff. If it is ahead, fast-forward the local branch first. If it has diverged, stop rather than overwriting remote-only work.
3. Run `git rebase` onto the fetched base. Resolve conflicts and repeat `GIT_EDITOR=true git rebase --continue` until it completes to keep existing commit messages without opening an editor.
4. After verification, give the user a push command for the current branch and its confirmed destination. Suggest a normal push where possible. If rewriting an existing remote branch is necessary, include `--force-with-lease=<destination-ref>:<recorded-tip>` and an explicit destination refspec. If the destination is unclear, say so instead of guessing. Never suggest force-pushing a base branch.

## Preserve local edits

1. Before any checkout, fast-forward, or rebase that needs a clean tree, stash staged, unstaged, and untracked changes in the current worktree with `git stash push --include-untracked -m <unique-rebase-label>`. Record the original branch, worktree, and exact stash commit ID. Verify that the stash was created and the worktree is clean before continuing. Leave ignored files and other worktrees alone.
2. Finish the rebase before restoring the stash. Once back on the original branch in its worktree, run `git stash apply --index <stash-id>` to restore the staging state as well as the edits. If index restoration fails and Git left the index and worktree unchanged, retry once without `--index`. Never apply twice over a partial restore. If the rebase pauses and needs user input, keep the stash intact and report its ID for the next invocation. When resuming, reuse the recorded stash rather than creating another. If the rebase cannot start and no operation is active, restore the stash on the original branch if it is safe to do so.
3. If applying the stash conflicts, inspect the unmerged paths and compare the rebased files with the stash. Resolve the affected files while preserving the rebased changes and the user's edits. Stage resolved paths to clear the conflict entries, then restore their original staged or unstaged state where possible. Do not commit the restored edits or run a rebase continuation for stash conflicts. If an untracked path collides with a rebased file, preserve both versions rather than overwriting either.
4. Verify that the original edits and untracked files are restored and no unmerged paths remain. Drop only the recorded stash entry after verifying its identity and restoration. If anything could not be restored or verified, keep the stash and report its ID and what remains. A dirty worktree after restoration is expected.

## Resolve and verify

- At each rebase stop, inspect `git status`, the unmerged paths, and `git rebase --show-current-patch`. Preserve the intent of both the base and the commit being replayed. Do not apply a blanket ours or theirs resolution. Stage only resolved paths and continue with the same tool that started the rebase. If the correct resolution is unclear, stop and ask. Do not skip commits or abort without direction.
- Verify that the rebase completed, the expected branch or stack is intact, and no conflicts remain. Run a quick project check when available. Do not suggest a push if the rebase is incomplete or a check failed.
- Report the branch or stack, the base, whether local edits were restored, any notable conflict resolutions, and that nothing was pushed.
