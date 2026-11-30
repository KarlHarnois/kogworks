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

## Design-review stop

The factory's design-review limit caps the design reviews of a build that ask for changes. `:design-review-limit` sets the limit, which is 3 by default. At the limit, the controller starts no further design reviewer for the build. It raises one rmap decision for the owner instead. The decision names the build, the rounds and the latest design review that asked for changes. It offers three options:

1. Accept the remaining findings as follow-ups. The controller then merges the build on its next merge action.
2. Run one more design round. The controller then starts one more design reviewer. If that review asks for changes, the controller raises a new decision.
3. Drop the build.

Until the owner accepts option 1 or 2, the controller holds the build and never merges it.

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
