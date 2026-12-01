---
name: code-review-global
description: Review the current branch before its PR goes to reviewers - find bugs with the host's own reviewer plus the Standards and Spec code-review, rank every finding P0 to P3, then walk through them one at a time, priorities before nits, letting the user pick Discuss, Approve, Work on it, or Skip, apply the fixes, and end with a decisions table. Use when the user asks to self-review, pre-review, or go through review findings on their own branch before requesting review.
---

# Code Review (global)

Review the branch the way a reviewer would, then go through every finding with the user, one finding per decision. It is `review-address-global` with the review run locally: there are no PR threads, so nothing is posted, and each decision lands in the closing decisions table instead.

This skill edits code. Committing and pushing belong to the user's own workflow.

## The four choices

| Choice         | Meaning                                                                                    | Code change | Decision in the table          |
| -------------- | ------------------------------------------------------------------------------------------ | ----------- | ------------------------------ |
| **Discuss**    | Talk it through first: explain your read, show the code, answer questions. Then ask again. | none yet    | nothing yet                    |
| **Approve**    | The finding is valid, but the code stays as it is in this PR.                              | none        | Deferred, with why not now     |
| **Work on it** | You fix it.                                                                                | yes         | Fixed, with what changed       |
| **Skip**       | Not applicable or a false positive.                                                        | none        | Skipped, with why it does not apply |

Keep this order every time so the user builds muscle memory, and add "(Recommended)" to the label of the choice you would pick. Each option's description states its consequence, since "Approve" alone does not say that the code stays unchanged. A free-text answer is a Discuss with that direction.

## Asking the user

- **Host with a multiple-choice tool** (for example `AskUserQuestion` in Claude Code): the dialog can hide text printed earlier in the turn, so the finding has to be inside the dialog. Give every option a `preview` that starts with the finding and ends with that option's consequence: the proposed diff for Work on it, the drafted reason for Approve and Skip, "talk it through before deciding" for Discuss.
- **Host without one** (for example Codex outside plan mode): print the finding block, then the numbered list `1. Discuss  2. Approve  3. Work on it  4. Skip` with one line of consequence each, and end the turn. Accept a number, a word, or free text.

## Steps

### 1. Run the review

The review has three axes, kept separate the whole way through:

- **Bugs**: does the change break? Run by the host's own reviewer (below).
- **Standards** and **Spec**: does it follow the repo's standards, and does it do what the ticket asked? Run by the `code-review` skill.

Start the Bugs run first (it is the slowest), then the `code-review` axes, all in parallel.

**Fixed point.** Use the one the user gave. Otherwise use the merge-base with the default branch, without asking:

```bash
git fetch origin --quiet
default_ref=$(git symbolic-ref --short refs/remotes/origin/HEAD)   # e.g. origin/main
base=$(git merge-base "$default_ref" HEAD)
```

When `git status --porcelain` shows uncommitted changes, they are part of what goes up for review: every axis covers the commits since `$base` plus the working tree, including untracked files (`git ls-files --others --exclude-standard`).

#### Bugs axis

- **Claude Code**: spawn two bug sub-agents in parallel, both with the diff command, the commit list, the ticket (if found), and the bug brief below. Agent A works from the diff alone; agent B reads the surrounding code of each changed hunk.
- **Codex**: run Codex's built-in reviewer in the background. It takes several minutes and needs network, so request escalation if the sandbox blocks it:

  ```bash
  out_dir=$(mktemp -d)
  codex exec review --ephemeral --base "$default_ref" -o "$out_dir/commits.md"   # commits since the base
  codex exec review --ephemeral --uncommitted -o "$out_dir/uncommitted.md"       # only when the tree is dirty
  ```

  Run the two in parallel when both apply. Each output ends with a list of entries, each a `[P0]` to `[P3]` priority, a title, and `<path>:<lines>`; drop duplicates between the two files. When `codex` is missing or the run fails, spawn the two bug sub-agents as Claude Code does.

