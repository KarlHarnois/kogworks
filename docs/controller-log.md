# Controller log

This document specifies what `kogworks controller` prints while it runs. The log is for the person who runs the controller in a terminal and looks at it from time to time.

The controller starts and messages sessions through the session runner named by the factory's `runner` field. `ringleader` is the only runner today, so the command labels below start with `ringleader`.

## Principles

1. Each item line shows one roadmap item and where it is in its lifecycle.
2. The log shows what `rmap` records. It shows nothing that the controller cannot read.
3. The log is append-only text. It is not a full-screen interface.
4. Color marks meaning and is never the only signal. Every state also has a glyph or a word.
5. The log goes to stderr. Nothing else that the controller prints goes to stdout.

## Example

At 118 columns:

```
14:02:11  ● controller started  factory-mvp · manager kw-manager · 3/6 active

14:02:12  rm-8bdc  build ▸ review ○ merge ○  building            Disarm auto-merge when the approved head changes or …
14:02:13  rm-35cb  build ▸ review ○ merge ○  building            Add kogworks check and remove the module and format …
14:02:40  rm-c41e  write ▸ accept ○          researching         Compare OSC 8 hyperlink support across terminals
14:05:40  rm-8bdc  build ✓ review ▸ merge ○  reviewing behavior  Disarm auto-merge when the approved head changes or …
14:09:12  rm-8bdc  build ✓ review ↺ merge ○  changes (behavior)  Disarm auto-merge when the approved head changes or …
          ├─ criterion 2  no test shows the disarm when the approved head changes
          ├─ criterion 4  the return to fixing leaves auto-merge armed
          ╰─ reviewer     review-rm-8bdc-7da1703, behavior review
14:09:40  rm-8bdc  build ▸ review ↺ merge ○  fixing (2)          Disarm auto-merge when the approved head changes or …
14:14:40  controller  no change for 5m
          ├─ running  rm-8bdc fixing 5m · rm-35cb building 12m · rm-c41e researching 12m
          ╰─ merged   0 since 14:02
14:15:03  rm-8bdc  build ✓ review ▸ merge ○  reviewing behavior  Disarm auto-merge when the approved head changes or …
14:17:44  rm-8bdc  build ✓ review ✓ merge ▸  merging             Disarm auto-merge when the approved head changes or …
14:18:40  rm-8bdc  build ✓ review ✓ merge ✓  merged #33          Disarm auto-merge when the approved head changes or …
14:18:41  rm-9a01  build ▸ review ○ merge ○  building            Show a heartbeat line while the controller waits on …
14:19:20  rm-c41e  write ✓ accept ▸          reported            Compare OSC 8 hyperlink support across terminals
14:20:05  rm-c41e  write ✓ accept ✓          accepted            Compare OSC 8 hyperlink support across terminals
14:20:30  rm-d210  write ▸ accept ○          designing           Lay out the stop summary for narrow terminals
14:21:47  rm-35cb  build ✓ review ▸ merge ○  reviewing behavior  Add kogworks check and remove the module and format …
14:22:30  rm-35cb  build ✓ review ✓ merge ▸  merging             Add kogworks check and remove the module and format …
14:23:02  rm-35cb  build ✓ review ✓ merge ↺  refused             Add kogworks check and remove the module and format …
          ├─ error    PR 34 is not approved at head 9f1c2ab
          ├─ pr       #34  build-rm-35cb
          ├─ manager  message sent to kw-manager
          ╰─ next     the item waits for a new approval
14:25:40  ■ controller stopped  1 merged · 1 accepted · 1 failed · 2/6 active
          ├─ running  rm-9a01 building 4m · its session keeps running
          ├─ running  rm-d210 designing 3m · its session keeps running
          ╰─ rerun    kogworks controller --repo . --poll 30
```

Below 110 columns the track shows glyphs only:

```
14:02:12  rm-8bdc  ▸○○  building            Disarm auto-merge when the approved…
14:02:13  rm-35cb  ▸○○  building            Add kogworks check and remove the m…
14:02:40  rm-c41e  ▸○   researching         Compare OSC 8 hyperlink support acr…
14:05:40  rm-8bdc  ✓▸○  reviewing behavior  Disarm auto-merge when the approved…
14:09:12  rm-8bdc  ✓↺○  changes (behavior)  Disarm auto-merge when the approved…
          ├─ criterion 2  no test shows the disarm when the approved head
          │               changes
```

## Line kinds

| Line | Shape |
|---|---|
| Start | `time  ● controller started  <name> · manager <session> · <n>/<max> active` |
| Item | `time  id  track  status  title` |
| Sub-line | `├─ label  value`, indented under the item ID |
| Alive | `time  controller  no change for <n>m` followed by a `running` and a `merged` sub-line |
| Stop | `time  ■ controller stopped  <counts>` followed by sub-lines |
| Controller failure | `time  controller  <status>` followed by sub-lines |
| Retrying | `time  controller  <command> retrying` followed by an `error`, an `exit` and a `next` sub-line |
| Skipped event | `time  controller  skipped event <id>: <reason>`, with no sub-lines |

