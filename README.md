# Kogworks

A deterministic controller that runs a software factory of agents from a roadmap ledger.

Kogworks synthesizes a factory file for a repository. Its controller advances the roadmap of that repository through rmap, a session runner and GitHub. The factory names its runner with `:runner`; `ringleader` is the only runner today, and a role's `:agent` is the runner's name for an agent.

## Install

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```sh
nix profile add github:KarlHarnois/kogworks
```

Without Nix, install [Rust](https://rustup.rs) and [knave](https://crates.io/crates/knave) 0.22.0, then run `knave build`. The build writes the binary to `target/knave/kogworks/kogworks`.

The `controller` command runs `rmap`, `ringleader`, `gh` and `git` from the `PATH`, so install them first. Kogworks does not install them.

## Factory

A repository describes its factory in `.kogworks/factory.knv`. Each clause of the `roles` form names a role and its agent, and may name a brief. The brief names the skills of the role:

```clojure
(roles (manager :agent "claude"
                :session "acme-manager")
       (worker :agent "opencode")
       (reviewer :agent "opencode"
                 :brief "docs/reviewer-brief.md"))
```

The `manager` role names the manager session with `:session`. The controller messages that session and starts it when the runner does not list it. Only the `manager` role takes `:session`.

A role without `:brief` gets the brief `.kogworks/briefs/<role name>.md`, so the `worker` role above gets `.kogworks/briefs/worker.md`.

## Design reviews

If `rmap next` lists a review of the kind `design`, the controller starts the `design-reviewer` role. The first design review of a build covers the whole pull request. Each later design review covers only the change the build branch made since the last design-reviewed head. Design reviews then converge. That change leaves out the code the branch merged from the base branch.

The controller fills these placeholders into the design reviewer brief:

| Placeholder | Value |
| --- | --- |
| `{{findings-file}}` | `<git common dir>/kogworks/design-findings/<item>/<head>.md`, where the design reviewer writes its design problems |
| `{{last-design-head}}` | the head of the last design review |
| `{{design-findings}}` | the findings file of each earlier design-reviewed head, once per head |
| `{{rulings}}` | the item rulings from `rmap ruling list` |

The brief keeps the lines between `<!-- first-review -->` and `<!-- /first-review -->` for the first design review. It keeps the lines between `<!-- repeat-review -->` and `<!-- /repeat-review -->` for each later design review.

A repeat design reviewer checks that the head fixed each earlier finding or that a ruling dismissed it. A correctness bug blocks wherever the reviewer finds it. A lesser new finding on code an earlier round already saw goes to the manager as a follow-up suggestion. A repeat design reviewer does not reopen an owner decision or a ruling.

## Merges

The controller merges each approved pull request itself with the `gh-direct` merge method. It never arms GitHub auto-merge, so no pull request merges while the controller is stopped.

Before a build moves to `merging`, the controller checks that the base branch has at least one required status check.

You can stop the controller with Ctrl-C or SIGTERM at any moment. The controller prints the stop line alone and exits with 130 for SIGINT or 143 for SIGTERM. The next start reads each build in `merging` and continues from what GitHub and rmap show.

On each pass, the controller reads every build in `merging` once. When GitHub reports a pull request ready, the controller runs `gh pr merge <n> --merge --match-head-commit <approved head>`. The controller merges at most one pull request in a pass. A pull request that is not ready waits for the next pass, up to `--merge-timeout`.

If an approved build's new head only merges the base branch cleanly, the controller carries the approval to that head. The controller runs `rmap pr carry` and starts no review. A merge that resolves a conflict, or any other change, gets a review as before.

A merge failure that concerns one build does not stop the controller: the pull request's head is not the approved head, the item went back to `fixing`, or the approval is gone. The controller tells the manager, prints the failure and takes the next action of another item. After `--max-merge-failures` such failures in one run, 3 by default, the next one stops the controller. Every other failure stops the controller: a repository setting that blocks every merge, a merge timeout, a failed command other than a worker or reviewer start, a broken factory file or a failed `rmap` call, after the busy retries below. The stop line counts every merge failure of the run as failed.

The controller reviews overlapping pull requests one at a time. Two pull requests overlap when they change at least one file in common. On each pass, the controller reads the files of each open pull request with `gh api --paginate repos/{owner}/{repo}/pulls/<n>/files`. When overlapping pull requests wait for a review, the controller starts the review of only the one closest to merging: merging first, then approved, then the earliest `done` or `fixed` report. The others wait until that pull request merges or leaves review and merging.

[`docs/controller-log.md`](docs/controller-log.md) lists what the log prints for each merge state.

When 5 minutes pass with no other line, the controller prints a line that says nothing changed, with the active items and the merges since it started:

```
16:22:57  controller  no change for 5m
          ├─ running      rm-4b4f fixing 7m · rm-e06e fixing 8m · rm-bfd7 building 7m · rm-dfeb building 5m
          ╰─ merged       2 since 16:11
```

## Session cleanup

The controller deletes runner sessions on every pass. It reads the sessions from `rmap export`. It uses the listing of the last session check and makes no listing of its own. It deletes only a session that the listing holds in this repo.

The controller deletes each session of its roadmap whose rmap session has ended. rmap ends a review session when the reviewer records its verdict or a new head supersedes the review. rmap ends a worker session when its item closes or when someone ends the session. If rmap holds several sessions of one name, the controller waits until every one has ended.

It waits `--keep-sessions` seconds after the latest end time rmap recorded, 0 by default. Set `--keep-sessions` to attach to a finished session before the controller deletes it. The end time comes from rmap, so it holds across a restart. The controller passes `--force` for a review session and never for a worker session.

A session that starts and ends between two session checks is missing from the listing. The controller deletes such a session on the first pass after the next check.

The controller keeps these sessions:

- the manager session
- every session whose rmap session is live
- every session rmap did not record for an item of the roadmap

If the runner refuses a delete, the controller keeps the session for the rest of the run and keeps running. It sends the manager one message that names the session. If the controller cannot read `rmap export`, it sends the manager one message and keeps running. It sends no further message until a pass reads the export again.

## Design-review stop

rmap owns the design-review stop. At start, the controller sets the roadmap's design review in rmap from the factory:

| Factory | `rmap roadmap set` flags |
| --- | --- |
| a `design-reviewer` role with `:max-rounds <n>` | `--design-review required --max-design-rounds <n>` |
| a `design-reviewer` role without `:max-rounds` | `--design-review required --no-max-design-rounds` |
| no `design-reviewer` role | `--design-review off` |

Only the `design-reviewer` role takes `:max-rounds`, a whole number of at least 1:

```clojure
(design-reviewer :agent "claude-personal" :max-rounds 3)
```

rmap counts the design rounds of each build. At the stop, rmap raises a decision for the owner and holds the build until the owner answers. The controller counts no rounds and reads no decision. While the build waits, the controller prints the `waiting` line for the user. After the answer, the controller takes the step that `rmap next` lists, such as a merge. Run `rmap pr review --help` for how rmap counts the rounds.

## Waiting notices

The controller tells the manager session about each action in `rmap next` that waits on the manager or the user, such as `send-fixes`, `accept-report`, `ask` or `await-decision`. It sends one notice for each such action of an item or a proposed decision:

```text
<action>: <id>: waiting for the manager. Read `rmap item show <id>`.
```

After each sent notice, the controller records it with `rmap item notify` or `rmap decision notify --notice`, with the action as the notice kind. `rmap next` shows each recorded notice with its count and last time.

When `--stall` seconds have passed since the last notice and the action still waits, the controller sends the notice again, numbered from the count in `rmap next`:

```text
<action>: <id>: still waiting for the manager (notice 2). Read `rmap item show <id>`.
```

Each notice prints a `waiting` item line, and a repeat names the notice number. The controller sends nothing more once the action leaves `rmap next`, which happens when the manager or the user acts: rmap then clears the notices of that line. rmap holds every notice time and count, so a restart neither sends a notice early nor skips one.

If a notice fails to send, the controller records nothing, sends no further notice in that pass, and sends it again in the next pass. If the notify command fails after a sent notice, the controller prints the failure under the `waiting` line and stops, as it does for any other failed rmap write, so it never resends the notice at every poll.

## Decision deliveries

The controller tells the manager session about each settled decision and each superseding ruling that the manager has not read. `rmap next` lists each one as a `deliver-decision` or `deliver-ruling` action with the manager session. The controller sends that session one notice:

```text
Decision <id> was settled. Run `rmap decision read <id> --session <manager>` and apply it to work in flight.
```

A ruling notice names `rmap ruling read` instead. After each sent notice, the controller records it with `rmap decision notify` or `rmap ruling notify`. Each notice prints a `waiting` item line for the manager.

The controller sends the notice again once `--stall` seconds have passed since the last notice time that `rmap next` shows. The controller stops once `rmap next` no longer lists the delivery, which happens after the manager reads it. rmap holds every notice time, so a restart neither sends a notice early nor skips one.

If a notice fails to send, the controller sends no further notice in that pass and sends it again in the next pass. If `notify` refuses because rmap no longer lists the delivery, the manager read it in the meantime, and the controller counts it as delivered. If `notify` fails for another reason, the controller prints the failure and sends the notice again in the next pass. A failed notice does not stop the controller.

## Stuck sessions

The controller restarts a worker or reviewer session that stops on its turn, and nudges one that waits at its prompt on its turn. The controller starts a worker or reviewer session that ringleader does not list on its turn. A worker session is on its turn when `rmap next` names it for a `work` or `fix` action. A reviewer session is on its turn when `rmap next` names it as the live session of a `review` action.

The controller checks the sessions at start, then once every `--session-check` seconds. The default is 300 seconds, because one listing can take 10 seconds. A pass between two checks does not list the sessions. Each check runs these commands:

| Command | What the controller reads |
| --- | --- |
| `ringleader repo list --json` | The name of the repo whose path is the `--repo` path |
| `ringleader list --json` | The state of each session in that repo |
| `rmap log --item <id> --json` | The event that started each turn |

The controller matches a session on its name and its repo. A session with the same name in another repo stays alone.

At each check, the controller acts on each session on its turn by the state that ringleader lists:

| State | Action |
| --- | --- |
| `working` | The controller leaves the session alone. |
| `waiting` | The controller sends the session one prompt that says it is its turn and must continue or record its report, once the session has waited `--stall` seconds. |
| `exited` or `stopped` | The controller runs `ringleader restart <name>`, then sends the session one prompt to continue its item and record its report. |
| not listed, on a `work` or `review` turn | The controller runs `ringleader new` with the name rmap holds and the brief of the item and role. |
| not listed, on a `fix` turn | The controller leaves the session alone. |

A session is missing when ringleader does not list it. A worker goes missing when a controller stops between `rmap item claim` and the start of the worker. A reviewer goes missing when a controller stops between `rmap review start` and the start of the reviewer. The controller does not run `rmap item claim` or `rmap review start` again for a missing session.

A missing worker gets the worker brief with the branch that rmap holds. A missing reviewer gets the brief of the review kind that `rmap item show --json` gives for its live review session, at the head that rmap holds. A `design` review gets the design reviewer brief. A `behavior` review gets the reviewer brief.

The controller restarts a session at most 2 times in one turn. The third time the controller finds the session stuck, the controller sends the manager a notice and leaves the session.

The controller starts a missing session at most 2 times in one turn. The third time the controller finds the session missing, the controller sends the manager a notice and leaves the session. Each start prints a `waiting` item line with the sub-line `started <session> · was missing`.

The controller measures the wait from the first check that sees the session `waiting` on its turn. The default `--stall` is 900 seconds. A check that sees the session in another state ends the wait. A check that does not find the session in the runner's listing keeps the wait. The controller nudges a session at most 1 time in one turn. After the nudge, the wait starts again. If the session waits `--stall` seconds again, the controller sends the manager a notice and leaves the session.

For each nudge and each give-up, the log prints one item line with the status `waiting` and one `worker` or `reviewer` sub-line: `nudged <session> · idle <n>m` or `<session> still stuck · message sent to <manager>`.

A turn starts at one rmap event:

| Turn | Event |
| --- | --- |
| `work` | The claim of the item |
| `fix` | The latest advance of the item to `fixing` |
| `review` | The start of the live review session |

While `rmap next` names the same turn, the count holds, even when the session works between two checks. The count starts over at the next turn, such as a second fix round.

Before it dispatches an item, the controller looks for the worker session name in the listing of the last check. A session of that name can be left over from an earlier claim of the same item, after the item went back to open. When rmap recorded that session for the same item, the controller deletes it by the rules of Session cleanup, then claims the item and starts the new session. When the worktree holds an uncommitted change or an unpushed commit, or when rmap recorded no such session for the item, the controller keeps the session, sends the manager one notice that names it and what it holds, leaves the item as it is and dispatches the next ready item.

If `ringleader new` fails for a worker or a reviewer, the controller ends the session in rmap, prints a failure line for the item and moves on to the next action. It sends the manager the failure once for each session name in one run.

If `ringleader restart`, `ringleader new` or `ringleader send` fails, the controller sends the manager a notice and keeps running. A failed nudge counts as the nudge. If a notice to the manager fails, the controller logs the failure. The controller sends the notice again at the next check. If one of the commands of a check fails, the controller stops. If no repo has the `--repo` path, the controller stops.

The controller does not restart, start, nudge or prompt a session that is off its turn.

## Busy ledger

The controller retries an rmap command that fails with the error code `busy`. rmap returns `busy` when another rmap command holds the ledger past the lock timeout. The controller prints a `retrying` line, skips the rest of the pass, and runs the next pass after `--poll` seconds. If the same command fails with `busy` on 3 passes in a row, the controller stops. It then sends the manager a notice that names the command and the error. A pass that completes resets the count. Any other rmap error stops the controller at once.

## Status

`kogworks status` prints the progress of the factory's roadmap on one screen. The command prints these parts:

- The number of merged or accepted items out of the items not dropped, and its percent rounded down.
- Each active item with its status, priority and title. For a build, the line also holds the pull request number and its GitHub mergeable state: `mergeable`, `conflicting` or `unknown`.
- Each proposed decision with its id and title.

With `--target <item id>`, the command also prints the items the target still waits on and the longest chain among them. An item still waits on each item it reaches through dependencies that is not merged or accepted. The chain starts with the item that must finish first.

The command runs only `rmap item list`, `rmap item show`, `rmap decision list` and `gh pr view`, so it changes nothing. If `gh pr view` fails, the mergeable state shows as `unknown` and the command still exits 0. If an `rmap` call fails, the command prints the error and exits 1.

## Usage

```text
Run a software factory from a roadmap

Usage: kogworks [OPTIONS] <COMMAND>

Commands:
  controller  Run the factory loop for a repository
  synth       Write factory.json from factory.knv
  check       Check factory.knv and factory.json
  apply       Set the roadmap's max active from the factory
  status      Print the roadmap's progress on one screen
  help        Print the help of a command

Options:
  -h, --help  Print help
```