**Bug brief** (adapted from Anthropic's code-review plugin): "Find bugs this change introduces. Flag only high-signal issues: code that will fail to compile, parse, or resolve (type errors, missing imports, unresolved references); logic that gives wrong results; security holes, data loss, or broken error handling in the changed code. Leave out pre-existing issues, style and quality, issues a linter catches, and anything you cannot confirm from the code; if you are not certain an issue is real, leave it out. For each issue give a priority (P0 blocks release, P1 must fix before merge, P2 should fix, P3 minor), `file:line`, the failure scenario (inputs or state, then the wrong outcome), and a suggested fix. Under 400 words."

#### Standards and Spec axes

Read the `code-review` skill at `../code-review/SKILL.md` (a sibling of this skill's directory) and run its steps 1 to 4, with these adaptations:

- **Fixed point**: the one above. With uncommitted changes, diff with `git diff "$base"` (working tree against the base) in place of the three-dot form, and give the sub-agents the untracked files.
- **Spec source**: also look for a ticket key (such as `ENG-1234`) or issue number in the branch name. Fetch it with whatever tracker access the host has (`gh issue view`, a Jira tool or CLI). With no tracker access, ask the user for the spec, and skip the Spec axis if there is none.
- **Sub-agent briefs**: add "cite `file:line` for every finding" to both briefs. A host without sub-agents runs the axes one after the other, finishing each report before starting the next.

The step is done when every axis has reported (Spec may report "no spec available").

### 2. Verify, prioritize, and show the overview

Split every report into findings: one finding is one claim at one location. Merge duplicates, such as the same bug from both bug agents or from Codex and a Standards report, keeping every axis that raised it.

Then read the code at each finding's `file:line` and grade it on what the code shows, not on the reviewer's confidence:

| Priority | Meaning                                                                                                             |
| -------- | ------------------------------------------------------------------------------------------------------------------- |
| **P0**   | Blocks the release: crash, data loss, or a security hole on a common path.                                          |
| **P1**   | Must fix before merge: wrong results or a broken flow that users will hit.                                          |
| **P2**   | Should fix in this PR: a real bug on an edge case, a missing spec requirement, or a hard standard violation.        |
| **P3**   | Nit: judgement-call smells, naming, style, test hygiene, and any finding that did not hold up against the code.     |

A priority from the reviewer (Codex gives one) is the starting point; when your grade differs, say so in the overview line (`P1, Codex said P2`).

Order the findings by priority, P0 first, and within one priority Bugs, then Spec, then Standards. This number is the finding's number from here on.

```
Findings on <branch> vs <base short sha>: <count>
P1
  1. Bugs       src/cache.ts:230   Timestamps can collide under parallel writes
P2
  2. Spec       src/orders.ts:88   Cancelled orders not excluded (ENG-1234 AC 2)
  3. Standards  src/api.ts:12      Uses enum, AGENTS.md bans it
P3 (nits)
  4. Standards  src/retry.ts:40    Duplicated retry loop
  5. Bugs       src/sync.ts:40     Missing await on save (does not hold up: save is sync)
```

The step is done when every finding in every report has a priority and appears in the overview. With zero findings, say the branch is clean on all axes and stop.

### 3. Go through the findings one at a time

Go in overview order: every P0 to P2 finding first, then the nits. When the last P2 is decided, say so in one line ("Priorities done, now the N nits") and carry on with P3.

For each finding:

1. **Read the code** at `file:line` again: fixes to earlier findings move lines and can settle later ones. Form your read: is it real, and is it worth fixing in this PR? Note what changes the calculus (the fix is wider than it looks, an earlier fix already covers it, a repo standard overrides a baseline smell).
2. **Show the finding**:

   ```
   Finding 3/5 - P2 - Standards - src/api.ts:12

   <the finding, with the cited standard or spec line>

   My read: <valid or not, and why, in one to three lines>
   Proposed fix: <diff, when you think it should be fixed>
   ```

3. **Ask** with the four choices (see "Asking the user").
4. **Act on the choice**:
   - **Discuss**: talk it through until the user is ready, then ask again with all four choices.
   - **Approve**: draft a one-line reason the code stays as it is (from the discussion, or ask), and let the user confirm or edit it.
   - **Work on it**: apply the fix, then run the repo's own checks for the affected code (find them in `AGENTS.md`, `CLAUDE.md`, contributing docs, package scripts, or the Makefile). Show the resulting diff. Fix a failing check before moving on, or report it to the user.
   - **Skip**: draft a one-line reason it does not apply, and let the user confirm or edit it.
5. **Record the outcome**: one sentence in plain language a reviewer would understand (what changed, or why the code stays). Append it as a row to the decisions log at `<scratch>/code-review-global/<repo>-<branch>.md`, where `<scratch>` is the scratch directory the host designates, else `${TMPDIR:-/tmp}`. The log keeps the decisions through a context reset; start it with the overview list when the first decision lands.

The step is done when every finding has an outcome, or the user has said to stop.

### 4. Show the decisions table

Read the decisions log back and end with one table holding every finding from the overview, in overview order:

```
| #  | Priority | Axis      | Location         | Finding                       | Decision | Note                                                |
| -- | -------- | --------- | ---------------- | ----------------------------- | -------- | --------------------------------------------------- |
| 1  | P1       | Bugs      | src/cache.ts:230 | Timestamps can collide        | Fixed    | Switched to a monotonic counter; tests pass         |
| 2  | P2       | Spec      | src/orders.ts:88 | Cancelled orders not excluded | Skipped  | AC 2 covers drafts only, cancelled already filtered |
| 3  | P2       | Standards | src/api.ts:12    | Uses enum, AGENTS.md bans it  | Deferred | Shared with three services, gets its own PR         |
| 4  | P3       | Standards | src/retry.ts:40  | Duplicated retry loop         | Pending  | Stopped before the nits                             |
```

Decision is `Fixed`, `Deferred` (Approve), `Skipped`, or `Pending` (the user stopped first). Under the table:

- the Deferred rows as a ready-to-paste block for the PR description, so reviewers see what is knowingly out of scope;
- when anything was fixed, that the changes are uncommitted, with a pointer to the user's commit workflow (the repo's commit conventions or their commit skill).

Then delete the decisions log.