Columns are two spaces apart. The time is local wall-clock time as `HH:MM:SS`.

The start line follows the replayed lines, or is the first line of a run when no line is replayed. It divides the lines of earlier runs from the lines of this run. It ends with `<n>/<max> active`, such as `6/6 active`, so you see at a glance whether the roadmap has a free slot. `<n>` is the count of the roadmap's active items: the items in the status `dispatched`, `reported`, `in_review`, `fixing` or `merging` when the controller starts. It prints even when it is 0. `<max>` is the roadmap's max active in rmap. When the roadmap has no max active, or the controller stops before it reads one, the line ends with `<n> active`.

When no manager is configured, the start line reads `no manager` in yellow in place of `manager <session>`.

## Replay at start

When the controller starts, it replays the work already in progress, so the log shows the state of the roadmap without waiting for the next change.

1. An active item is an item of the controller's roadmap in the status `dispatched`, `reported`, `in_review`, `fixing` or `merging`.
2. For each active item, the controller prints one item line for the latest event that the live log prints a line for. The line is the same line, with the same track, status, title, colors and sub-lines, as the live log prints for that event. A settled decision or a ruling is never that event.
3. The time of a replayed line is the local time of its event, with no date.
4. The replayed lines are in event order, oldest first. The start line prints after them with the start time.
5. `n` in a replayed `fixing (n)` counts every move of the item to `fixing`, as the live log does.
6. An active item with no printable event prints no line. With no active item, the start line prints alone.
7. The live log then starts after the latest event at start, so no event prints twice in one run.
8. A failed or malformed `rmap log` at start stops the controller as a controller failure, before the start line.

For a controller started at 03:14:50 with three active items:

```
02:31:07  rm-9eca  build ▸ review ○ merge ○  building            Print lifecycle lines in the controller log from the…
03:02:44  rm-b33c  build ✓ review ▸ merge ○  reviewing behavior  Color the banner, time, item ID, tree and stop block…
03:10:19  rm-ab9c  build ▸ review ↺ merge ○  fixing (2)          Branch the worker brief on the item kind
03:14:50  ● controller started  factory-mvp · manager kw-manager · 3/6 active
03:15:21  rm-e296  build ▸ review ○ merge ○  building            Drop the ● mark from the controller log banner
```

The start line divides the lines of earlier runs from the lines of this run: each line above it replays an event from before the start, and each line below it is a change seen by this run.

## Item line

### Track

The track shows the lifecycle. The status shows the kind.

| Item kind | Track | Source statuses in `rmap` |
|---|---|---|
| build | `build review merge` | `dispatched`, `in_review`, `fixing`, `merging`, `merged` |
| research, design, any other kind | `write accept` | `dispatched`, `reported`, `accepted` |
| decision | `raise decide` | the actor of the decision's action in `rmap next`: `manager` to raise, `user` to decide; `raise ✓ decide ✓` once the decision is accepted, `raise ✓ decide ↺` once it is rejected |

Each stage is followed by one glyph:

| Glyph | Meaning | Style |
|---|---|---|
| `▸` | active | stage name bold, glyph cyan |
| `✓` | done | stage name gray, glyph green |
| `○` | not reached, or waiting to start again | stage name and glyph gray |
| `↺` | sent back by a reviewer, or a merge failure or failed session start that keeps the controller running | stage name bold, glyph yellow |
| `✗` | failed, and the controller stops | stage name bold, glyph red |

The track is padded to the width of the build track so the status column lines up.

Below 110 columns the track shows only the glyphs, for example `✓▸○` or `▸○`, padded to three glyphs.

### Status

The status column is 18 characters wide, the length of the longest status, so the title starts in the same column on every item line. The status carries no SHA and no duration.

A build's head gets a behavior review and, when the factory has a design reviewer, a design review. Both share the one `review` step of the track, and the status names the kind of review that rmap recorded when the review started or when it recorded the verdict. A review that started before rmap recorded review kinds prints `reviewing` with no kind. The log never guesses the kind from the session name.

