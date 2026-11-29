# Kogworks

Kogworks synthesizes a factory file for a repository. Its controller advances the roadmap of that repository through rmap, ringleader and GitHub.

## Install

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```sh
nix profile add github:KarlHarnois/kogworks
```

Without Nix, install [Rust](https://rustup.rs) and [knave](https://crates.io/crates/knave) 0.22.0, then run `knave build`. The build writes the binary to `target/knave/kogworks/kogworks`.

The `controller` command runs `rmap`, `ringleader`, `gh` and `git` from the `PATH`, so install them first. Kogworks does not install them.

## Usage

```text
Factory.

Usage: kogworks [OPTIONS] <COMMAND>

Commands:
  synth       Writes <dir>/factory.json.
  check       Checks <dir>/factory.knv without writing <dir>/factory.json.
  controller  Runs the controller loop against a governed repository. At start
              it sets the roadmap's max active to the factory's max_active,
              once. A factory that names a `manager` role starts the manager
              session in the main checkout when no session has the manager's
              name, and leaves a session that has the name alone. It polls rmap
              and starts the worker for the first startable item, whatever its
              kind, and starts one behavior reviewer when rmap marks a build for
              review or verify. It sends the manager one notice for each action
              that waits on the manager or the user, and sends it again after
              each --stall seconds while the action still waits. It exits 1 on
              the first failure. A person reads the manager message and restarts
              it. The controller can merge pull requests that change the
              controller itself; the running binary stays at the version it was
              built from, and a person rebuilds and restarts it after such a
              merge. It has no automatic restart, supervisor or backoff loop.
              The pilot pins rmap to a build that predates the design approval
              requirement, so a behavior approve alone merges and the controller
              starts no design reviewer. A factory that names a
              `design-reviewer` role starts a design reviewer once rmap lists
              merge and no design approve stands on the current head, and merges
              only once that approve is on the head. A factory without that role
              merges on the behavior review alone.
  apply       Sets a governed repository's roadmap max active from its factory.
  help        Print the help of a command

Options:
  -h, --help  Print help
```
