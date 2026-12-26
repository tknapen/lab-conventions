# The result tag

The claim lane's event. A result that leaves the working session (shown at a lab
meeting, used in a manuscript figure, sent to a collaborator) is tagged, so that
"what exactly did we show, from which code, checked how, and who decided" has one
answer months later. A tag records a status; it does not certify truth, and an
exploratory result can be tagged as exploratory.

## The gate: all four before proposing a tag

1. **Checklists.** `checking-robustness` done for the project's inference regime;
   `reporting-results` unit complete.
2. **Independent audit.** Call the `branch-auditor` subagent in claim mode with
   the analysis name and nothing else. Paste its report whole, as a quoted
   block, ahead of your proposal: do not condense or reword it. Your own view
   goes beneath it, labelled as yours. No subagent tool here: do the audit
   yourself and label it "self-audited".
3. **Adjudication.** The decision log holds a dated entry with the user's call:
   `adjudicated by <user>: candidate reading | settled`. A tag never upgrades a
   status; it records the one the user set. No entry: ask, do not tag.
4. **Provenance.** The producing commit is on the trunk, so its code went
   through a merge audit. If it is not, say so in the tag message.

An item that fails is reported to the user with the options (run the missing
check, tag as exploratory with the gap named, or do not tag). The user decides.

## The tag

```text
git tag -a result/<analysis>-<YYYY-MM-DD> <commit> -m "<message>"

<analysis>: <one-line reading, in "consistent with" language>
status: candidate reading | settled; exploratory | confirmatory; regime A | B
robustness: sweep <done | not done | n/a>; controls <...>; sensitivity <...>
adjudicated: <date>, <log path>
notebook: <path>
audit: independent | self-audited; open items: <none | list>
```

Show the message and create the tag on the user's go-ahead. Pushing tags is the
user's to confirm. `git tag -l 'result/*' -n9` lists every audited result with
its status.