| Status | Kind | When | Style |
|---|---|---|---|
| `building` | build | the item is claimed | gray |
| `researching` | research | the item is claimed | gray |
| `designing` | design | the item is claimed | gray |
| `working` | other | the item is claimed | gray |
| `reviewing behavior` | build | a behavior review session starts | gray |
| `reviewing design` | build | a design review session starts | gray |
| `reviewing` | build | a review session starts that rmap recorded with no kind | gray |
| `verifying` | build | a verify session starts | gray |
| `changes (behavior)` | build | a behavior review records the verdict `changes` | yellow |
| `changes (design)` | build | a design review records the verdict `changes` | yellow |
| `fixing (n)` | build | the item moves to `fixing`; `n` is the round that follows | gray |
| `new head` | build | a new head is recorded during a review | yellow |
| `approval carried` | build | rmap carries the approved head's verdicts to a new head that only merges the base cleanly | green |
| `abandoned` | build | a review session ends with no verdict | yellow |
| `waiting` | any | the controller starts a worker or reviewer session that ringleader does not list | yellow |
| `waiting` | any | an action of the item first waits on the manager or the user, or still waits when the stall time passes | yellow |
| `merging` | build | the item moves to `merging` | gray |
| `merged #n` | build | the item closes as `merged`; `#n` is the pull request | `merged` green |
| `reported` | research, design | the item moves to `reported` | gray |
| `accepted` | research, design | the item closes as `accepted` | green |
| `accepted` | decision | the owner accepts the decision | green |
| `rejected` | decision | the owner rejects the decision | yellow |
| `ruling` | any | a ruling is recorded for the item; the track is the item's current track | gray |
| `timed out` | build | merge failure: the pull request did not merge in time, and the item went back to `fixing` | yellow while the controller keeps running, bold red when it stops |
| `refused` | build | merge failure: a repository setting blocks the merge, the item went back to `fixing`, or the approval is gone | yellow while the controller keeps running, bold red when it stops |
| `restarted` | any | the controller restarted a worker or reviewer session that exited or stopped on its turn | yellow |
| `waiting` | any | the controller nudged a worker or reviewer session that waited at its prompt on its turn, or gave up on it | yellow |
| `stuck` | any | the controller gave up on a session that exited or stopped, or could not restart it | bold red |
| `failed` | any | a command failed; the `✗` on the track shows the stage | bold red |
| `failed` | any | a worker or reviewer session failed to start; the controller keeps running, and the `↺` on the track shows the stage | yellow |

Red statuses stop the controller. Yellow statuses do not.

### Merge

The controller merges a pull request itself and never arms GitHub auto-merge. The controller prints `merging` once, when the item moves to `merging`. On each pass, the controller reads the pull request of each build in `merging` once:

- An already merged pull request: the controller closes the item and prints `merged #n`.
- The merge state `CLEAN`, `HAS_HOOKS` or `UNSTABLE`: the controller runs `gh pr merge <n> --merge --match-head-commit <approved head>`. In the same pass or the next, the controller closes the item and prints `merged #n` once the pull request reports merged.
- Any other merge state: the controller prints nothing and reads the pull request again on the next pass. A running check and an unknown state each wait this way.
- A merge that GitHub refuses as not mergeable yet waits for the next pass too.

Before it moves a build to `merging`, the controller reads the item with `rmap item show`. When the item is in `fixing`, the controller reads `rmap next` again. When rmap no longer lists the merge, the controller drops it with no line and no message to the manager. When rmap still lists the merge, the failure prints as `refused` with the error `merge: <item>: rmap lists merge, but the item is fixing; PR <n> was not merged`, and it keeps the controller running as the merge failures below describe.

The controller merges at most one pull request in a pass, because each merge moves the base branch. A build in `merging` for longer than `--merge-timeout` fails as `timed out`: the controller moves the item to `fixing` with `rmap item advance <item> fixing`, so that the next pass does not try the merge again. When that `rmap` command fails, the controller stops.

When the head of a build in `merging` is no longer the approved head, for example because GitHub merged the base branch into it, the controller records the new head with `rmap pr head`, which returns the build to `in_review`. It then runs the approval carry check below with the approved head, the new head and the pull request's base branch as `<base>`. When the check holds, the controller carries the approval, and a later pass merges the build with no new review. Otherwise the new head waits for a review. Neither case stops the controller.

The controller also reads the pull request's mergeable state, before it moves a build to `merging` and on each pass for each build in `merging`. The mergeable state `CONFLICTING` comes before the merge timeout:

1. The controller runs `gh pr update-branch <n>`.
2. When the update succeeds, the controller reads the pull request up to 5 times, `--merge-retry-delay` apart, until the head moves. It then records the new head with `rmap pr head`, which returns the build to `in_review` for a fresh review, and adds no hand back sub-lines. When the head has not moved after 5 reads, the controller takes step 3.
3. When the update fails, or the head did not move, the controller sends the worker session a rebase message with `ringleader send`, then moves the item to `fixing`, in that order. The `fixing (n)` line of that move carries the hand back sub-lines. If the controller stops between the two steps, the next start finds the same conflict and sends the message again.

When a build in `merging` does not conflict, has no failed check and reports the merge state `BEHIND` within the merge timeout, the controller runs `gh pr update-branch <n>`:

- When the update succeeds, the controller reads the pull request up to 5 times, `--merge-retry-delay` apart, until the head moves. It then records the new head with `rmap pr head` and runs the approval carry check, as for a moved head above. When the head has not moved after 5 reads, the build stays in `merging` with no message, and a later pass records the head once it moves.
- When the update fails and the pull request now conflicts, the controller hands the build back as step 3 above describes.
- When the update fails without a conflict, for example on a permission or rate limit error, the controller sends the manager `merge: <item>: PR <n> is behind <base>, and `gh pr update-branch <n>` exited <code>: <error>. The controller tries the update again on each pass, and the merge timeout keeps running. Read `rmap item show <item>`.` It then records the notice with `rmap item notify <item> --session <manager> --notice update-refused`. rmap clears the notice when the next event lands on the item, such as `rmap pr head`, so the manager gets one message per head. The build stays in `merging`. When the send fails, the controller records no notice and stops, as for any other failed command, and the next start sends the message again.

