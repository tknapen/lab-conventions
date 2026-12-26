# The branch report

Written when a branch is ready to merge, into the pull-request description (or
the chat message asking for the merge when there is no pull request). It is the
audit record of the code lane: months later, a reader should see what was asked
for, what was delivered and what was checked, without opening the diff.

## How to produce it

1. Run `just check` on the branch.
2. Call the `branch-auditor` subagent with the branch name and nothing else: no
   summary of what you did, no "it should pass". An audit that starts from the
   author's account tends to confirm it.
3. Fill the format below. Paste the auditor's report whole, as a quoted block:
   do not condense, reword or reorder it. The user asked for a view that is not
   yours, and a summary of it is your selection of what they see. Your own view
   goes after the block, labelled as yours.
4. Fix findings in new commits, and say in your notes which commit the auditor
   saw and what changed since. Run the auditor again when the fixes go beyond
   what it asked for.
5. No subagent tool in this environment: write the audit yourself, with the
   auditor's headings, under "Self-audited (no independent auditor available)".

## Format

```text
## Branch report: <branch>

Charter     <scope>
Out         <out of scope>
Done when   <conditions>
Log         <path, or "none: code-only branch">

Changed     <age>, <counted lines>        (from the status line)
  code      <files under src/, tests/, workflow/>
  analysis  <notebooks, configs>
  record    <decision log, docs>

Independent audit     the auditor's report, pasted whole as a quoted block
                      (outside the charter, done when, checks, claim status,
                      could not verify)

My notes on the audit only where you disagree or can add evidence

For you to decide
  <2-4 real options: merge / split out X / hold for Y>, with a lightly held
  recommendation
```

## What the report settles, and what it does not

- If the audit's claim status names a claim the merge would assert, this is not a
  code-lane merge: stop and ask. A merge certifies code only.
- A finding outside the charter is resolved before the merge: list it as
  a ride-along (a few lines, same files, no change in behaviour or analysis) or
  split it out.
- After the user merges: add one line to the decision log
  (`merged <sha>: code only; claim status unchanged`), delete the branch, remove
  its worktree.
