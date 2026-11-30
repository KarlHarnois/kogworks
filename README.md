# Kogworks

A deterministic controller that runs a software factory of agents from a roadmap ledger.

Kogworks synthesizes a factory file for a repository, then its controller advances the roadmap through rmap and ringleader.

## Install

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```sh
nix profile add github:KarlHarnois/kogworks
```

Without Nix, install [Rust](https://rustup.rs) and [knave](https://crates.io/crates/knave) 0.22.0, then run `knave build`. The build writes the binary to `target/knave/kogworks/kogworks`.

The `controller` command runs `rmap`, `ringleader`, `gh` and `git` from the `PATH`, so install them first. Kogworks does not install them.

## Factory

A repository describes its factory in `.kogworks/factory.knv`. Each clause of the `roles` form names a role and its agent, and may name a skill and a brief:

```clojure
(roles (worker :agent "opencode"
               :skill "writing-knave")
       (reviewer :agent "opencode"
                 :brief "docs/reviewer-brief.md"))
```

A role without `:brief` gets the brief `.kogworks/briefs/<role name>.md`, so the `worker` role above gets `.kogworks/briefs/worker.md`.

## Design reviews

If the factory has a `design-reviewer` role, the controller starts a design reviewer before it merges a build. The first design review of a build covers the whole pull request. Each later design review covers only the change the build branch made since the last design-reviewed head. Design reviews then converge. That change leaves out the code the branch merged from the base branch.

The controller fills these placeholders into the design reviewer brief:

| Placeholder | Value |
| --- | --- |
| `{{findings-file}}` | `<git common dir>/kogworks/design-findings/<item>/<head>.md`, where the design reviewer writes its design problems |
| `{{last-design-head}}` | the head of the last design review |
| `{{design-findings}}` | the findings file of each earlier design-reviewed head, once per head |
| `{{rulings}}` | the item rulings from `rmap ruling list` |

The brief keeps the lines between `<!-- first-review -->` and `<!-- /first-review -->` for the first design review. It keeps the lines between `<!-- repeat-review -->` and `<!-- /repeat-review -->` for each later design review.

A repeat design reviewer checks that the head fixed each earlier finding or that a ruling dismissed it. A correctness bug blocks wherever the reviewer finds it. A lesser new finding on code an earlier round already saw goes to the manager as a follow-up suggestion. A repeat design reviewer does not reopen an owner decision or a ruling.

## Stuck sessions

The controller restarts a worker or reviewer session that stops on its turn. A worker session is on its turn when `rmap next` names it for a `work` or `fix` action. A reviewer session is on its turn when `rmap next` names it as the live session of a `review` action.

The controller lists the sessions with `ringleader list --json` at start, then once every `--session-check` seconds. The default is 300 seconds, because one listing can take 10 seconds. A pass between two checks does not list the sessions.

At each check, the controller acts on each session on its turn by the state that ringleader lists:

| State | Action |
| --- | --- |
| `working` | The controller leaves the session alone. |
| `waiting` | The controller leaves the session alone. |
| `exited` or `stopped` | The controller runs `ringleader restart <name>`, then sends the session one prompt to continue its item and record its report. |

The controller restarts a session at most 2 times in one run. The third time the controller finds the session stuck, the controller sends the manager a notice and leaves the session. While `rmap next` names the same turn, the count holds, even when the session works between two checks. The count starts over when `rmap next` names the session for a later turn. If the notice to the manager fails, the controller sends the notice again at the next check. If `ringleader restart` or `ringleader send` fails, the controller sends the manager a notice and keeps running. If `ringleader list` fails, the controller stops.

The controller does not restart or prompt a session that is off its turn.

## Usage

```text
Run a software factory from a roadmap

Usage: kogworks [OPTIONS] <COMMAND>

Commands:
  controller  Run the factory loop for a repository
  synth       Write factory.json from factory.knv
  check       Check factory.knv and factory.json
  apply       Set the roadmap's max active from the factory
  help        Print the help of a command

Options:
  -h, --help  Print help
```