With the mergeable state, the controller reads the checks on the pull request's head from the same `gh pr view` call. When the pull request does not conflict and a check on its head has finished and failed, the controller sends the worker session a message that names each failed check, then moves the item to `fixing`, in that order. This also comes before the merge timeout. The message asks for a fixed report with a new head. If the controller stops between the two steps, the next start finds the same failed check and sends the message again.

A check run fails when it completes with the conclusion `FAILURE`, `TIMED_OUT`, `CANCELLED`, `ACTION_REQUIRED` or `STARTUP_FAILURE`. A status context fails in the state `FAILURE` or `ERROR`. A check that is still running is not a failure: the build waits for the next pass. One failed check sends the build back even while other checks still run. Only the checks on the pull request's current head count.

A hand back does not stop the controller, and the controller takes the next action of another item. An item with no worker session to message fails as `refused`. The mergeable state `UNKNOWN` is not a conflict: the build waits for the next pass.

### Merge failures

Three merge failures concern one build, and the controller keeps running after each of them:

| Failure | Status | `next` |
|---|---|---|
| the item went back to `fixing` during the merge | `refused` | `the item waits for its fix` |
| the approval is gone | `refused` | `the item waits for a new approval` |
| the pull request did not merge within `--merge-timeout` | `timed out` | `the item went back to fixing and waits for its fix` |

The controller prints the failure block with `↺` on the merge stage and the status in yellow, sends the manager the error message, and takes the next action of another item. The controller moves a build that timed out to `fixing` before it prints the block. It leaves every other item to what `rmap next` lists for it. A failure that the controller finds again on a later pass counts again.

`--max-merge-failures`, 3 by default, limits these failures in one run. When that many have kept the controller running, the next one stops it: its failure block shows `✗` and the status in bold red, and its `next` sub-line reads as for any other stop. For a merge timeout, that `next` sub-line reads `the item went back to fixing; find what held #<n> open, then rerun`. With `--max-merge-failures 0`, the first one stops the controller.

Every other failure stops the controller: a repository setting that blocks every merge (`refused`), a pull request closed without merging, a build in `merging` with no move to `merging` in the rmap log, an item with no worker session to rebase, a failed command other than a worker or reviewer start, a broken factory file and a failed `rmap` call, after the retries the busy section below describes.

### Approval carry

When `rmap next` asks for a review of a build, the controller first checks the new head against the repository's default branch as `<base>`. The check passes when the new head only merges the base branch cleanly into the approved head. The approved head is the head of the pull request's latest review, when that review approves. The controller runs `git fetch origin <base> <new head>` and then checks, with git, that:

1. the new head has exactly two parents,
2. one parent is the approved head,
3. the other parent is on `origin/<base>`,
4. `git merge-tree --write-tree` of the two parents gives the new head's tree.

If every check holds, the controller runs `rmap pr carry` and starts no review. The carry's reason reads `the head only merges <base> cleanly into the approved head`. rmap records the carry, and the log prints `approval carried` from that rmap event. On the next pass, the approved build moves on to the merge.

If the check fails, the controller starts the review as before and prints nothing for the carry. A failed git command or an rmap refusal of the carry counts as a failed check.

```
16:04:11  rm-35cb  build ✓ review ✓ merge ○  approval carried    Add kogworks check and remove the module and format …
          ╰─ carried  9f1c2ab to 4f5a6b7
```

### Settled decisions and rulings

When the owner accepts or rejects a decision, the controller prints one line for the decision. The ID column holds the decision's ID and the title is the decision's title.

When a session records a ruling for an item, the controller prints one item line for that item, with the item's current track, the status `ruling` and the item's title. The current track is the track of the item's latest status that the controller has seen in this run or in the replay at start. With no such status, the track is empty. A `ruling` sub-line holds the choice.

```
05:52:30  rm-4ea7  raise ✓ decide ✓          accepted            Nitpicks never block a review, and the manager triages each
05:53:10  rm-77c1  raise ✓ decide ↺          rejected            Keep the running list in a file
05:41:07  rm-43da  build ▸ review ○ merge ○  ruling              Stop a merge wait from blocking the controller's ot…
          ╰─ ruling  --merge-poll is removed, since no merge sleeps anymore
```

These lines print in event order with the other lifecycle lines, once each. They neither stop the controller nor send a message. A settled decision or a ruling from before the start never prints, and the replay at start skips them.

### Title

The title is last on the line. It uses the default text color. It is cut with `…` to fit the terminal width, and never for any other reason.

Before the title is printed, newlines and tabs become single spaces and control characters are removed.

## Sub-lines

Sub-lines hang under an item line as a tree. `├─` starts each sub-line except the last, which starts with `╰─`. A block is the sub-lines under one item line, one controller failure line or one stop line. Labels are gray, and each label is padded to the display width of the longest label of its block, followed by two spaces and the value. The rule is the same on a terminal and on output that is not a terminal. A long value wraps under the value column of its own block. A command is never cut.

