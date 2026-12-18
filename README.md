# worktree-flow

Create and remove isolated git worktrees for short experiments. The commands keep branch names predictable, avoid collisions, and clean up the parent repository when an experiment ends.

## Quick start

```sh
bin/wt-new trial-a
# preparing worktree (new branch 'wt/trial-a')
# /path/to/repo/.worktrees/trial-a
cd .worktrees/trial-a
# ... run the experiment ...
cd ../..
bin/wt-rm trial-a
# removed branch wt/trial-a
# removed worktree /path/to/repo/.worktrees/trial-a
```

## How it works

wt-new validates the experiment name, resolves the repository root with git rev-parse, and creates a worktree under .worktrees/NAME. The branch is always wt/NAME.

wt-rm looks up the registered worktree, removes it with git worktree remove, then deletes the branch only when git branch -d reports it as merged. Unmerged branches are kept and reported.

Both commands refuse names containing slashes, parent-directory segments, or characters outside A-Z, a-z, 0-9, dot, underscore, and hyphen.

## Commands and environment

| Command | Effect |
| --- | --- |
| bin/wt-new NAME | Create .worktrees/NAME on branch wt/NAME |
| bin/wt-new --base REF NAME | Create from REF instead of HEAD |
| bin/wt-rm NAME | Remove worktree and try to delete the branch |
| bin/wt-rm -k NAME | Remove worktree but keep the branch |
| bin/wt-rm -f NAME | Force removal when the worktree has local changes |

WT_ROOT changes the parent directory. An absolute value is used as-is; a relative value is resolved from the repository root.

```sh
WT_ROOT=/tmp/experiments bin/wt-new trial-b
# /tmp/experiments/trial-b
```

## Output and layout

Successful creation prints the absolute worktree path on stdout. Removal prints a short branch status and the removed path. Errors go to stderr and return non-zero.

```text
repo/
  .worktrees/
    trial-a/
  bin/
    wt-new
    wt-rm
  lib/
    wt-common.sh
  tests/
    run.sh
```

## Development and tests

Run the smoke tests from the repository root:

```sh
bash tests/run.sh
```

The tests create a temporary repository, exercise creation, duplicate rejection, invalid names, branch retention, and cleanup. They do not require network access.

## Limitations and license

The helper assumes a normal git checkout. It does not manage bare repositories, submodules, or worktree locks. Branch deletion uses git branch -d, so unmerged experiments stay recoverable until you remove them manually.

Released under the MIT license. See LICENSE for the full text.
