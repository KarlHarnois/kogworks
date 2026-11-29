# The controller

`kogworks controller --repo <path>` runs the factory loop for one repository. It takes the mechanical steps of a roadmap, so the manager session handles only the steps that need judgment.

Run `kogworks controller --help` for its options.

## At start

1. It reads `.kogworks/factory.json`.
2. It sets the roadmap's max active to the factory's `max_active`, once.
3. If the factory names a `manager` role, it lists the sessions with `ringleader list --json`. When no session has the manager's name, it starts one in the main checkout with the filled manager brief. It leaves a session that has the name alone, whatever its state.

## Each pass

The controller reads `rmap next` and `rmap ready`, then acts.

| When rmap lists | The controller |
| --- | --- |
| A startable item, of any kind | Claims it and starts a worker session with the filled worker brief |
| A build marked for review or verify | Starts one behavior reviewer |
| A merge | Merges the pull request and closes the item |
| An action that waits on the manager or the user | Sends the manager one notice |

It sends a notice again after each `--stall` seconds while the action still waits.

After a pass that did nothing, it waits `--poll` seconds. With `--once` it runs one pass and exits.

## Design review

A factory that names a `design-reviewer` role adds a second review. Once rmap lists a merge and no design approval stands on the current head, the controller starts a design reviewer. It merges only once that approval is on the head.

A factory without the role merges on the behavior review alone.

## When something fails

The controller exits with status 1 on the first failure. It prints the failure, sends the manager one message about it, and prints the command to run it again.

Fix what the message names, then start the controller again. Nothing restarts it for you.

## When the controller changes

The controller can merge a pull request that changes the controller itself. The running program stays at the version it was built from. Build it and start it again after such a merge.

## The log

[controller-log.md](controller-log.md) describes each line the controller prints.