Under a failure, in this order:

| Label | Value | When |
|---|---|---|
| `error` | the error message, in red | always |
| `exit <code>` | the command that failed | a command failed |
| `pr` | `#n`, the branch, and the head when known | the item has a pull request |
| `cleanup` | the command that ended the session | a session failed to start |
| `manager` | `message sent to <session>` | a manager is configured |
| `next` | what the person does next | always, and last |

`next` gives a specific step for an error that the controller recognizes. For any other error it reads `fix the error above, then rerun`. Under a merge failure that keeps the controller running, `next` says what happens to the item instead.

When an rmap command fails with an error code, `next` follows the code:

| rmap error code | `next` |
|---|---|
| `busy` | `another rmap command holds the ledger, so rerun when it ends` |
| `roadmap-not-found` | `check the roadmap name in .kogworks/factory.knv, then rerun` |
| any other code | `read the rmap error message above and fix its cause, then rerun` |

An rmap failure that holds no error code, such as output that is not JSON, reads `fix the error above, then rerun`.

Under `changes (behavior)` and `changes (design)`:

| Label | Value |
|---|---|
| `criterion <n>` | the reviewer's note, for each criterion with the verdict `failed` |
| `criteria` | when no criterion failed: `all <n> met on this head` when every criterion has a met verdict on the reviewed head, otherwise `<m> of <n> met on this head, <k> without a verdict` |
| `reviewer` | the review session and the review kind |

Under `verifying`: one `criterion <n>` line reading `no verdict on this head` for each criterion without a verdict, then `reviewer`.

Under `abandoned`: `session`, with the session that ended.

Under `approval carried`: `carried`, reading `<approved head> to <new head>` with each head cut to 7 characters.

Under `ruling`: `ruling`, with the choice of the ruling in the default text color.

Under `waiting` for an item or a decision whose action waits on the manager or the user, one sub-line names who must act:

| Label | Value |
|---|---|
| `manager` | the action in words, `raise` for a decision, then `· message sent to <manager session>` when the send succeeded, or `· message to <manager session> failed: <reason>` when it failed |
| `user` | `rmap item show <id>` for an item, or `rmap decision show <id>` for a decision, the command the person runs next |

When the send to the manager did not succeed, a `user` sub-line is followed by a second sub-line `manager` that reads `message not delivered to <manager session>`.

```
04:12:03  rm-b33c  build ✓ review ↺ merge ○  waiting             Color the banner, time, item ID, tree and stop block…
          ╰─ manager  send fixes · message sent to kw-manager
```

The controller sends the notice to the manager first, then prints this `waiting` line with the result of the send, and prints no other text for that notice. `<reason>` is the last line of the error from the runner's send command, or `exit code <n>` when the command failed without printing anything. When an earlier send in the same pass failed, the controller does not try this one, and `<reason>` reads `an earlier message in this pass failed, so this one was not sent`.

```
04:12:03  rm-b33c  build ✓ review ↺ merge ○  waiting             Color the banner, time, item ID, tree and stop block…
          ╰─ manager  send fixes · message to kw-manager failed: the manager is not at its prompt
```

The line prints even when a `changes (<kind>)` line for the same item printed just before.

When the stall time passes after the last notice that `rmap next` shows and the action still waits, the controller sends the notice again and prints the same line again with the notice number in the sub-line. `<n>` is the number of the notice just sent: the count in `rmap next` plus one.

| Label | Value on a repeat |
|---|---|
| `manager` | the action in words, then `· notice <n>`, then `· message sent again to <manager session>` when the send succeeded, or `· message not delivered to <manager session>` when it did not |
| `user` | the command, then `· notice <n>` |

```
04:12:03  rm-b33c  build ✓ review ↺ merge ○  waiting             Color the banner, time, item ID, tree and stop block…
          ╰─ manager  send fixes · message sent to kw-manager
04:27:03  rm-b33c  build ✓ review ↺ merge ○  waiting             Color the banner, time, item ID, tree and stop block…
          ╰─ manager  send fixes · notice 2 · message sent again to kw-manager
```

A repeat that the manager did not get:

```
04:27:03  rm-b33c  build ✓ review ↺ merge ○  waiting             Color the banner, time, item ID, tree and stop block…
          ╰─ manager  send fixes · notice 2 · message not delivered to kw-manager
```

A notice for the user that the manager did not get, first and on a repeat:

```
05:40:12  rm-4ea7  raise ✓ decide ▸          waiting             Nitpicks never block a review, and the manager triages each
          ├─ user     rmap decision show rm-4ea7
          ╰─ manager  message not delivered to kw-manager
05:55:12  rm-4ea7  raise ✓ decide ▸          waiting             Nitpicks never block a review, and the manager triages each
          ├─ user     rmap decision show rm-4ea7 · notice 2
          ╰─ manager  message not delivered to kw-manager
```

