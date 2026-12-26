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
3. Fill the format below. Sections marked *(auditor)* carry the auditor's text
   unchanged. Where you disagree, add your view beneath it, labelled as yours;
   do not edit or drop the auditor's. The user reads both.
4. No subagent tool in this environment: write those sections yourself under
   the heading "self-audited (no independent auditor available)".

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

Outside the charter   (auditor)
Done when             (auditor)
Checks                (auditor)
Claim status          (auditor)
Could not verify      (auditor)

For you to decide
  <2-4 real options: merge / split out X / hold for Y>, with a lightly held
  recommendation
```

## What the report settles, and what it does not

- If "Claim status" names a claim the merge would assert, this is not a
  code-lane merge: stop and ask. A merge certifies code only.
- A finding under "Outside the charter" is resolved before the merge: list it as
  a ride-along (a few lines, same files, no change in behaviour or analysis) or
  split it out.
- After the user merges: add one line to the decision log
  (`merged <sha>: code only; claim status unchanged`), delete the branch, remove
  its worktree.
