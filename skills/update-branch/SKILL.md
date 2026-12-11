---
name: update-branch
description: Fetch and merge the remote default branch into the current Git branch without pushing. Use when asked to update a branch from the default branch and resolve merge conflicts locally.
---

# Update branch

Update the current Git branch from the latest default branch of its base repository. Run the workflow now. Do not push or change remote repository state.

1. Check the current branch, worktree status, and remotes. Stop if HEAD is detached or an unrelated Git operation is active. If an existing merge is clearly from this workflow, record its `MERGE_HEAD` and resume at step 4 without fetching again. Before starting a new merge, stop if the worktree has staged, unstaged, or untracked changes.
2. Identify the base repository's remote. Use `origin` for an ordinary clone. In a fork, use the remote for the upstream repository if confirmed. If the base remote is ambiguous, ask instead of guessing. Run `git ls-remote --symref <remote> HEAD` and read the default branch from the symbolic ref. Stop if it cannot be determined. Fetch with `git fetch <remote> refs/heads/<default-branch>`. Only after a successful fetch, record the exact commit from `git rev-parse --verify FETCH_HEAD`.
3. If already on the default branch, update it only with `git merge --ff-only --no-overwrite-ignore <fetched-commit>`. Otherwise run `git merge --no-edit --no-overwrite-ignore <fetched-commit>` on the current branch. Do not rebase or reset. This invocation authorizes only the local merge commit needed to integrate the fetched changes.
4. If the merge conflicts, inspect the unmerged paths and the changes on both sides. Resolve each conflict while preserving the intent of both branches. Do not take one side wholesale. Stage only resolved paths. If a resolution is ambiguous, ask and leave the merge in progress. Once all conflicts are resolved and the staged diff is checked, finish with `GIT_EDITOR=true git merge --continue`.
5. Verify the expected branch is still checked out, the fetched commit is an ancestor of HEAD, and no merge or unmerged paths remain. Run a quick project check when available. Report the source branch, any conflict resolutions, and that nothing was pushed.