The controller records a notice with `rmap item notify` or `rmap decision notify --notice` only after the send succeeds. A send that is not delivered is recorded nowhere, so the controller tries it again on the next pass and prints the line again. When the notify command fails after a sent notice, the line carries an `error` sub-line with the command, its exit code and its error, and the controller stops as for any other failed rmap write.

For a decision, the ID column holds the decision's ID and the title is the decision's title. The track shows `raise ▸ decide ○` while the manager must put the decision to the owner, and `raise ✓ decide ▸` while the owner must settle it:

```
05:38:40  rm-4ea7  raise ▸ decide ○          waiting             Nitpicks never block a review, and the manager triages each
          ╰─ manager  raise · message sent to kw-manager
05:40:12  rm-4ea7  raise ✓ decide ▸          waiting             Nitpicks never block a review, and the manager triages each
          ╰─ user  rmap decision show rm-4ea7
```

The track follows the item's status in `rmap`:

| Status in `rmap` | Track |
|---|---|
| `open` | every stage not reached |
| `dispatched` | build active, or write active |
| `in_review` | build done and review active; review sent back when the action is `send-fixes` |
| `fixing` | build active and review sent back |
| `merging` | build and review done, merge active |
| `reported` | write done and accept active |

A build that rmap holds at a design-review stop shows the `waiting` line for the user, as `rmap next` lists it:

```
15:12:40  rm-2f77  build ✓ review ▸ merge ○  waiting             Stop the design rounds
          ╰─ user  rmap item show rm-2f77
```

When the controller starts a missing session, the `waiting` line carries one `worker` or `reviewer` sub-line:

```
15:12:40  rm-2f77  build ▸ review ○ merge ○  waiting             Start the worker again
          ╰─ worker  started build-rm-2f77 · was missing
```

Under `fixing (n)`, only when no review verdict came before it: `moved`, reading `in_review to fixing with no review verdict`.

Under `fixing (n)`, when the controller sent the build back because its pull request conflicts with the base branch or a check failed on its head:

| Label | Value |
|---|---|
| `error` | `conflicts with <base>`, with the pull request's base branch, or `checks failed: <names>`, with each failed check name once, separated by `, ` |
| `worker` | `message sent to <session>`, with the worker session |

```
05:02:45  rm-c35b  build ▸ review ○ merge ○  fixing (2)          Apply the factory's max active to the roadmap when t…
          ├─ error   conflicts with main
          ╰─ worker  message sent to build-rm-c35b
```

```
05:02:45  rm-c35b  build ▸ review ○ merge ○  fixing (2)          Apply the factory's max active to the roadmap when t…
          ├─ error   checks failed: check, factory
          ╰─ worker  message sent to build-rm-c35b
```

The controller prints the `fixing (n)` line once for the move, with both sub-lines, and prints no other line for the hand back.

Review outcomes that do not stop the controller:

```
15:01:10  rm-77c0  build ✓ review ▸ merge ○  reviewing behavior  Print the stop summary when the controller exits
15:03:22  rm-77c0  build ✓ review ○ merge ○  new head            Print the stop summary when the controller exits
15:03:52  rm-77c0  build ✓ review ▸ merge ○  reviewing behavior  Print the stop summary when the controller exits
15:07:30  rm-77c0  build ✓ review ▸ merge ○  verifying           Print the stop summary when the controller exits
          ├─ criterion 3  no verdict on this head
          ├─ criterion 5  no verdict on this head
          ╰─ reviewer     review-rm-77c0-5d6e7f8 approved, verify starts
15:09:41  rm-77c0  build ✓ review ✓ merge ▸  merging             Print the stop summary when the controller exits

15:12:02  rm-9a01  build ✓ review ▸ merge ○  reviewing behavior  Show a heartbeat line while the controller waits on …
15:16:40  rm-9a01  build ✓ review ▸ merge ○  reviewing design    Show a heartbeat line while the controller waits on …
15:20:04  rm-9a01  build ✓ review ↺ merge ○  changes (design)    Show a heartbeat line while the controller waits on …
          ├─ criteria  all 6 met on this head
          ╰─ reviewer  design-rm-9a01-4be21c0, design review

15:31:18  rm-35cb  build ✓ review ○ merge ○  abandoned           Add kogworks check and remove the module and format …
          ╰─ session  review-rm-35cb-9f1c2ab ended with no verdict
15:31:48  rm-35cb  build ✓ review ▸ merge ○  reviewing behavior  Add kogworks check and remove the module and format …

15:40:09  rm-77c0  build ▸ review ○ merge ○  fixing (2)          Print the stop summary when the controller exits
          ╰─ moved  in_review to fixing with no review verdict
```

Failures:

```
14:52:57  rm-9a01  build ✓ review ✓ merge ↺  timed out           Show a heartbeat line while the controller waits on …
          ├─ error    PR 35 did not merge within 3600 seconds
          ├─ pr       #35  build-rm-9a01 @ 4be21c0
          ├─ manager  message sent to kw-manager
          ╰─ next     the item went back to fixing and waits for its fix

14:31:10  rm-77c0  build ✓ review ✓ merge ✗  refused             Print the stop summary when the controller exits
          ├─ error    `gh api repos/KarlHarnois/kogworks/branches/main/protection --jq
          │           .required_status_checks.contexts | length` reports no required status check
          ├─ pr       #37  build-rm-77c0 @ a81f0c2
          ├─ manager  message sent to kw-manager
          ╰─ next     add a required status check to the main branch protection, then rerun

14:35:48  rm-77c0  build ✓ review ↺ merge ○  failed              Print the stop summary when the controller exits
          ├─ error    a session named review-rm-77c0-a81f0c2 already exists
          ├─ exit 1   ringleader new --name review-rm-77c0-a81f0c2 --repo . --agent claude --prompt <filled brief>
          ├─ cleanup  rmap session end review-rm-77c0-a81f0c2 --reason abandoned
          ├─ manager  message sent to kw-manager
          ╰─ next     the controller ended the session in rmap and told the manager

14:40:22  rm-9a01  build ↺ review ○ merge ○  failed              Show a heartbeat line while the controller waits on …
          ├─ error     agent "opencode" is not installed
          ├─ exit 127  ringleader new --name build-rm-9a01 --repo . --agent opencode --prompt <filled brief>
          ├─ cleanup   rmap session end build-rm-9a01 --reason abandoned
          ├─ manager   message sent to kw-manager
          ╰─ next      the controller ended the session in rmap and told the manager

14:02:12  controller  rmap next failed
          ├─ error    roadmap "factory-mvp" not found
          ├─ exit 1   rmap next --roadmap factory-mvp --taken-by controller --json
          ├─ manager  message sent to kw-manager
          ╰─ next     check the roadmap name in .kogworks/factory.knv, then rerun
```

## Retrying line

When an rmap command fails with the error code `busy` during a pass, the controller prints the retrying line and skips the rest of the pass. It runs the next pass after `--poll` seconds, also under `--once`. The `next` sub-line counts the busy passes of that command in a row:

```
09:01:12  controller  rmap next retrying
          ├─ error   {"error":{"code":"busy","message":"database is locked"},"schema_version":4}
          ├─ exit 3  rmap next --roadmap factory-mvp --json
          ╰─ next    another rmap command holds the ledger, so the controller tries again next pass (busy pass 1 of 3)
```

A busy failure of another command starts the count at 1. A pass that completes resets the count. When the same command fails with `busy` on the third pass in a row, the controller prints the failure line with the `busy` hint, sends the manager its notice and stops. A busy failure at start, before the first pass, stops the controller.

## Alive line

The controller prints the alive line when 5 minutes pass with no other line. It prints it again after every further 5 quiet minutes. The time is measured from the last line printed.

The line says that it printed because nothing changed. `<n>` is the whole minutes since the last line the controller printed:

```
16:22:57  controller  no change for 5m
          ├─ running  rm-4b4f fixing 7m · rm-e06e fixing 8m · rm-bfd7 building 7m · rm-dfeb building 5m
          ╰─ merged   2 since 16:11
```

| Label | Value |
|---|---|
| `running` | each active item with its status and the whole minutes it has spent there, separated by ` · `, or `nothing` when no item is active. It wraps like other sub-lines on a narrow terminal. |
| `merged` | the count of items merged in this run, then `since` and the time the controller started as `HH:MM`, or `--:--` when the controller could not read the local time at start |

## Stop block

When the controller stops, it prints the stop line with the counts of merged, accepted and failed items for this run, then the count of active items in the same `<n>/<max> active` or `<n> active` form as the start line. Both lines count the roadmap's active items in rmap: at stop, the controller reads `rmap item list` again and counts the items in an active status, whether or not this run started them. When that read fails, or the controller stops before it knows the roadmap, the line prints `?` for the count, such as `?/6 active`, and the stop goes on. Under it:

| Label | Value |
|---|---|
| `running` | one line for each item still running: the ID, its status, the minutes, and `its session keeps running` |
| `rerun` | the command that started the controller, in bold |

`failed` counts every merge failure of the run, whether or not it stopped the controller, and the failure that stopped it.

A stop by SIGINT or SIGTERM shows the stop line alone. The stop block has no failure block and counts no failed item for the signal. It still counts the merge failures that kept the controller running, and the merge failures that the interrupted pass found, with no message to the manager and no failure block for them. If standard error is a terminal, the controller first prints a line break. The stop line then starts at the first column, below the `^C` that the terminal echoes. The controller exits with 130 for SIGINT and 143 for SIGTERM.

## Color

Colors are fixed 24-bit values so that the terminal theme does not change them.

| Role | Hex |
|---|---|
| success | `#5bd08a` |
| failure | `#f25f5c` |
| active | `#4fc7c7` |
| review outcome | `#e0b05c` |
| secondary | `#7a7f87` |

### Styles

| Part | Style |
|---|---|
| the time at the start of any line | secondary |
| the item ID on an item line | bold |
| `manager` in the start line | secondary |
| each `·` in the start line | secondary |
| `●` in the start line | success |
| `controller started` in the start line | bold |
| `no manager` in the start line | yellow |
| the roadmap name, the session and the count in the start line | default |
| the tree glyphs `├─` and `╰─` | secondary |
| the continuation glyph `│` | secondary |
| `■` in the stop line | failure |
| `controller stopped` in the stop line | bold |
| `<n> merged` and `<n> accepted` in the stop line | success |
| `<n> failed` in the stop line | failure |
| each `·` in the stop line | secondary |
| `<n>/<max> active` or `<n> active` in the stop line | default |
| the item ID on a `running` sub-line | bold |
| `· its session keeps running` on a `running` sub-line | secondary |
| the owner before a sub-line when output is not a terminal | secondary |
| the title | default |

Rules:

1. Use color only when stderr is a terminal.
2. `NO_COLOR` set to any value turns color off. `FORCE_COLOR` set to any value turns color on when stderr is not a terminal. `NO_COLOR` wins.
3. When `COLORTERM` is not `truecolor` or `24bit`, use the nearest color of the 256-color palette.
4. Reset the style before starting a new one. Never let bold or a color carry into the next span.
5. A pull request number is an OSC 8 hyperlink to the pull request when color is on. The link target comes from the repository's remote.

## Width

1. Read the terminal width from stderr before each line, so a resized terminal is handled.
2. Measure text in display columns, not in characters.
3. When stderr is not a terminal, do not fit to a width. Cut a title at 120 characters with `…`.

## Output that is not a terminal

When stderr is a file or a pipe, each sub-line carries the item ID so that a search for the ID finds every line of that item:

```
14:02:11  ● controller started  factory-mvp · manager kw-manager · 3/6 active
          rm-35cb  ├─ pr       #34  build-rm-35cb
          rm-35cb  ├─ manager  message sent to kw-manager
          rm-35cb  ╰─ next     the item waits for a new approval
05:41:07  rm-43da  build ▸ review ○ merge ○  ruling              Stop a merge wait from blocking the controller's ot…
          rm-43da  ╰─ ruling  --merge-poll is removed, since no merge sleeps anymore
14:25:40  ■ controller stopped  1 merged · 1 accepted · 1 failed · 2/6 active
          controller  ├─ running  rm-9a01 building 4m · its session keeps running
          controller  ├─ running  rm-d210 designing 3m · its session keeps running
```

## Sources

| Shown | Read from |
|---|---|
| Replayed lines at start | `rmap log --json`, the latest printable event of each active item, and its field `at` for the time |
| Lifecycle changes | `rmap log --since <event id> --json`, event types `item-claimed`, `item-reported`, `review-started`, `item-reviewed`, `item-advanced`, `head-recorded`, `session-ended`, `item-closed` |
| Kind of review in `reviewing <kind>` and `changes (<kind>)` | `rmap log --since <event id> --json`, field `changes.review_kind.new` of the `review-started` and `item-reviewed` events |
| Settled decisions and rulings | `rmap log --since <event id> --json`, event types `decision-accepted` and `decision-rejected` with the field `decision_id`, and `ruling-recorded` with the fields `item_id` and `changes.choice` |
| Title of a settled decision | `rmap decision show <id> --json`, field `decision.title` |
| Title, kind, criteria, verdicts, reviews | `rmap item show <id> --json`, fields `item`, `criterion_verdicts`, `pull_request.reviews` |
| `<n>` in `<n>/<max> active` | `rmap item list --roadmap <name> --json`, the count of items in an active status, read at start and again at stop |
| `<max>` in `<n>/<max> active` | `rmap list --json`, field `max_active` of the roadmap |
| Status, kind and title on a `waiting` line for a notice | `rmap next --roadmap <name> --json`, fields `status`, `kind` and `title` of the item's line |
| ID, title and track on a `waiting` line for a decision | `rmap next --roadmap <name> --json`, fields `decision` and `title` of the decision's line, and `actor` of its action |
| Notice number on a repeated `waiting` line | `rmap next --roadmap <name> --json`, fields `notices[].kind`, `notices[].count` and `notices[].notified_at` of the line |
| Round `n` in `fixing (n)` | the count of moves to `fixing` for the item, plus 1 |
| Minutes of a running item in the alive line and the stop block | the `at` time of the event that set its status, against the wall clock |
| Failures | the controller's own errors |

The controller keeps the ID of the latest event at start, then of the last event it has printed, and asks only for later events.

An event that changes no lifecycle status, such as a question report, or whose `changes` lack a field the controller needs, prints no line. At start the controller reads the whole log to count earlier moves to `fixing`, but it skips any event it cannot read with no line. After the start, an event of this roadmap, or of no readable roadmap, that it cannot read prints one skipped event line and the controller keeps running. A `roadmap-created` event with no `changes.name` stops the start with its own error when no event names the roadmap.

## Not shown

`rmap` does not record these, so the log does not show them: a reviewer's findings outside the acceptance criteria, a reviewer's question to the manager, and the output of a failed command beyond its error message.

The log shows no durations on item lines. Every line has a time, and the event log holds the timestamps for measurement.
